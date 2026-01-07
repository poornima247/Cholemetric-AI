//
//  LoginView.swift
//  GallbladderApp
//

import SwiftUI
import Foundation

// MARK: - Login View
struct LoginView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) var dismiss

    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var showForgotPassword = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var isLoggingIn = false
    
    
    @AppStorage("isLoggedIn") var isLoggedInYes: Bool = false


    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 25) {
                    // Header
                    VStack(spacing: 15) {
                        ZStack {
                            Circle()
                                .fill(LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 0.0, green: 0.78, blue: 0.65),
                                        Color(red: 0.0, green: 0.68, blue: 0.55)
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ))
                                .frame(width: 100, height: 100)
                                .shadow(color: Color(red: 0.0, green: 0.78, blue: 0.65).opacity(0.3), radius: 10, x: 0, y: 5)

                            Image(systemName: "stethoscope")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 50, height: 50)
                                .foregroundColor(.white)
                        }

                        VStack(spacing: 8) {
                            Text("Cholemetric")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.primary)

                            Text("Advanced Radiology AI Platform")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.secondary)

                            Text("For Medical Professionals")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                                .padding(.top, 4)
                        }
                    }
                    .padding(.top, 20)

                    // Form
                    VStack(spacing: 25) {
                        VStack(spacing: 20) {
                            // Email
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Email Address")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(.primary)

                                HStack(spacing: 12) {
                                    Image(systemName: "envelope.fill")
                                        .foregroundColor(Color(red: 0.0, green: 0.78, blue: 0.65))
                                    TextField("Enter your professional email", text: $email)
                                        .textContentType(.emailAddress)
                                        .autocapitalization(.none)
                                        .keyboardType(.emailAddress)
                                        .font(.system(size: 16))
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .background(Color(.systemBackground))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                )
                            }

                            // Password
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Password")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(.primary)

                                HStack(spacing: 12) {
                                    Image(systemName: "lock.fill")
                                        .foregroundColor(Color(red: 0.0, green: 0.78, blue: 0.65))

                                    if showPassword {
                                        TextField("Enter your password", text: $password)
                                            .font(.system(size: 16))
                                    } else {
                                        SecureField("Enter your password", text: $password)
                                            .font(.system(size: 16))
                                    }

                                    Button(action: { showPassword.toggle() }) {
                                        Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                            .foregroundColor(.gray)
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .background(Color(.systemBackground))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 25)
                        .background(Color(.systemBackground))
                        .cornerRadius(20)
                        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)

                        // Forgot Password
                        HStack {
                            Spacer()
                            Button(action: { showForgotPassword = true }) {
                                Text("Forgot Password?")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(Color(red: 0.0, green: 0.78, blue: 0.65))
                            }
                        }
                        .padding(.horizontal, 20)

                        // Login Button
                        Button(action: login) {
                            HStack(spacing: 10) {
                                Image(systemName: "arrow.right.circle.fill")
                                    .font(.system(size: 18))
                                Text("Sign In")
                                    .font(.system(size: 18, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 55)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 0.0, green: 0.78, blue: 0.65),
                                        Color(red: 0.0, green: 0.68, blue: 0.55)
                                    ]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(15)
                        }
                        .disabled(email.isEmpty || password.isEmpty || isLoggingIn)
                        .opacity(email.isEmpty || password.isEmpty || isLoggingIn ? 0.6 : 1.0)
                        .shadow(color: Color(red: 0.0, green: 0.78, blue: 0.65).opacity(0.3), radius: 10, x: 0, y: 5)
                        .padding(.horizontal, 20)

                        // Sign Up Link
                        HStack(spacing: 5) {
                            Text("New to Cholemetric?")
                                .foregroundColor(.secondary)
                                .font(.system(size: 15))
                            NavigationLink(destination: SignupView()) {
                                Text("Create Account")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(Color(red: 0.0, green: 0.78, blue: 0.65))
                            }
                        }
                        .padding(.top, 15)
                        .padding(.horizontal, 20)
                    }

                    VStack(spacing: 8) {
                        Text("🔒 Secure Medical Platform")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.secondary)

                        Text("For Licensed Medical Professionals Only")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 30)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarHidden(false)
        .sheet(isPresented: $showForgotPassword) {
            ForgotPasswordView()
        }
        .alert("Login", isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - Login Logic
    private func login() {
        guard !email.isEmpty, !password.isEmpty else {
            alertMessage = "Please enter both email and password."
            showAlert = true
            return
        }

        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        isLoggingIn = true

        PHPBackend.login(email: normalizedEmail, password: password) { result in
            DispatchQueue.main.async {
                self.isLoggingIn = false

                switch result {
                case .failure(let error):
                    self.alertMessage = error.localizedDescription
                    self.showAlert = true

                case .success(let doctor):
                    // Update UserManager
                    UserManager.shared.userId = String(doctor.id)
                    UserManager.shared.remoteDoctorId = doctor.id
                    UserManager.shared.userName = doctor.full_name
                    UserManager.shared.userEmail = normalizedEmail
                    UserManager.shared.userHospital = doctor.hospital ?? ""
                    UserManager.shared.saveToDefaults()

                    let user = User(
                        id: String(doctor.id),
                        username: doctor.full_name,
                        email: normalizedEmail,
                        fullName: doctor.full_name,
                        role: "Radiologist",
                        hospital: doctor.hospital ?? "",
                        specialization: doctor.specialization ?? "Radiologist"
                    )

                    self.appState.currentUser = user
                    self.isLoggedInYes = true
                    self.appState.isLoggedIn = true
                }
            }
        }
    }
}

