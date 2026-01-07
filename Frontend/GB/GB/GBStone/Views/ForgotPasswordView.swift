//
//  ForgotPasswordView.swift
//  GallbladderApp
//

import SwiftUI

struct ForgotPasswordView: View {
    @Environment(\.dismiss) var dismiss
    @State private var email = ""
    @State private var isLoading = false
    @State private var showAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var resetSuccess = false

    // Local-only reset flow
    @State private var emailValidated = false
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    // Eye toggles
    @State private var showNewPassword = false
    @State private var showConfirmPassword = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 30) {
                        // Header
                        VStack(spacing: 15) {
                            Image(systemName: "lock.rotation")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 80, height: 80)
                                .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.9))
                            
                            Text("Forgot Password?")
                                .font(.system(size: 28, weight: .bold))
                            
                            Text("Enter your email address and we'll send you instructions to reset your password.")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                        .padding(.top, 40)
                        
                        // Email Input
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Email Address")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.secondary)
                            
                            HStack {
                                Image(systemName: "envelope")
                                    .foregroundColor(.gray)
                                TextField("Enter your email", text: $email)
                                    .textContentType(.emailAddress)
                                    .autocapitalization(.none)
                                    .keyboardType(.emailAddress)
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(12)
                        }
                        .padding(.horizontal)

                        // If email validated, show local reset fields
                        if emailValidated {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Set New Password")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.secondary)

                                // New password with eye toggle and no autofill suggestion
                                HStack {
                                    Group {
                                        if showNewPassword {
                                            TextField("New password", text: $newPassword)
                                        } else {
                                            SecureField("New password", text: $newPassword)
                                        }
                                    }
                                    .textContentType(.oneTimeCode)
                                    .autocorrectionDisabled(true)
                                    .textInputAutocapitalization(.never)

                                    Button(action: { showNewPassword.toggle() }) {
                                        Image(systemName: showNewPassword ? "eye.slash.fill" : "eye.fill")
                                            .foregroundColor(.gray)
                                    }
                                }
                                .padding()
                                .background(Color(.systemBackground))
                                .cornerRadius(12)

                                // Confirm password with eye toggle and no autofill suggestion
                                HStack {
                                    Group {
                                        if showConfirmPassword {
                                            TextField("Confirm new password", text: $confirmPassword)
                                        } else {
                                            SecureField("Confirm new password", text: $confirmPassword)
                                        }
                                    }
                                    .textContentType(.oneTimeCode)
                                    .autocorrectionDisabled(true)
                                    .textInputAutocapitalization(.never)

                                    Button(action: { showConfirmPassword.toggle() }) {
                                        Image(systemName: showConfirmPassword ? "eye.slash.fill" : "eye.fill")
                                            .foregroundColor(.gray)
                                    }
                                }
                                .padding()
                                .background(Color(.systemBackground))
                                .cornerRadius(12)

                                Button(action: saveNewPassword) {
                                    if isLoading {
                                        ProgressView().progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    } else {
                                        Text("Save New Password")
                                            .font(.system(size: 18, weight: .semibold))
                                    }
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background((newPassword.isEmpty || confirmPassword.isEmpty) ? Color.gray : Color.green)
                                .cornerRadius(12)
                                .disabled(newPassword.isEmpty || confirmPassword.isEmpty || isLoading)
                            }
                            .padding(.horizontal)
                        } else {
                            // Validate email button
                            Button(action: validateEmailLocally) {
                                if isLoading {
                                    ProgressView().progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Text("Validate Email")
                                        .font(.system(size: 18, weight: .semibold))
                                }
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(email.isEmpty ? Color.gray : Color(red: 0.4, green: 0.5, blue: 0.9))
                            .cornerRadius(12)
                            .padding(.horizontal)
                            .disabled(email.isEmpty || isLoading)
                        }
                        
                        // Back to Login
                        Button(action: { dismiss() }) {
                            HStack {
                                Image(systemName: "arrow.left")
                                Text("Back to Login")
                            }
                            .font(.system(size: 16))
                            .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.9))
                        }
                        .padding(.top, 10)
                    }
                }
            }
            .navigationBarHidden(true)
            .alert(alertTitle, isPresented: $showAlert) {
                Button("OK") {
                    if resetSuccess {
                        dismiss()
                    }
                }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    // MARK: - Local-only Reset using UserDefaults/CoreData
    // Step 1: Validate that the email exists locally on this device
    func validateEmailLocally() {
        let normalized = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !normalized.isEmpty else { return }
        isLoading = true

        PHPBackend.validateEmail(email: normalized) { result in
            DispatchQueue.main.async {
                self.isLoading = false
                switch result {
                case .success:
                    self.emailValidated = true
                    self.alertTitle = "Verified"
                    self.alertMessage = "Email found in server. You can set a new password."
                    self.resetSuccess = false
                    self.showAlert = true
                case .failure(let error):
                    self.alertTitle = "Not Found"
                    self.alertMessage = error.localizedDescription
                    self.resetSuccess = false
                    self.showAlert = true
                }
            }
        }
    }

    // Step 2: Save the new password locally
    func saveNewPassword() {
        let normalized = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !normalized.isEmpty else { return }
        guard newPassword == confirmPassword else {
            showError("Passwords do not match.")
            return
        }
        guard newPassword.count >= 6 else {
            showError("Password must be at least 6 characters.")
            return
        }
        isLoading = true

        PHPBackend.resetPassword(email: normalized, newPassword: newPassword) { result in
            DispatchQueue.main.async {
                self.isLoading = false
                switch result {
                case .success:
                    self.resetSuccess = true
                    self.alertTitle = "Password Updated"
                    self.alertMessage = "Your password was updated on the server. Use the new password to log in."
                    self.showAlert = true
                case .failure(let error):
                    self.showError(error.localizedDescription)
                }
            }
        }
    }
    
    func showError(_ message: String) {
        alertTitle = "Error"
        alertMessage = message
        resetSuccess = false
        showAlert = true
    }
}
