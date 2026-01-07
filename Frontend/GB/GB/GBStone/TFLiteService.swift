import Foundation
import TensorFlowLite
import UIKit
import CoreGraphics

class TFLiteService {
    static let shared = TFLiteService()
    
    private var interpreter: Interpreter?
    private let lock = NSLock() // Prevent concurrent inference
    private var isInferencing = false // Prevent re-entrant calls
    
    // Constants from test_tflite_images.py
    private let confThreshold: Float = 0.15
    private let iouThreshold: Float = 0.45
    private let mmScale: Float = 100.0
    private let mmOffset: Float = 1.0
    private let pixelSpacingMm: Float = 0.412
    private let smallDiameterPx: Float = 25.0
    
    public private(set) var isModelLoaded = false
    public private(set) var loadingError: String?
    
    private init() {
        loadModel()
    }
    
    private func loadModel() {
        // Look for best.tflite in the main bundle
        guard let modelPath = Bundle.main.path(forResource: "best", ofType: "tflite") else {
            print("❌ TFLiteService: best.tflite not found in Bundle.main")
            loadingError = "Model file (best.tflite) not found in app bundle."
            isModelLoaded = false
            return
        }
        
        do {
            var options = Interpreter.Options()
            options.threadCount = 4
            interpreter = try Interpreter(modelPath: modelPath, options: options)
            try interpreter?.allocateTensors()
            isModelLoaded = true
            loadingError = nil
            print("✅ TFLiteService: Model loaded successfully.")
        } catch {
            print("❌ TFLiteService: Failed to create interpreter: \(error)")
            loadingError = "Failed to load interpreter: \(error.localizedDescription)"
            isModelLoaded = false
        }
    }
    
    struct Detection {
        let id: Int
        let boundingBox: CGRect // In original image coordinates
        let confidence: Float
        let sizeMm: Float
        let label: String
    }
    
    // Throw error or return result with error info
    func detect(image: UIImage) -> [Detection] {
        print("🔍 TFLiteService.detect() called with image size: \(image.size)")
        
        if !isModelLoaded {
            print("❌ TFLiteService: Model not loaded. \(loadingError ?? "Unknown error")")
            return []
        }
        
        // Prevent re-entrant or concurrent calls
        guard !isInferencing else {
            print("⚠️ TFLiteService: Already inferencing, skipping duplicate call")
            return []
        }
        
        lock.lock()
        isInferencing = true
        defer {
            isInferencing = false
            lock.unlock()
        }
        
        guard let interpreter = interpreter else {
            print("❌ TFLiteService: Interpreter not initialized.")
            return []
        }
        
        print("✅ Interpreter exists, starting inference...")
        
        do {
            let inputDetails = try interpreter.input(at: 0)
            let inputShape = inputDetails.shape 
            print("📊 Input shape: \(inputShape.dimensions)")
            
            // Determine dimensions
            let inputHeight: Int
            let inputWidth: Int
            let isNCHW: Bool
            
            if inputShape.dimensions[1] == 3 {
                isNCHW = true
                inputHeight = inputShape.dimensions[2]
                inputWidth = inputShape.dimensions[3]
            } else {
                isNCHW = false
                inputHeight = inputShape.dimensions[1]
                inputWidth = inputShape.dimensions[2]
            }
            
            print("📐 Model expects: \(inputWidth)x\(inputHeight), format: \(isNCHW ? "NCHW" : "NHWC")")
            
            // Preprocess
            guard let inputData = preprocess(image: image, width: inputWidth, height: inputHeight, isNCHW: isNCHW) else {
                print("❌ TFLiteService: Failed to preprocess image.")
                return []
            }
            
            print("✅ Preprocessing complete, data size: \(inputData.count) bytes")
            
            // Copy data to input tensor
            try interpreter.copy(inputData, toInputAt: 0)
            print("✅ Input data copied to interpreter")
            
            // Run inference
            print("🚀 Starting interpreter.invoke()...")
            try interpreter.invoke()
            print("✅ Interpreter.invoke() completed successfully!")
            
            // Get output
            let outputTensor = try interpreter.output(at: 0)
            let outputData = outputTensor.data
            print("📤 Output tensor shape: \(outputTensor.shape.dimensions), data size: \(outputData.count) bytes")
            
            // Parse output
            let results = processOutput(data: outputData, 
                                      originalSize: image.size, 
                                      outputShape: outputTensor.shape)
            
            print("🎯 Found \(results.count) detections after NMS")
            return results
            
        } catch {
            print("❌ TFLiteService: Inference failed with error: \(error)")
            print("❌ Error details: \(error.localizedDescription)")
            return []
        }
    }
    
    private func preprocess(image: UIImage, width: Int, height: Int, isNCHW: Bool) -> Data? {
        guard let cgImage = image.cgImage else { return nil }
        
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bytesPerPixel = 4
        let bytesPerRow = bytesPerPixel * width
        let bitsPerComponent = 8
        
        guard let context = CGContext(data: nil,
                                      width: width,
                                      height: height,
                                      bitsPerComponent: bitsPerComponent,
                                      bytesPerRow: bytesPerRow,
                                      space: colorSpace,
                                      bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
            return nil
        }
        
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        
        guard let data = context.data else { return nil }
        
        let count = width * height * 3
        var floatData = [Float](repeating: 0.0, count: count)
        
        let buffer = data.bindMemory(to: UInt8.self, capacity: width * height * 4)
        
        for i in 0..<width * height {
            let r = Float(buffer[i * 4]) / 255.0
            let g = Float(buffer[i * 4 + 1]) / 255.0
            let b = Float(buffer[i * 4 + 2]) / 255.0
            
            if isNCHW {
                // Planar: RRR...GGG...BBB...
                floatData[i] = r
                floatData[width * height + i] = g
                floatData[2 * width * height + i] = b
            } else {
                // Interleaved: RGBRGB...
                floatData[i * 3] = r
                floatData[i * 3 + 1] = g
                floatData[i * 3 + 2] = b
            }
        }
        
        return Data(buffer: UnsafeBufferPointer(start: floatData, count: count))
    }
    
