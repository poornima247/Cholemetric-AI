//
//  DetailedReportView.swift
//  GallbladderApp
//

import SwiftUI
import PDFKit
import UIKit

struct DetailedReportView: View {
    @Environment(\.dismiss) var dismiss
    let scanId: String

    @State private var isLoading = true
    @State private var scan: ReportData?
    @State private var annotatedImage: UIImage?
    @State private var originalImage: UIImage?
    @State private var pdfURL: URL?
    @State private var showPDFPreview = false
    @State private var showShareSheet = false
    @State private var showDownloadedPDF = false // For download button

    // New patient info fields (optional)
    @State private var patientAge: Int16 = 0
    @State private var patientGender: String = ""
    @State private var patientScanDate: String = ""

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            if isLoading {
                VStack {
                    ProgressView()
                        .scaleEffect(1.5)
                    Text("Loading report...")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(.top)
                }
            } else if let scan = scan {
                ScrollView {
                    VStack(spacing: 20) {

                        // MARK: - Header
                        VStack(spacing: 0) {
                            ZStack {
                                LinearGradient(colors: [.blue, .blue.opacity(0.7)],
                                               startPoint: .topLeading,
                                               endPoint: .bottomTrailing)
                                    .frame(height: 120)

                                VStack(spacing: 8) {
                                    Image(systemName: "doc.text.fill")
                                        .font(.system(size: 40))
                                        .foregroundColor(.white)
                                    Text("Gallbladder Scan Report")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }

                            // MARK: - Patient Info
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Patient Information")
                                    .font(.system(size: 18, weight: .bold))

                                VStack(spacing: 12) {
                                    ProfessionalInfoRow(icon: "person.fill", label: "Patient ID", value: scan.patientId, color: .blue)
                                    ProfessionalInfoRow(icon: "person.text.rectangle", label: "Patient Name", value: scan.patientName, color: .green)
                                    ProfessionalInfoRow(icon: "calendar", label: "Scan Date", value: patientScanDate, color: .orange)
                                    ProfessionalInfoRow(icon: "heart.text.square.fill", label: "Age", value: patientAge > 0 ? "\(patientAge)" : "—", color: .purple)
                                    ProfessionalInfoRow(icon: "figure.stand", label: "Gender", value: patientGender.isEmpty ? "—" : patientGender, color: .pink)
                                    ProfessionalInfoRow(icon: "stethoscope", label: "Doctor", value: scan.doctorName, color: .teal)
                                }
                            }
                            .padding(20)
                        }
                        .background(Color(.systemBackground))
                        .cornerRadius(20)
                        .shadow(color: Color.black.opacity(0.1), radius: 10)
                        .padding(.horizontal)

                        // MARK: - Images Section
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Image(systemName: "photo.on.rectangle.angled")
                                Text("Medical Imaging")
                                    .font(.system(size: 18, weight: .bold))
                            }
                            .padding(.horizontal)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 20) {
                                    if let originalImage = originalImage {
                                        VStack(spacing: 12) {
                                            Image(uiImage: originalImage)
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 260, height: 260)
                                                .cornerRadius(16)
                                                .shadow(radius: 5)
                                            Text("Original CT Scan")
                                                .font(.subheadline)
                                        }
                                    }
                                    if let annotatedImage = annotatedImage {
                                        VStack(spacing: 12) {
                                            Image(uiImage: annotatedImage)
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 260, height: 260)
                                                .cornerRadius(16)
                                                .shadow(radius: 5)
                                            Text("AI Detection Result")
                                                .font(.subheadline)
                                                .foregroundColor(.orange)
                                        }
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(20)
                        .shadow(color: Color.black.opacity(0.1), radius: 10)
                        .padding(.horizontal)

                        // MARK: - Clinical Analysis
                        VStack(alignment: .leading, spacing: 20) {
                            HStack {
                                Image(systemName: "chart.bar.doc.horizontal")
                                Text("Clinical Analysis")
                                    .font(.system(size: 18, weight: .bold))
                            }

                            HStack {
                                Spacer()
                                VStack(spacing: 8) {
                                    Image(systemName: scan.isPositive ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                                        .font(.system(size: 40))
                                        .foregroundColor(scan.isPositive ? .orange : .green)
                                    Text(scan.isPositive ? "POSITIVE" : "NEGATIVE")
                                        .font(.headline)
                                }
                                Spacer()
                            }

                            Divider()

                            HStack(spacing: 16) {
                                MetricCard(icon: "circle.grid.3x3.fill", title: "Stones Detected", value: "\(scan.stoneCount)", color: .blue)
                                MetricCard(icon: "ruler.fill", title: "Largest Stone", value: String(format: "%.1f mm", scan.largestStoneMm), color: .orange)
                            }

                            VStack(alignment: .leading) {
                                Text("AI Confidence: \(String(format: "%.1f%%", scan.aiConfidence))")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(.purple)
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(20)
                        .shadow(color: Color.black.opacity(0.1), radius: 10)
                        .padding(.horizontal)

                        // MARK: - Buttons
                        VStack(spacing: 15) {
                            // Download PDF Button
                            Button(action: {
                                downloadPDF()
                            }) {
                                Label("Download PDF", systemImage: "arrow.down.doc.fill")
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(Color.blue.gradient)
                                    .cornerRadius(12)
                            }

                            Button(action: { dismiss() }) {
                                Label("Close Report", systemImage: "xmark.circle.fill")
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(Color.gray.gradient)
                                    .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 30)
                    }
                    .padding(.top, 20)
                }
            } else {
                Text("No report found")
                    .font(.headline)
            }
        }
        .navigationTitle("Scan Report")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { loadReportData() }
        .sheet(isPresented: $showPDFPreview) {
            if let pdfURL = pdfURL {
                PDFPreviewView(pdfURL: pdfURL)
            }
        }
        .sheet(isPresented: $showDownloadedPDF) {
            if let pdfURL = pdfURL {
                PDFPreviewView(pdfURL: pdfURL)
            }
        }
    }

