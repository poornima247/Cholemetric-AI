//
//  DashboardView.swift
//  GallbladderApp
//

import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var userManager = UserManager.shared
    @State private var showNewAnalysis = false
    @State private var showPatientScans = false
    @State private var showSettings = false
    @State private var showProfile = false
    @State private var showHelp = false
    @State private var totalScans: Int = 0
    @State private var positiveScans: Int = 0
    @State private var negativeScans: Int = 0
    @State private var todaysScans: Int = 0

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // Welcome Header
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text("Welcome back,")
                                        .font(.system(size: 16))
                                        .foregroundColor(.secondary)
                                    Text(userManager.userName)
                                        .font(.system(size: 24, weight: .bold))
                                }

                                Spacer()

                                if let profileImage = appState.profileImage {
                                    Image(uiImage: profileImage)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 50, height: 50)
                                        .clipShape(Circle())
                                } else {
                                    Image(systemName: "person.circle.fill")
                                        .resizable()
                                        .frame(width: 50, height: 50)
                                        .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.9))
                                }
                            }

                            HStack {
                                Image(systemName: "calendar")
                                    .font(.system(size: 14))
                                Text(getCurrentDateString())
                                    .font(.system(size: 14))
                            }
                            .foregroundColor(.secondary)
                        }
                        .padding()
                        .background(Color(red: 0.4, green: 0.5, blue: 0.9).opacity(0.1))
                        .cornerRadius(15)
                        .padding(.horizontal)
                        .padding(.top, 10)

                        // Stats Cards
                        VStack(spacing: 15) {
                            StatCard(
                                icon: "doc.text.fill",
                                title: "Total Scans",
                                value: "\(totalScans)",
                                subtitle: "All time",
                                color: Color(red: 0.4, green: 0.5, blue: 0.9),
                                isLarge: true
                            )

                            HStack(spacing: 15) {
                                StatCard(
                                    icon: "exclamationmark.triangle.fill",
                                    title: "Positive",
                                    value: "\(positiveScans)",
                                    subtitle: "Stones detected",
                                    color: .orange,
                                    isLarge: false
                                )

                                StatCard(
                                    icon: "checkmark.circle.fill",
                                    title: "Negative",
                                    value: "\(negativeScans)",
                                    subtitle: "No stones",
                                    color: .green,
                                    isLarge: false
                                )
                            }

                            if totalScans > 0 {
                                let detectionRate = (Double(positiveScans) / Double(totalScans)) * 100

                                HStack {
                                    Image(systemName: "chart.bar.fill")
                                        .foregroundColor(.purple)

                                    Text("Detection Rate:")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)

                                    Spacer()

                                    Text(String(format: "%.1f%%", detectionRate))
                                        .font(.headline)
                                        .foregroundColor(.purple)
                                }
                                .padding()
                                .background(Color.purple.opacity(0.1))
                                .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal)

                        // Quick Actions
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Quick Actions")
                                .font(.system(size: 18, weight: .semibold))
                                .padding(.horizontal)

                            VStack(spacing: 15) {
                                // New Analysis
                                Button(action: {
                                    showNewAnalysis = true
                                }) {
                                    DashboardButton(icon: "plus.circle.fill", color: Color(red: 0.4, green: 0.5, blue: 0.9), title: "New Analysis")
                                }

                                // Patient History
                                Button(action: {
                                    showPatientScans = true
                                }) {
                                    DashboardButton(icon: "doc.text.magnifyingglass", color: Color(red: 0.0, green: 0.78, blue: 0.65), title: "Patient History")
                                }

                                // Settings
                                Button(action: { showSettings = true }) {
                                    DashboardButton(icon: "gearshape.fill", color: .purple, title: "Settings")
                                }
                            }
                            .padding(.horizontal)
                        }

                        Spacer(minLength: 30)
                    }
                    .padding(.vertical)
                }
            }
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $showNewAnalysis) { 
                NewAnalysisView()
                    .environmentObject(appState)
            }
            .navigationDestination(isPresented: $showPatientScans) { 
                PatientScansView()
                    .environmentObject(appState)
            }
            .navigationDestination(isPresented: $showSettings) { SettingsView() }
            .onAppear {
                // Load scans from database first
                CoreDataService.shared.loadScansFromDatabase()
                // Then sync any unsynced scans
                CoreDataService.shared.syncUnsyncedScansIfPossible()
                // Finally reload dashboard data
                loadDashboardData()
            }
            .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("RefreshDashboard"))) { _ in
                CoreDataService.shared.loadScansFromDatabase()
                loadDashboardData()
            }
        }
    }

    // MARK: - Helpers
    func getCurrentDateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d, yyyy"
        return formatter.string(from: Date())
    }

    func loadDashboardData() {
        guard !userManager.userEmail.isEmpty else {
            totalScans = 0
            positiveScans = 0
            negativeScans = 0
            todaysScans = 0
            return
        }

        let scans = CoreDataService.shared.fetchScans(for: userManager.userEmail)
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        totalScans = scans.count
        positiveScans = scans.filter { $0.isPositive }.count
        negativeScans = scans.filter { !$0.isPositive }.count
        todaysScans = scans.filter {
            if let date = $0.scanDate {
                return calendar.isDate(date, inSameDayAs: today)
            }
            return false
        }.count
    }
}

struct DashboardButton: View {
    let icon: String
    let color: Color
    let title: String

    var body: some View {
        HStack {
            ZStack {
                Circle()
                    .fill(color.opacity(0.1))
                    .frame(width: 50, height: 50)
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(color)
            }

            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)

            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(15)
    }
}
// MARK: - StatCard Component
struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    var subtitle: String = ""
    let color: Color
    var isLarge: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(isLarge ? .title2 : .title3)
                    .foregroundColor(color)

                Spacer()

                if !isLarge {
                    Text(value)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(color)
                }
            }

            if isLarge {
                Text(value)
                    .font(.system(size: 40, weight: .bold))
                    .foregroundColor(color)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(isLarge ? .headline : .subheadline)
                    .fontWeight(.semibold)

                if !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(color.opacity(0.2), lineWidth: 1)
        )
    }
}

