//
//  PatientScansView.swift
//  GallbladderApp
//

import SwiftUI

struct PatientScansView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var userManager = UserManager.shared
    @EnvironmentObject var appState: AppState
    @State private var searchText = ""
    @State private var selectedScan: ScanResult?
    @State private var scans: [ScanResult] = []
    @State private var isLoading = true
    @State private var showDeleteAllAlert = false
    @State private var scanToDelete: ScanResult?
    
    // Filter logic for search bar
    var filteredScans: [ScanResult] {
        if searchText.isEmpty {
            return scans
        } else {
            return scans.filter { scan in
                scan.patientId.localizedCaseInsensitiveContains(searchText) ||
                scan.patientName.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 🔍 Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    TextField("Search by Patient ID or Name", text: $searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                    
                    if !searchText.isEmpty {
                        Button(action: { searchText = "" }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(12)
                .padding()
                
                // 📋 Scan List with Toolbar
                if isLoading {
                    VStack {
                        ProgressView()
                            .scaleEffect(1.5)
                        Text("Loading scans...")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(.top)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(spacing: 15) {
                            ForEach(filteredScans) { scan in
                                ScanCard(scan: scan, onDelete: {
                                    scanToDelete = scan
                                })
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(role: .destructive) {
                                        scanToDelete = scan
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                            
                            // If no scans found
                            if filteredScans.isEmpty {
                                VStack(spacing: 10) {
                                    Image(systemName: "doc.text.magnifyingglass")
                                        .font(.system(size: 50))
                                        .foregroundColor(.gray)
                                    Text(searchText.isEmpty ? "No scans yet" : "No scans found")
                                        .font(.system(size: 16))
                                        .foregroundColor(.secondary)
                                    
                                    if searchText.isEmpty {
                                        Text("Upload your first CT scan to get started")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                            .multilineTextAlignment(.center)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.top, 60)
                            }
                        }
                        .padding()
                    }
                }
            }
        }
        .navigationTitle("Patient Scans")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                if !scans.isEmpty {
                    Button(action: { showDeleteAllAlert = true }) {
                        HStack(spacing: 4) {
                            Image(systemName: "trash")
                            Text("Clear History")
                        }
                        .foregroundColor(.red)
                        .font(.system(size: 14, weight: .medium))
                    }
                }
            }
        }
        .alert("Delete Report", isPresented: .constant(scanToDelete != nil)) {
            Button("Cancel", role: .cancel) {
                scanToDelete = nil
            }
            Button("Delete", role: .destructive) {
                if let scan = scanToDelete {
                    deleteSingleReport(scan)
                    scanToDelete = nil
                }
            }
        } message: {
            Text("Are you sure you want to delete this report? This action cannot be undone.")
        }
        .alert("Clear All History", isPresented: $showDeleteAllAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Clear All", role: .destructive) {
                deleteAllReports()
            }
        } message: {
            Text("Are you sure you want to delete all patient scan reports? This action cannot be undone.")
        }
        .onAppear {
            // First load from database/cache, then load into view
            CoreDataService.shared.loadScansFromDatabase {
                loadPatientScans()
            }
        }
    }
    
    // MARK: - Load Patient Scans from Core Data
    func loadPatientScans() {
        let userEmail = userManager.userEmail.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !userEmail.isEmpty else {
            isLoading = false
            scans = []
            return
        }
        
        DispatchQueue.global(qos: .userInitiated).async {
            let coreDataScans = CoreDataService.shared.fetchScans(for: userEmail)
            
            let converted: [ScanResult] = coreDataScans.map { scan in
                ScanResult(
                    id: scan.id ?? "",
                    patientId: scan.patientId ?? "",
                    patientName: scan.patientName ?? "",
                    scanDate: Self.dateToString(scan.scanDate),
                    isPositive: scan.isPositive,
                    numberOfStones: Int(scan.numberOfStones),
                    maxMeasurement: scan.maxMeasurement,
                    aiConfidence: scan.aiConfidence,
                    radiologistText: scan.radiologistText
                )
            }
            
            DispatchQueue.main.async {
                self.scans = converted
                self.isLoading = false
            }
        }
    }
    
    // MARK: - Helper (Date Formatting)
    static func dateToString(_ date: Date?) -> String {
        guard let date = date else { return "Unknown Date" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
    
    // MARK: - Delete Single Report
    func deleteSingleReport(_ scan: ScanResult) {
        CoreDataService.shared.deleteScan(withId: scan.id)
        print("🗑️ Deleted report for \(scan.patientName) (ID: \(scan.patientId))")
        loadPatientScans()
    }
    
    // MARK: - Delete All Reports
    func deleteAllReports() {
        let userEmail = userManager.userEmail.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !userEmail.isEmpty else { return }
        
        let allScans = CoreDataService.shared.fetchScans(for: userEmail)
        let count = allScans.count
        
        for scan in allScans {
            CoreDataService.shared.deleteScan(scan)
        }
        
        print("🗑️ Cleared all (\(count)) patient scan reports for \(userEmail)")
        loadPatientScans()
    }
}

// MARK: - ScanCard Component (UI for each scan)
struct ScanCard: View {
    let scan: ScanResult
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Text("Patient ID: \(scan.patientId)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.9))
                
                Spacer()
                
                Text(scan.isPositive ? "Positive" : "Negative")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(scan.isPositive ? Color.red : Color.green)
                    .cornerRadius(12)
            }
            
            Text(scan.scanDate)
                .font(.system(size: 13))
                .foregroundColor(.secondary)
            
            Divider()
            
            // Details
            HStack {
                VStack(alignment: .leading, spacing: 5) {
                    Text("Max Measurement")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    Text(String(format: "%.1f mm", scan.maxMeasurement))
                        .font(.system(size: 16, weight: .bold))
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 5) {
                    Text("AI Confidence")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    Text(String(format: "%.1f%%", scan.aiConfidence))
                        .font(.system(size: 16, weight: .bold))
                }
            }
            
            // Action buttons
            HStack(spacing: 15) {
                NavigationLink(destination: DetailedReportView(scanId: scan.id)) {
                    HStack {
                        Text("View Report")
                            .font(.system(size: 14, weight: .medium))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 12))
                    }
                    .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.9))
                }
                
                Spacer()
                
                Button(action: onDelete) {
                    HStack(spacing: 4) {
                        Image(systemName: "trash")
                            .font(.system(size: 12))
                        Text("Delete")
                            .font(.system(size: 14, weight: .medium))
                    }
                    .foregroundColor(.red)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(15)
    }
}