    // MARK: - Load Data
    func loadReportData() {
        let doctorEmail = UserManager.shared.userEmail
        guard !doctorEmail.isEmpty else {
            self.isLoading = false
            return
        }

        let scans = CoreDataService.shared.fetchScans(for: doctorEmail)
        if let foundScan = scans.first(where: { $0.id == scanId || $0.patientId == scanId }) {
            DispatchQueue.main.async {
                self.scan = ReportData(
                    id: 0,
                    patientId: foundScan.patientId ?? "",
                    patientName: foundScan.patientName ?? "",
                    scanDate: Self.dateToString(foundScan.scanDate),
                    stoneCount: Int(foundScan.numberOfStones),
                    largestStoneMm: foundScan.maxMeasurement,
                    aiConfidence: foundScan.aiConfidence,
                    isPositive: foundScan.isPositive,
                    annotatedImagePath: foundScan.annotatedImagePath,
                    originalImagePath: foundScan.originalImagePath,
                    radiologistNotes: foundScan.radiologistText,
                    doctorName: UserManager.shared.userName,
                    hospital: "",
                    patientDetails: nil,
                    detections: []
                )

                // Load images (with Documents fallback)
                if let o = foundScan.originalImagePath {
                    if FileManager.default.fileExists(atPath: o), let img = UIImage(contentsOfFile: o) {
                        self.originalImage = img
                    } else {
                        let fileName = URL(fileURLWithPath: o).lastPathComponent
                        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                        let alt = docs.appendingPathComponent(fileName).path
                        if FileManager.default.fileExists(atPath: alt), let img = UIImage(contentsOfFile: alt) {
                            self.originalImage = img
                        }
                    }
                }
                if let a = foundScan.annotatedImagePath {
                    if FileManager.default.fileExists(atPath: a), let img = UIImage(contentsOfFile: a) {
                        self.annotatedImage = img
                    } else {
                        let fileName = URL(fileURLWithPath: a).lastPathComponent
                        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                        let alt = docs.appendingPathComponent(fileName).path
                        if FileManager.default.fileExists(atPath: alt), let img = UIImage(contentsOfFile: alt) {
                            self.annotatedImage = img
                        }
                    }
                }

                // Load patient demographics from the scan object
                self.patientAge = foundScan.patientAge
                self.patientGender = foundScan.patientGender.isEmpty ? "Unknown" : foundScan.patientGender
                self.patientScanDate = Self.dateToString(foundScan.scanDate)

                self.isLoading = false
            }
        } else {
            self.isLoading = false
        }
    }

    // MARK: - PDF Export
    func exportPDF() {
        guard let scan = scan else { return }

        let pdfMetaData = [
            kCGPDFContextCreator: "Gallbladder Detection App",
            kCGPDFContextAuthor: scan.doctorName,
            kCGPDFContextTitle: "Gallbladder Scan Report - \(scan.patientName)"
        ]
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        let pageRect = CGRect(x: 0, y: 0, width: 612, height: 792)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)