    private func processOutput(data: Data, originalSize: CGSize, outputShape: Tensor.Shape) -> [Detection] {
        // Output shape is likely [1, 6, 8400] (1, nc+4, anchors)
        // We need to transpose this conceptually to iterate over anchors
        
        let numAnchors = outputShape.dimensions[2] // 8400
        let numChannels = outputShape.dimensions[1] // 6 (cx, cy, w, h, c1, c2)
        
        // SAFE: Copy bytes to a Float array instead of unsafe binding
        let count = numAnchors * numChannels
        var floatArray = [Float](repeating: 0.0, count: count)
        _ = floatArray.withUnsafeMutableBytes { ptr in
            data.copyBytes(to: ptr)
        }
        
        var detections: [Detection] = []
        
        for i in 0..<numAnchors {
            // Data is stored as [channel0_all_anchors, channel1_all_anchors, ...]
            // Index = channel * numAnchors + anchor_index
            
            let cx = floatArray[0 * numAnchors + i]
            let cy = floatArray[1 * numAnchors + i]
            let w = floatArray[2 * numAnchors + i]
            let h = floatArray[3 * numAnchors + i]
            
            // Find max score among classes (starting at index 4)
            var maxScore: Float = 0.0
            // var classId = -1 
            
            for c in 4..<numChannels {
                let score = floatArray[c * numAnchors + i]
                if score > maxScore {
                    maxScore = score
                    // classId = c - 4
                }
            }
            
            if maxScore > confThreshold {
                // Convert center-xywh to top-left-xywh
                let x = cx - w / 2
                let y = cy - h / 2
                
                // Scale to original image
                // Model input is 640x640
                let scaleX = Float(originalSize.width) / 640.0
                let scaleY = Float(originalSize.height) / 640.0
                
                let finalX = CGFloat(x * scaleX)
                let finalY = CGFloat(y * scaleY)
                let finalW = CGFloat(w * scaleX)
                let finalH = CGFloat(h * scaleY)
                
                let rect = CGRect(x: finalX, y: finalY, width: finalW, height: finalH)
                
                // Size calculation (mm)
                let diameterPx = max(finalW, finalH)
                let normSize = Float(max(finalW / CGFloat(originalSize.width), finalH / CGFloat(originalSize.height)))
                
                var sizeMm: Float = 0.0
                if Float(diameterPx) < smallDiameterPx {
                    sizeMm = normSize * mmScale + mmOffset
                } else {
                    sizeMm = Float(diameterPx) * pixelSpacingMm
                }
                
                detections.append(Detection(id: 0, boundingBox: rect, confidence: maxScore, sizeMm: sizeMm, label: "stone"))
            }
        }
        
        return nms(detections: detections)
    }
    
    private func nms(detections: [Detection]) -> [Detection] {
        guard !detections.isEmpty else { return [] }
        
        let sorted = detections.sorted { $0.confidence > $1.confidence }
        var selected: [Detection] = []
        var active = [Bool](repeating: true, count: sorted.count)
        
        for i in 0..<sorted.count {
            if active[i] {
                let boxA = sorted[i].boundingBox
                selected.append(sorted[i])
                
                for j in (i+1)..<sorted.count {
                    if active[j] {
                        let boxB = sorted[j].boundingBox
                        let iou = calculateIoU(boxA, boxB)
                        if iou > iouThreshold {
                            active[j] = false
                        }
                    }
                }
            }
        }
        
        return selected
    }
    
    private func calculateIoU(_ boxA: CGRect, _ boxB: CGRect) -> Float {
        let intersection = boxA.intersection(boxB)
        if intersection.isNull { return 0.0 }
        
        let interArea = intersection.width * intersection.height
        let boxAArea = boxA.width * boxA.height
        let boxBArea = boxB.width * boxB.height
        
        let unionArea = boxAArea + boxBArea - interArea
        if unionArea <= 0 { return 0.0 }
        
        return Float(interArea / unionArea)
    }
    
    func drawDetections(on image: UIImage, detections: [Detection]) -> UIImage? {
        let size = image.size
        UIGraphicsBeginImageContextWithOptions(size, false, image.scale)
        defer { UIGraphicsEndImageContext() }
        
        image.draw(at: .zero)
        guard let context = UIGraphicsGetCurrentContext() else { return nil }
        
        context.setLineWidth(3.0)
        context.setStrokeColor(UIColor.red.cgColor)
        
        for det in detections {
            let rect = det.boundingBox
            context.stroke(rect)
            
            // Draw label
            let label = String(format: "%.1f mm (%.0f%%)", det.sizeMm, det.confidence * 100)
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 12),
                .foregroundColor: UIColor.white,
                .backgroundColor: UIColor.red
            ]
            
            let labelSize = label.size(withAttributes: attributes)
            let labelRect = CGRect(x: rect.origin.x,
                                   y: max(0, rect.origin.y - labelSize.height - 4),
                                   width: labelSize.width + 8,
                                   height: labelSize.height + 4)
            
            context.setFillColor(UIColor.red.cgColor)
            context.fill(labelRect)
            
            label.draw(at: CGPoint(x: labelRect.origin.x + 4, y: labelRect.origin.y + 2), withAttributes: attributes)
        }
        
        return UIGraphicsGetImageFromCurrentImageContext()
    }
}
