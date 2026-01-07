//
//  ImageValidator.swift
//  GallbladderApp
//
//  Validates if an image is a valid CT scan for gallbladder detection
//

import UIKit
import CoreImage

struct ImageValidator {
    
    struct ValidationResult {
        let isValid: Bool
        let reason: String
    }
    
    /// High-level validation for this app: strictly grayscale medical scan and basic medical-image heuristics.
    /// - Behavior:
    ///   - Rejects any clearly colored images.
    ///   - Rejects obvious non-medical photos by simple rules (aspect ratio, saturation, resolution).
    ///   - Does **not** call any Core ML / TFLite model; this keeps validation lightweight and offline.
    static func validateForGallbladder(image: UIImage, completion: @escaping (ValidationResult) -> Void) {
        let result = isValidCTScan(image: image)
        completion(result)
    }
    
    /// Validates if the image is a valid medical image (strictly grayscale CT scan preferred)
    static func isValidCTScan(image: UIImage) -> ValidationResult {
        print("🔍 Validating medical image... (grayscale enforced)")
        
        // 1. Check if image can be processed
        guard let cgImage = image.cgImage else {
            return ValidationResult(
                isValid: false,
                reason: "Unable to process image. Please select a valid medical scan image."
            )
        }
        
        // 2. Strict grayscale check: reject if image contains significant color
        let grayscaleCheck = checkImageIsGrayscale(cgImage: cgImage)
        if !grayscaleCheck.isValid {
            return grayscaleCheck
        }
        
        // 3. Check for medical imaging characteristics (size/aspect)
        let medicalCheck = checkMedicalImageCharacteristics(image: image)
        if !medicalCheck.isValid {
            return medicalCheck
        }
        
        // 4. Reject obvious non-medical photos (based on saturation/aspect heuristics)
        let nonMedicalCheck = checkForNonMedicalImage(image: image)
        if !nonMedicalCheck.isValid {
            return nonMedicalCheck
        }
        
        print("✅ Medical image validation passed (grayscale)")
        return ValidationResult(isValid: true, reason: "Valid medical (grayscale) scan image")
    }
    
    // MARK: - Grayscale Detection (new)
    /// Checks if image is effectively grayscale by sampling pixels and ensuring R≈G≈B.
    private static func checkImageIsGrayscale(cgImage: CGImage) -> ValidationResult {
        let width = cgImage.width
        let height = cgImage.height
        
        // Limit sampling for performance
        let maxSamples = 1200
        let totalPixels = width * height
        let sampleCount = min(maxSamples, totalPixels)
        
        let bytesPerPixel = 4
        let bytesPerRow = bytesPerPixel * width
        var pixelData = [UInt8](repeating: 0, count: width * height * bytesPerPixel)
        
        guard let context = CGContext(
            data: &pixelData,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return ValidationResult(isValid: false, reason: "Cannot analyze image color properties.")
        }
        
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        
        var colorPixelCount = 0
        var sampledCount = 0
        var avgSaturationSum: Double = 0
        
        // More tolerant channel difference to account for JPEG tints and overlays
        let tolerance: Int = 18
        
        // Sample only central 70% area and ignore near-black borders
        let xMin = Int(Double(width) * 0.15)
        let xMax = Int(Double(width) * 0.85)
        let yMin = Int(Double(height) * 0.15)
        let yMax = Int(Double(height) * 0.85)
        
        for _ in 0..<sampleCount {
            let x = Int.random(in: xMin..<xMax)
            let y = Int.random(in: yMin..<yMax)
            let idx = (y * width + x) * bytesPerPixel
            
            let r = Int(pixelData[idx])
            let g = Int(pixelData[idx + 1])
            let b = Int(pixelData[idx + 2])
            
            // Ignore almost-black pixels (borders) completely
            let intensity = (r + g + b) / 3
            if intensity < 8 { continue }
            
            sampledCount += 1
            
            // Basic saturation measure
            let maxC = max(r, g, b)
            let minC = min(r, g, b)
            let saturation = maxC > 0 ? Double(maxC - minC) / Double(maxC) : 0
            avgSaturationSum += saturation
            
            if abs(r - g) > tolerance || abs(r - b) > tolerance || abs(g - b) > tolerance {
                colorPixelCount += 1
            }
        }
        
        // Guard against zero after skipping borders
        let effectiveSamples = max(sampledCount, 1)
        let colorPercentage = Double(colorPixelCount) / Double(effectiveSamples) * 100.0
        let avgSaturation = avgSaturationSum / Double(effectiveSamples)
        print("   - color pixels sampled: \(String(format: "%.1f", colorPercentage))% (tolerance \(tolerance)), avgSat=\(String(format: "%.3f", avgSaturation))")
        
        // New acceptance rule:
        // - Accept if colored pixels <= 12% (typical CT with minor overlays)
        // - Or accept if <= 20% AND avg saturation extremely low (< 0.10)
        if colorPercentage > 12.0 && !(colorPercentage <= 20.0 && avgSaturation < 0.10) {
            return ValidationResult(
                isValid: false,
                reason: "Image appears colored. Please upload a grayscale CT scan (DICOM / grayscale PNG)."
            )
        }
        
        return ValidationResult(isValid: true, reason: "Image is grayscale")
    }
    
