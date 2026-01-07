//
//  AnalysisResultView.swift
//  GallbladderApp
//

import SwiftUI
import UIKit

struct AnalysisResultView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var userManager = UserManager.shared

    let patientId: String
    let patientName: String
    let scanDate: Date
    let image: UIImage?
    let initialPatientAge: Int16?
    let initialPatientGender: String?

    @State private var isAnalyzing = true
    @State private var radiologistText = ""
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var showSaveSuccess = false

    // CoreML results
    @State private var isPositive = false
    @State private var numberOfStones = 0
    @State private var maxMeasurement = 0.0
    @State private var aiConfidence = 0.0
    @State private var annotatedImage: UIImage?

    // Patient info fields (can be later connected to user input fields if needed)
    @State private var patientAge: Int16 = 0
    @State private var patientGender: String = "Unknown"

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    // Patient Info
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Patient ID:")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                            Text(patientId)
                                .font(.system(size: 14, weight: .semibold))
                        }
                        HStack {
                            Text("Scan Date:")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                            Text(formatDate(scanDate))
                                .font(.system(size: 14, weight: .semibold))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(15)
                    .padding(.horizontal)

                    // Analyzing view
                    if isAnalyzing {
                        VStack(spacing: 20) {
                            ProgressView()
                                .scaleEffect(1.5)
                            Text("Analyzing scan (online)...")
                                .font(.system(size: 16))
                                .foregroundColor(.secondary)
                        }
                        .onAppear {
                            runOnlineDetection()
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 60)
                    } else {
                        // Results View
                        VStack(spacing: 20) {
                            if let annotatedImage = annotatedImage {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Detection Results")
                                        .font(.system(size: 18, weight: .bold))
                                        .padding(.horizontal)

                                    Image(uiImage: annotatedImage)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(maxWidth: .infinity)
                                        .cornerRadius(12)
                                        .shadow(color: Color.black.opacity(0.1), radius: 8)
                                        .padding(.horizontal)

                                    Text("Red boxes indicate detected gallstones")
                                        .font(.system(size: 12))
                                        .foregroundColor(.secondary)
                                        .padding(.horizontal)
                                }
                                .padding(.vertical)
                                .background(Color(.systemBackground))
                                .cornerRadius(15)
                                .padding(.horizontal)
                            }

                            // Analysis results
                            VStack(alignment: .leading, spacing: 15) {
                                Text("Analysis Results")
                                    .font(.system(size: 18, weight: .bold))

                                HStack {
                                    Text(isPositive ? "Positive" : "Negative")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 6)
                                        .background(isPositive ? Color.red : Color.green)
                                        .cornerRadius(20)
                                    Spacer()
                                }

                                HStack {
                                    Text("Number of Stones Detected:")
                                        .font(.system(size: 14))
                                        .foregroundColor(.secondary)
                                    Text("\(numberOfStones)")
                                        .font(.system(size: 14, weight: .bold))
                                }

                                HStack {
                                    Text("Maximum Calculi Measurement:")
                                        .font(.system(size: 14))
                                        .foregroundColor(.secondary)
                                    Spacer()
                                    Text(String(format: "%.1f mm", maxMeasurement))
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.9))
                                }

                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Text("AI Confidence")
                                            .font(.system(size: 14))
                                            .foregroundColor(.secondary)
                                        Spacer()
                                        Text(String(format: "%.1f%%", aiConfidence))
                                            .font(.system(size: 14, weight: .bold))
                                    }

                                    GeometryReader { geometry in
                                        ZStack(alignment: .leading) {
                                            Rectangle()
                                                .fill(Color.gray.opacity(0.2))
                                                .frame(height: 8)
                                                .cornerRadius(4)

                                            Rectangle()
                                                .fill(
                                                    LinearGradient(
                                                        gradient: Gradient(colors: [
                                                            Color.green.opacity(0.8),
                                                            Color.teal.opacity(0.8)
                                                        ]),
                                                        startPoint: .leading,
                                                        endPoint: .trailing
                                                    )
                                                )
                                                .frame(width: geometry.size.width * CGFloat(min(max(aiConfidence / 100, 0), 1)), height: 8)
                                                .cornerRadius(4)
                                        }
                                    }
                                    .frame(height: 8)
                                }
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(15)
                            .padding(.horizontal)

                            // Radiologist Text
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Radiologist's Notes")
                                    .font(.system(size: 16, weight: .semibold))

                                TextEditor(text: $radiologistText)
                                    .frame(height: 120)
                                    .padding(8)
                                    .background(Color(.systemBackground))
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                    )
                                    .overlay(
                                        Group {
                                            if radiologistText.isEmpty {
                                                Text("Required surgery due to large stone")
                                                    .foregroundColor(.gray.opacity(0.5))
                                                    .padding(.horizontal, 12)
                                                    .padding(.top, 16)
                                                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                                                    .allowsHitTesting(false)
                                            }
                                        }
                                    )
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(15)
                            .padding(.horizontal)

                            // Buttons
                            VStack(spacing: 15) {
                                Button(action: saveReport) {
                                    Label("Save Report", systemImage: "checkmark.circle.fill")
                                        .font(.system(size: 18, weight: .semibold))
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 56)
                                }
                                .foregroundColor(.white)
                                .background(
                                    LinearGradient(colors: [Color.green, Color.teal],
                                                   startPoint: .leading,
                                                   endPoint: .trailing)
                                )
                                .cornerRadius(14)
                                .shadow(color: Color.green.opacity(0.3), radius: 8)

                                Button(action: { dismiss() }) {
                                    Label("Close", systemImage: "xmark")
                                        .font(.system(size: 16, weight: .medium))
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 50)
                                }
                                .foregroundColor(.gray)
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(12)
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 30)
                        }
                    }
                }
                .padding(.top, 20)
            }
        }
        .navigationTitle("Scan Results")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(isAnalyzing)
        .onAppear {
            // Initialize patient info from passed parameters
            if let age = initialPatientAge, age > 0 {
                patientAge = age
            }
            if let gender = initialPatientGender, !gender.isEmpty {
                patientGender = gender
            }
            
            // Auto-start analysis
            runOnlineDetection()
        }
        .alert("Save Successful", isPresented: $showSaveSuccess) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Report saved successfully to patient history!")
        }
        .alert(errorMessage, isPresented: $showError) {
            Button("OK", role: .cancel) {}
        }
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd-MM-yyyy"
        return formatter.string(from: date)
    }

    // MARK: - Online YOLOv8 Detection

    private struct OnlineDetection: Decodable {
        let x_center: Double
        let y_center: Double
        let width: Double
        let height: Double
        let size_mm: Double
        let score: Double
    }

    private struct OnlineDetectionResponse: Decodable {
        let stone_count: Int
        let largest_size_mm: Double
        let detections: [OnlineDetection]
    }

    private func runOnlineDetection() {
        guard let image = image,
              let jpegData = image.jpegData(compressionQuality: 0.9) else {
            errorMessage = "No image selected"
            showError = true
            isAnalyzing = false
            return
        }

        // Flask Server URL
        // For iOS Simulator: use "localhost"
        // For Real iPhone: use your Mac's IP address (e.g., "http://172.25.89.209:5001")
        guard let url = URL(string: "http://180.235.121.253:8016/analyze") else {
            errorMessage = "Invalid server URL"
            showError = true
            isAnalyzing = false
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 15

        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"image\"; filename=\"scan.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(jpegData)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)

        // Attach multipart body to the request
        request.httpBody = body

        isAnalyzing = true

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                // Fallback to offline CoreML detection when network is unavailable
                DispatchQueue.main.async {
                    self.runOfflineEstimation()
                }
                print("🌐 Network error, falling back to offline CoreML:", error.localizedDescription)
                return
            }

            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode), let data = data else {
                DispatchQueue.main.async {
                    self.runOfflineEstimation()
                }
                print("🌐 Bad HTTP response from server, falling back to offline CoreML")
                return
            }

            do {
                let decoded = try JSONDecoder().decode(OnlineDetectionResponse.self, from: data)
                DispatchQueue.main.async {
                    self.numberOfStones = decoded.stone_count
                    self.maxMeasurement = decoded.largest_size_mm
                    self.aiConfidence = (decoded.detections.map { $0.score }.max() ?? 0.0) * 100.0
                    self.isPositive = decoded.stone_count > 0
                    self.annotatedImage = self.drawDetections(on: image, detections: decoded.detections)
                    self.isAnalyzing = false
                }
            } catch {
                DispatchQueue.main.async {
                    self.runOfflineEstimation()
                }
                print("🌐 JSON parse error, falling back to offline CoreML:", error.localizedDescription)
            }
        }.resume()
    }

    // MARK: - Offline CoreML fallback (GallbladderDetection.mlpackage)

    private func runOfflineEstimation() {
        guard let image = image else {
            errorMessage = "No image selected"
            showError = true
            isAnalyzing = false
            return
        }
        
        if !TFLiteService.shared.isModelLoaded {
            isAnalyzing = false
            errorMessage = "Offline Mode Error: " + (TFLiteService.shared.loadingError ?? "AI Model not loaded")
            showError = true
            return
        }

        isAnalyzing = true
        
        print("📱 Starting offline TFLite detection...")

        DispatchQueue.global(qos: .userInitiated).async {
            let detections = TFLiteService.shared.detect(image: image)
            print("🔍 TFLite returned \(detections.count) detections")
            
            let annotated = TFLiteService.shared.drawDetections(on: image, detections: detections)
            
            let stoneCount = detections.count
            let largestStone = detections.map { $0.sizeMm }.max() ?? 0.0
            let avgConfidence = detections.isEmpty ? 0.0 : (detections.map { $0.confidence }.reduce(0, +) / Float(detections.count)) * 100.0
            
            print("✅ TFLite detection completed: \(stoneCount) stones, largest: \(largestStone)mm, confidence: \(avgConfidence)%")
            
            DispatchQueue.main.async {
                self.numberOfStones = stoneCount
                self.maxMeasurement = Double(largestStone)
                self.aiConfidence = Double(avgConfidence)
                self.isPositive = stoneCount > 0
                self.annotatedImage = annotated ?? image
                self.isAnalyzing = false
                // Optional: inform user this is offline result
                self.errorMessage = "Using offline TFLite detection (no server)."
                self.showError = false 
            }
        }
    }

    private func drawDetections(on image: UIImage, detections: [OnlineDetection]) -> UIImage {
        guard !detections.isEmpty else { return image }

        let size = image.size
        UIGraphicsBeginImageContextWithOptions(size, false, image.scale)
        image.draw(at: .zero)

        guard let ctx = UIGraphicsGetCurrentContext() else {
            return image
        }

        ctx.setLineWidth(2.0)
        ctx.setStrokeColor(UIColor.red.cgColor)

        for det in detections {
            let w = CGFloat(det.width) * size.width
            let h = CGFloat(det.height) * size.height
            let x = CGFloat(det.x_center) * size.width - w / 2.0
            let y = CGFloat(det.y_center) * size.height - h / 2.0

            let rect = CGRect(x: x, y: y, width: w, height: h)
            ctx.stroke(rect)
        }

        let result = UIGraphicsGetImageFromCurrentImageContext() ?? image
        UIGraphicsEndImageContext()
        return result
    }

    // MARK: - Save Report
    private func saveReport() {
        let ts = Int(Date().timeIntervalSince1970)
        let origName = "scan_\(patientId)_\(ts).jpg"
        let annName = "scan_\(patientId)_\(ts)_annotated.jpg"

        let originalPath = image.flatMap { saveImageToDocuments($0, fileName: origName) }
        let annotatedPath = (annotatedImage ?? image).flatMap { saveImageToDocuments($0, fileName: annName) }

        // ✅ Save Scan
        let localScan = CoreDataService.shared.insertScan(
            patientId: patientId,
            patientName: patientName,
            scanDate: scanDate,
            isPositive: isPositive,
            numberOfStones: numberOfStones,
            maxMeasurement: maxMeasurement,
            aiConfidence: aiConfidence,
            radiologistText: radiologistText.isEmpty ? nil : radiologistText,
            annotatedImagePath: annotatedPath,
            originalImagePath: originalPath,
            patientAge: patientAge,
            patientGender: patientGender
        )

        // ✅ Save Patient Info
        CoreDataService.shared.savePatient(
            patientId: patientId,
            fullName: patientName,
            age: patientAge,
            gender: patientGender,
            scanDate: scanDate
        )

        FederatedLearningService.shared.trainLocallyIfOptedIn()
        // Also push to PHP backend if we have a remote doctor id
        let doctorId = UserManager.shared.remoteDoctorId
        if doctorId > 0 {
            PHPBackend.saveScan(
                doctorId: doctorId,
                patientId: patientId,
                patientName: patientName,
                scanDate: scanDate,
                isPositive: isPositive,
                stoneCount: numberOfStones,
                largestStoneMm: maxMeasurement,
                aiConfidence: aiConfidence,
                radiologistText: radiologistText.isEmpty ? nil : radiologistText,
                annotatedImageURL: annotatedPath,
                originalImageURL: originalPath,
                patientAge: patientAge,
                patientGender: patientGender
            ) { success in
                if success {
                    print("✅ Scan also saved to PHP backend")
                    localScan.isSyncedToServer = true
                } else {
                    print("⚠️ Scan saved locally but failed to save to backend")
                }
            }
        }
        showSaveSuccess = true
        print("💾 [Report Saved] Patient: \(patientName), ID: \(patientId)")
    }

    // Save UIImage as JPEG into the app's Documents directory and return file path
    private func saveImageToDocuments(_ image: UIImage, fileName: String) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.9) else { return nil }
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let url = docs.appendingPathComponent(fileName)
        do {
            try data.write(to: url, options: .atomic)
            return url.path
        } catch {
            print("❌ Failed to save image to documents:", error)
            return nil
        }
    }
}