        let data = renderer.pdfData { ctx in
            ctx.beginPage()
            var y: CGFloat = 40

            "Gallbladder Scan Report".draw(at: CGPoint(x: 180, y: y),
                                           withAttributes: [.font: UIFont.boldSystemFont(ofSize: 20)])
            y += 40
            "Doctor: \(scan.doctorName)".draw(at: CGPoint(x: 50, y: y),
                                              withAttributes: [.font: UIFont.systemFont(ofSize: 14)])
            y += 25
            "Patient ID: \(scan.patientId)".draw(at: CGPoint(x: 50, y: y),
                                                withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
            y += 20
            "Patient Name: \(scan.patientName)".draw(at: CGPoint(x: 50, y: y),
                                                     withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
            y += 20
            if patientAge > 0 {
                "Age: \(patientAge)".draw(at: CGPoint(x: 50, y: y),
                                          withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
                y += 20
            }
            if !patientGender.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                "Gender: \(patientGender)".draw(at: CGPoint(x: 50, y: y),
                                                withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
                y += 20
            }
            if !patientScanDate.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                "Scan Date: \(patientScanDate)".draw(at: CGPoint(x: 50, y: y),
                                                     withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
                y += 25
            }
            "Result: \(scan.isPositive ? "POSITIVE (Gallstones Detected)" : "NEGATIVE (No Gallstones)")".draw(at: CGPoint(x: 50, y: y),
                                                                                                                withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
            y += 25
            "Stones Detected: \(scan.stoneCount)".draw(at: CGPoint(x: 50, y: y),
                                                       withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
            y += 20
            "Largest Stone: \(String(format: "%.1f mm", scan.largestStoneMm))".draw(at: CGPoint(x: 50, y: y),
                                                                                    withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
            y += 20
            "AI Confidence: \(String(format: "%.1f%%", scan.aiConfidence))".draw(at: CGPoint(x: 50, y: y),
                                                                                 withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
            y += 30

            // Radiologist Notes
            if let notes = scan.radiologistNotes, !notes.isEmpty {
                "Radiologist Notes:".draw(at: CGPoint(x: 50, y: y),
                                          withAttributes: [.font: UIFont.boldSystemFont(ofSize: 14)])
                y += 20
                notes.draw(in: CGRect(x: 50, y: y, width: 500, height: 200),
                           withAttributes: [.font: UIFont.systemFont(ofSize: 12)])
                y += 220
            }

            // Correct Image Order and Orientation — draw UIImage directly
            if let originalImage = originalImage {
                originalImage.draw(in: CGRect(x: 50, y: y, width: 240, height: 240))
                "Original CT Scan".draw(at: CGPoint(x: 100, y: y + 250),
                                        withAttributes: [.font: UIFont.systemFont(ofSize: 12)])
            }
            if let annotatedImage = annotatedImage {
                annotatedImage.draw(in: CGRect(x: 320, y: y, width: 240, height: 240))
                "AI Detection Result".draw(at: CGPoint(x: 370, y: y + 250),
                                           withAttributes: [.font: UIFont.systemFont(ofSize: 12)])
            }
        }

        let fileName = "Gallbladder_Report_\(scan.patientId)_\(Int(Date().timeIntervalSince1970)).pdf"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        try? data.write(to: url)
        pdfURL = url
        showPDFPreview = true
    }
    
    // Generate PDF if missing, but do not open preview (used by Share button)
    func ensurePDFForSharing() {
        if pdfURL != nil { return }
        guard let scan = scan else { return }
        let pdfMetaData = [
            kCGPDFContextCreator: "Gallbladder Detection App",
            kCGPDFContextAuthor: scan.doctorName,
            kCGPDFContextTitle: "Gallbladder Scan Report - \(scan.patientName)"
        ]
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        let pageRect = CGRect(x: 0, y: 0, width: 612, height: 792)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        let data = renderer.pdfData { ctx in
            ctx.beginPage()
            var y: CGFloat = 40
            "Gallbladder Scan Report".draw(at: CGPoint(x: 180, y: y), withAttributes: [.font: UIFont.boldSystemFont(ofSize: 20)])
            y += 40
            "Doctor: \(scan.doctorName)".draw(at: CGPoint(x: 50, y: y), withAttributes: [.font: UIFont.systemFont(ofSize: 14)])
            y += 25
            "Patient ID: \(scan.patientId)".draw(at: CGPoint(x: 50, y: y), withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
            y += 20
            "Patient Name: \(scan.patientName)".draw(at: CGPoint(x: 50, y: y), withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
            y += 20
            if patientAge > 0 { "Age: \(patientAge)".draw(at: CGPoint(x: 50, y: y), withAttributes: [.font: UIFont.systemFont(ofSize: 13)]); y += 20 }
            if !patientGender.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { "Gender: \(patientGender)".draw(at: CGPoint(x: 50, y: y), withAttributes: [.font: UIFont.systemFont(ofSize: 13)]); y += 20 }
            if !patientScanDate.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { "Scan Date: \(patientScanDate)".draw(at: CGPoint(x: 50, y: y), withAttributes: [.font: UIFont.systemFont(ofSize: 13)]); y += 25 }
            "Result: \(scan.isPositive ? "POSITIVE (Gallstones Detected)" : "NEGATIVE (No Gallstones)")".draw(at: CGPoint(x: 50, y: y), withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
            y += 25
            "Stones Detected: \(scan.stoneCount)".draw(at: CGPoint(x: 50, y: y), withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
            y += 20
            "Largest Stone: \(String(format: "%.1f mm", scan.largestStoneMm))".draw(at: CGPoint(x: 50, y: y), withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
            y += 20
            "AI Confidence: \(String(format: "%.1f%%", scan.aiConfidence))".draw(at: CGPoint(x: 50, y: y), withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
            y += 30
            if let notes = scan.radiologistNotes, !notes.isEmpty {
                "Radiologist Notes:".draw(at: CGPoint(x: 50, y: y), withAttributes: [.font: UIFont.boldSystemFont(ofSize: 14)])
                y += 20
                notes.draw(in: CGRect(x: 50, y: y, width: 500, height: 200), withAttributes: [.font: UIFont.systemFont(ofSize: 12)])
                y += 220
            }
            if let originalImage = originalImage {
                originalImage.draw(in: CGRect(x: 50, y: y, width: 240, height: 240))
                "Original CT Scan".draw(at: CGPoint(x: 100, y: y + 250), withAttributes: [.font: UIFont.systemFont(ofSize: 12)])
            }
            if let annotatedImage = annotatedImage {
                annotatedImage.draw(in: CGRect(x: 320, y: y, width: 240, height: 240))
                "AI Detection Result".draw(at: CGPoint(x: 370, y: y + 250), withAttributes: [.font: UIFont.systemFont(ofSize: 12)])
            }
        }
        let fileName = "Gallbladder_Report_\(scan.patientId)_\(Int(Date().timeIntervalSince1970)).pdf"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        try? data.write(to: url)
        pdfURL = url
    }
    
    // MARK: - Download PDF
    func downloadPDF() {
        print("📥 Download PDF button tapped")
        
        guard let scan = scan else {
            print("❌ No scan data available")
            return
        }
        
        // Ensure images are loaded
        guard originalImage != nil || annotatedImage != nil else {
            print("⚠️ Images not loaded yet, waiting...")
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.downloadPDF()
            }
            return
        }
        
        print("✅ Generating PDF...")
        
        // Generate PDF
        let pdfMetaData = [
            kCGPDFContextCreator: "Gallbladder Detection App",
            kCGPDFContextAuthor: scan.doctorName,
            kCGPDFContextTitle: "Gallbladder Scan Report - \(scan.patientName)"
        ]
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        let pageRect = CGRect(x: 0, y: 0, width: 612, height: 792)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        let data = renderer.pdfData { ctx in
            ctx.beginPage()
            var y: CGFloat = 40
            
            // Title
            "Gallbladder Scan Report".draw(
                at: CGPoint(x: 180, y: y),
                withAttributes: [.font: UIFont.boldSystemFont(ofSize: 20)]
            )
            y += 40
            
            // Patient & Doctor Info
            "Doctor: \(scan.doctorName)".draw(at: CGPoint(x: 50, y: y), withAttributes: [.font: UIFont.systemFont(ofSize: 14)])
            y += 25
            "Patient ID: \(scan.patientId)".draw(at: CGPoint(x: 50, y: y), withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
            y += 20
            "Patient Name: \(scan.patientName)".draw(at: CGPoint(x: 50, y: y), withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
            y += 20
            
            if patientAge > 0 {
                "Age: \(patientAge)".draw(at: CGPoint(x: 50, y: y), withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
                y += 20
            }
            
            if !patientGender.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                "Gender: \(patientGender)".draw(at: CGPoint(x: 50, y: y), withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
                y += 20
            }
            
            if !patientScanDate.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                "Scan Date: \(patientScanDate)".draw(at: CGPoint(x: 50, y: y), withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
                y += 25
            }
            
           // Results
            "Result: \(scan.isPositive ? "POSITIVE (Gallstones Detected)" : "NEGATIVE (No Gallstones)")".draw(
                at: CGPoint(x: 50, y: y),
                withAttributes: [.font: UIFont.systemFont(ofSize: 13)]
            )
            y += 25
            "Stones Detected: \(scan.stoneCount)".draw(at: CGPoint(x: 50, y: y), withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
            y += 20
            "Largest Stone: \(String(format: "%.1f mm", scan.largestStoneMm))".draw(at: CGPoint(x: 50, y: y), withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
            y += 20
            "AI Confidence: \(String(format: "%.1f%%", scan.aiConfidence))".draw(at: CGPoint(x: 50, y: y), withAttributes: [.font: UIFont.systemFont(ofSize: 13)])
            y += 30
            
            // Notes
            if let notes = scan.radiologistNotes, !notes.isEmpty {
                "Radiologist Notes:".draw(at: CGPoint(x: 50, y: y), withAttributes: [.font: UIFont.boldSystemFont(ofSize: 14)])
                y += 20
                notes.draw(in: CGRect(x: 50, y: y, width: 500, height: 200), withAttributes: [.font: UIFont.systemFont(ofSize: 12)])
                y += 220
            }
            
            // Images
            if let originalImage = originalImage {
                originalImage.draw(in: CGRect(x: 50, y: y, width: 240, height: 240))
                "Original CT Scan".draw(at: CGPoint(x: 100, y: y + 250), withAttributes: [.font: UIFont.systemFont(ofSize: 12)])
            }
            
            if let annotatedImage = annotatedImage {
                annotatedImage.draw(in: CGRect(x: 320, y: y, width: 240, height: 240))
                "AI Detection Result".draw(at: CGPoint(x: 370, y: y + 250), withAttributes: [.font: UIFont.systemFont(ofSize: 12)])
            }
        }
        
        // Save to Documents directory
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileName = "Gallbladder_Report_\(scan.patientId)_\(Int(Date().timeIntervalSince1970)).pdf"
        let fileURL = documentsPath.appendingPathComponent(fileName)
        
        do {
            try data.write(to: fileURL)
            print("✅ PDF saved to: \(fileURL.path)")
            
            // Directly present Share Sheet
            DispatchQueue.main.async {
                self.presentShareSheet(for: fileURL)
            }
            
        } catch {
            print("❌ Failed to save PDF: \(error.localizedDescription)")
            
            let alert = UIAlertController(title: "Error", message: "Failed to generate PDF: \(error.localizedDescription)", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let rootViewController = windowScene.windows.first?.rootViewController {
                rootViewController.present(alert, animated: true)
            }
        }
    }
    
    // Direct presentation of UIActivityViewController to avoid SwiftUI Sheet bugs
    private func presentShareSheet(for url: URL) {
        let activityVC = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        activityVC.isModalInPresentation = true
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            
            // iPad support
            if let popover = activityVC.popoverPresentationController {
                popover.sourceView = rootVC.view
                popover.sourceRect = CGRect(x: rootVC.view.bounds.midX, y: rootVC.view.bounds.midY, width: 0, height: 0)
                popover.permittedArrowDirections = []
            }
            
            rootVC.present(activityVC, animated: true)
        }
    }

    static func dateToString(_ date: Date?) -> String {
        guard let date = date else { return "Unknown Date" }
        let f = DateFormatter()
        f.dateStyle = .medium
        return f.string(from: date)
    }
}

// MARK: - Supporting Types for DetailedReportView (FILE SCOPE)

struct ReportData: Identifiable {
    let id: Int
    let patientId: String
    let patientName: String
    let scanDate: String
    let stoneCount: Int
    let largestStoneMm: Double
    let aiConfidence: Double
    let isPositive: Bool
    let annotatedImagePath: String?
    let originalImagePath: String?
    let radiologistNotes: String?
    let doctorName: String
    let hospital: String
    let patientDetails: String? // not used now
    let detections: [String]    // not used now
}

struct ProfessionalInfoRow: View {
    let icon: String
    let label: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 20)
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.primary)
        }
        .padding(12)
        .background(Color(.systemBackground))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.gray.opacity(0.12), lineWidth: 1)
        )
    }
}

struct MetricCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                Spacer()
            }
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(color)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(color.opacity(0.08))
        .cornerRadius(12)
    }
}

struct PDFPreviewView: View {
    let pdfURL: URL
    var body: some View {
        PDFKitRepresentedView(url: pdfURL).ignoresSafeArea()
    }
}

struct PDFKitRepresentedView: UIViewRepresentable {
    let url: URL
    func makeUIView(context: Context) -> PDFView {
        let v = PDFView()
        v.autoScales = true
        v.displayDirection = .horizontal
        if let doc = PDFDocument(url: url) { v.document = doc }
        return v
    }
    func updateUIView(_ view: PDFView, context: Context) {
        if let doc = PDFDocument(url: url) { view.document = doc }
    }
}