    // MARK: - Reject obvious non-medical images
    private static func checkForNonMedicalImage(image: UIImage) -> ValidationResult {
        guard let cgImage = image.cgImage else {
            return ValidationResult(isValid: true, reason: "Cannot analyze; proceeding")
        }
        
        let width = cgImage.width
        let height = cgImage.height
        
        // Reject very wide or very tall images (likely photos)
        let aspectRatio = Double(width) / Double(height)
        if aspectRatio > 3.0 || aspectRatio < 0.3 {
            return ValidationResult(
                isValid: false,
                reason: "This doesn't appear to be a medical scan. Please upload a CT/MR/X-ray image in a standard orientation."
            )
        }
        
        // Color saturation check is now mostly redundant because of grayscale gate,
        // but keep a light version to catch weird images.
        let colorCheck = checkForHighColorSaturation(image: image)
        if !colorCheck.isValid {
            return ValidationResult(isValid: false, reason: colorCheck.reason)
        }
        
        return ValidationResult(isValid: true, reason: "Non-medical image check passed")
    }
    
    /// Check for high color saturation (fallback)
    private static func checkForHighColorSaturation(image: UIImage) -> ValidationResult {
        guard let cgImage = image.cgImage else {
            return ValidationResult(isValid: true, reason: "Cannot analyze, proceeding")
        }
        
        let width = cgImage.width
        let height = cgImage.height
        let bytesPerPixel = 4
        let bytesPerRow = bytesPerPixel * width
        
        var pixelData = [UInt8](repeating: 0, count: width * height * bytesPerPixel)
        
        guard let context = CGContext(
            data: &pixelData,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return ValidationResult(isValid: true, reason: "Cannot analyze, proceeding")
        }
        
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        
        var highlySaturatedPixels = 0
        let sampleSize = min(200, width * height)
        
        for _ in 0..<sampleSize {
            let x = Int.random(in: 0..<width)
            let y = Int.random(in: 0..<height)
            let pixelIndex = (y * width + x) * bytesPerPixel
            
            let r = Int(pixelData[pixelIndex])
            let g = Int(pixelData[pixelIndex + 1])
            let b = Int(pixelData[pixelIndex + 2])
            
            let maxChannel = max(r, g, b)
            let minChannel = min(r, g, b)
            let saturation = maxChannel > 0 ? (maxChannel - minChannel) : 0
            
            if saturation > 100 {
                highlySaturatedPixels += 1
            }
        }
        
        let saturationPercentage = Double(highlySaturatedPixels) / Double(sampleSize) * 100
        print("   - High saturation pixels: \(String(format: "%.1f", saturationPercentage))%")
        
        if saturationPercentage > 25 {
            return ValidationResult(
                isValid: false,
                reason: "This appears to be a regular photograph with noticeable color. Medical scans are usually grayscale."
            )
        }
        
        return ValidationResult(isValid: true, reason: "Color saturation check passed")
    }
    
    // MARK: - Medical image characteristics
    private static func checkMedicalImageCharacteristics(image: UIImage) -> ValidationResult {
        guard let cgImage = image.cgImage else {
            return ValidationResult(isValid: false, reason: "Cannot analyze image properties.")
        }
        
        let width = cgImage.width
        let height = cgImage.height
        
        // Require minimum resolution for proper analysis
        if width < 256 || height < 256 {
            return ValidationResult(
                isValid: false,
                reason: "Image resolution too low. Please upload a proper CT scan (>= 256px)."
            )
        }
        
        if width > 10000 || height > 10000 {
            return ValidationResult(isValid: false, reason: "Image file too large. Please upload a smaller scan.")
        }
        
        print("   - Image dimensions: \(width)x\(height)")
        return ValidationResult(isValid: true, reason: "Medical image characteristics check passed")
    }
}

