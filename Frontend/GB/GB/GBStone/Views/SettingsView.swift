//
//  SettingsView.swift
//  GallbladderApp
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    @State private var showLogoutAlert = false
    @State private var showContactSupportAlert = false
    @State private var showDeleteAccountAlert = false
    @State private var showDeletePasswordPrompt = false
    @State private var deletePassword = ""
    @State private var showDeleteErrorAlert = false
    @State private var deleteErrorMessage = ""
    @ObservedObject var flService = FederatedLearningService.shared
    
    @AppStorage("isLoggedIn") var isLoggedInYes: Bool = false

    var body: some View {
        // IMPORTANT: No NavigationStack here — inherit from parent NavigationStack
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {

                    // MARK: - Profile Section
                    NavigationLink(destination: ProfileView()) {
                        HStack(spacing: 15) {
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                Color(red: 0.4, green: 0.5, blue: 0.9),
                                                Color(red: 0.5, green: 0.6, blue: 0.95)
                                            ]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 70, height: 70)

                                Image(systemName: "person.fill")
                                    .font(.system(size: 35))
                                    .foregroundColor(.white)
                            }

                            VStack(alignment: .leading, spacing: 5) {
                                Text(appState.currentUser?.username ?? "Dr. John Doe")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundColor(.primary)

                                Text(appState.currentUser?.email ?? "doctor@example.com")
                                    .font(.system(size: 14))
                                    .foregroundColor(.secondary)

                                Text("Radiologist")
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                            }

                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(15)
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)

                    // MARK: - Account Section
                    VStack(alignment: .leading, spacing: 15) {
                        Text("ACCOUNT")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.secondary)
                            .padding(.horizontal)

                        VStack(spacing: 0) {
                            // Dark Mode
                            HStack(spacing: 15) {
                                Image(systemName: "moon.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(.indigo)
                                    .frame(width: 30)

                                Text("Dark Mode")
                                    .font(.system(size: 16))
                                    .foregroundColor(.primary)

                                Spacer()
                                Toggle("", isOn: $appState.isDarkMode)
                                    .labelsHidden()
                            }
                            .padding()
                        }
                        .background(Color(.systemBackground))
                        .cornerRadius(15)
                        .padding(.horizontal)
                    }

                    // MARK: - Support Section
                    VStack(alignment: .leading, spacing: 15) {
                        Text("SUPPORT")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.secondary)
                            .padding(.horizontal)

                        VStack(spacing: 0) {
                            // Help & FAQ
                            NavigationLink {
                                HelpView()
                            } label: {
                                HStack(spacing: 15) {
                                    Image(systemName: "questionmark.circle.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.9))
                                        .frame(width: 30)

                                    Text("Help & FAQ")
                                        .font(.system(size: 16))
                                        .foregroundColor(.primary)

                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 14))
                                        .foregroundColor(.secondary)
                                }
                                .padding()
                            }

                            Divider().padding(.leading, 60)

                            // Contact Support
                            Button(action: {
                                if let url = URL(string: "mailto:support@choliscan.com?subject=Support%20Request&body=Please%20describe%20your%20issue:"),
                                   UIApplication.shared.canOpenURL(url) {
                                    UIApplication.shared.open(url)
                                } else {
                                    showContactSupportAlert = true
                                }
                            }) {
                                HStack(spacing: 15) {
                                    Image(systemName: "envelope.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(Color(red: 0.0, green: 0.78, blue: 0.65))
                                        .frame(width: 30)

                                    Text("Contact Support")
                                        .font(.system(size: 16))
                                        .foregroundColor(.primary)

                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 14))
                                        .foregroundColor(.secondary)
                                }
                                .padding()
                            }
                        }
                        .background(Color(.systemBackground))
                        .cornerRadius(15)
                        .padding(.horizontal)
                    }

                    // MARK: - AI Model Section
                    VStack(alignment: .leading, spacing: 15) {
                        Text("AI MODEL")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.secondary)
                            .padding(.horizontal)

                        VStack(spacing: 0) {
                            ModelInfoRow(title: "Online Model", value: "YOLOv8 (Flask server)")
                            Divider().padding(.leading, 20)
                            ModelInfoRow(title: "Offline Model", value: "TensorFlow Lite (best.tflite)")
                            Divider().padding(.leading, 20)
                            ModelInfoRow(title: "Input Size", value: "CT slice, auto-resized to 640x640")
                            Divider().padding(.leading, 20)
                            ModelInfoRow(title: "Outputs", value: "Stone count, largest stone (mm), bounding boxes")
                            Divider().padding(.leading, 20)
                            ModelInfoRow(title: "Deployment", value: "Online via Flask, offline on-device TFLite")
                            Divider().padding(.leading, 20)
                            ModelInfoRow(title: "Last Updated", value: "Nov 2025")
                        }
                        .background(Color(.systemBackground))
                        .cornerRadius(15)
                        .padding(.horizontal)
                    }

                    // MARK: - Privacy & Legal Section
                    VStack(alignment: .leading, spacing: 15) {
                        Text("PRIVACY & LEGAL")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.secondary)
                            .padding(.horizontal)

                        VStack(spacing: 0) {
                            // Federated Learning Toggle
                            HStack(spacing: 15) {
                                Image(systemName: "brain.head.profile")
                                    .font(.system(size: 20))
                                    .foregroundColor(.purple)
                                    .frame(width: 30)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Federated Learning")
                                        .font(.system(size: 16))
                                    Text("Help improve the model by sharing anonymized updates. No images leave the device.")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }

                                Spacer()
                                Toggle("", isOn: $flService.optIn)
                                    .labelsHidden()
                            }
                            .padding()

                            Divider().padding(.leading, 60)

                            // Legal Information Button (opens both Privacy & Terms)
                            Button(action: {
                                if let url = URL(string: "http://14.139.187.229:8081/sept_batch2025/cholemetric/legal.php") {
                                    UIApplication.shared.open(url)
                                }
                            }) {
                                HStack {
                                    Image(systemName: "doc.text.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(.blue)
                                        .frame(width: 30)

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Legal Information")
                                            .font(.system(size: 16))
                                        Text("Privacy Policy & Terms of Service")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }

                                    Spacer()
                                    Image(systemName: "arrow.up.right.square")
                                        .font(.system(size: 14))
                                        .foregroundColor(.secondary)
                                }
                                .padding()
                            }
                            .foregroundColor(.primary)
                        }
                        .background(Color(.systemBackground))
                        .cornerRadius(15)
                        .padding(.horizontal)
                    }

                    // MARK: - About Section
                    VStack(alignment: .leading, spacing: 15) {
                        Text("ABOUT")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.secondary)
                            .padding(.horizontal)

                        VStack(spacing: 0) {
                            ModelInfoRow(title: "App Version", value: "1.0.0")
                            Divider().padding(.leading, 20)
                            ModelInfoRow(title: "Build", value: "2025.10.08")
                        }
                        .background(Color(.systemBackground))
                        .cornerRadius(15)
                        .padding(.horizontal)
                    }

                    // MARK: - Delete Account Button
                    Button(action: { showDeleteAccountAlert = true }) {
                        HStack {
                            Image(systemName: "trash.fill")
                            Text("Delete Account")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color(.systemBackground))
                        .cornerRadius(15)
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    // MARK: - Logout Button
                    Button(action: { showLogoutAlert = true }) {
                        HStack {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                            Text("Logout")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color(.systemBackground))
                        .cornerRadius(15)
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    .padding(.bottom, 40)
                }
                .padding(.top, 20)
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.large)
        .alert("Logout", isPresented: $showLogoutAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Logout", role: .destructive) {
                UserManager.shared.clearUserData()
                isLoggedInYes = false
                appState.isLoggedIn = false
                appState.currentUser = nil
              
                print("👋 User logged out successfully.")
            }
        } message: {
            Text("Are you sure you want to logout?")
        }
        .alert("Contact Support", isPresented: $showContactSupportAlert) {
            Button("OK", role: .cancel) {
               
            }
        } message: {
            Text("Please email us at support@choliscan.com for assistance.")
        }
        .alert("Delete Account", isPresented: $showDeleteAccountAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Continue", role: .destructive) {
                showDeletePasswordPrompt = true
            }
        } message: {
            Text("Are you sure you want to delete your account? This action cannot be undone and will permanently delete all your data.")
        }
        .alert("Enter Password", isPresented: $showDeletePasswordPrompt) {
            SecureField("Password", text: $deletePassword)
            Button("Cancel", role: .cancel) {
                deletePassword = ""
            }
            Button("Delete", role: .destructive) {
                deleteAccountWithPassword()
            }
        } message: {
            Text("Please enter your password to confirm account deletion.")
        }
        .alert("Error", isPresented: $showDeleteErrorAlert) {
            Button("OK", role: .cancel) {
                deletePassword = ""
            }
        } message: {
            Text(deleteErrorMessage)
        }
        // Observe federated learning opt-in changes and log them
        .onChange(of: flService.optIn) { oldValue, newValue in
            print("🔔 Federated Learning \(newValue ? "Enabled" : "Disabled")")
        }
    }
    
    // MARK: - Delete Account Function
    private func deleteAccountWithPassword() {
        guard let email = appState.currentUser?.email, !deletePassword.isEmpty else {
            deleteErrorMessage = "Invalid email or password"
            showDeleteErrorAlert = true
            deletePassword = ""
            return
        }
        
        guard let url = URL(string: "http://14.139.187.229:8081/sept_batch2025/cholemetric/delete.php") else {
            deleteErrorMessage = "Invalid server URL"
            showDeleteErrorAlert = true
            deletePassword = ""
            return
        }
        
        let requestBody: [String: String] = [
            "email": email,
            "password": deletePassword
        ]
        
        guard let jsonData = try? JSONSerialization.data(withJSONObject: requestBody) else {
            deleteErrorMessage = "Failed to prepare request"
            showDeleteErrorAlert = true
            deletePassword = ""
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = jsonData
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    deleteErrorMessage = "Network error: \(error.localizedDescription)"
                    showDeleteErrorAlert = true
                    deletePassword = ""
                    return
                }
                
                guard let data = data,
                      let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                      let success = json["success"] as? Bool else {
                    deleteErrorMessage = "Invalid server response"
                    showDeleteErrorAlert = true
                    deletePassword = ""
                    return
                }
                
                if success {
                    // Account deleted successfully
                    UserManager.shared.clearUserData()
                    isLoggedInYes = false
                    appState.isLoggedIn = false
                    appState.currentUser = nil
                    deletePassword = ""
                    print("✅ Account deleted successfully")
                } else {
                    let errorMsg = json["error"] as? String ?? "Failed to delete account"
                    deleteErrorMessage = errorMsg
                    showDeleteErrorAlert = true
                    deletePassword = ""
                }
            }
        }.resume()
    }
}

struct ModelInfoRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 16))
                .foregroundColor(.primary)
            Spacer()
            Text(value)
                .font(.system(size: 16))
                .foregroundColor(.secondary)
        }
        .padding()
    }
}

struct SettingsRow: View {
    let icon: String
    let color: Color
    let title: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
                .frame(width: 30)

            Text(title)
                .font(.system(size: 16))
                .foregroundColor(.primary)

            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
        }
        .padding()
    }
}

