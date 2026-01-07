//
//  ProfileView.swift
//  GallbladderApp
//

import SwiftUI
import UIKit

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var userManager = UserManager.shared
    @Environment(\.dismiss) var dismiss

    @State private var fullName = ""
    @State private var email = ""
    @State private var hospital = ""
    @State private var specialization = ""
    @State private var showChangePassword = false
    @State private var showImagePicker = false
    @State private var showSaveAlert = false
    @State private var isSaving = false

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 25) {
                    // Profile Picture
                    VStack(spacing: 15) {
                        ZStack {
                            if let image = appState.profileImage {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 120, height: 120)
                                    .clipShape(Circle())
                            } else {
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
                                    .frame(width: 120, height: 120)
                                    .overlay(
                                        Image(systemName: "person.fill")
                                            .font(.system(size: 50))
                                            .foregroundColor(.white)
                                    )
                            }

                            // Edit button
                            Button(action: { showImagePicker = true }) {
                                Circle()
                                    .fill(Color(red: 0.4, green: 0.5, blue: 0.9))
                                    .frame(width: 36, height: 36)
                                    .overlay(
                                        Image(systemName: "camera.fill")
                                            .font(.system(size: 16))
                                            .foregroundColor(.white)
                                    )
                            }
                            .offset(x: 40, y: 40)
                        }

                        Text(appState.currentUser?.username ?? "User")
                            .font(.system(size: 24, weight: .bold))

                        Text("Radiologist")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)

                        // Remove Photo Button
                        if appState.profileImage != nil {
                            Button(action: {
                                appState.profileImage = nil
                            }) {
                                Text("Remove Photo")
                                    .font(.system(size: 14))
                                    .foregroundColor(.red)
                            }
                            .padding(.top, 5)
                        }
                    }
                    .padding(.top, 20)

                    // Edit Form
                    VStack(spacing: 20) {
                        // Full Name
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Full Name")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.secondary)

                            TextField("Enter full name", text: $fullName)
                                .padding()
                                .background(Color(.systemBackground))
                                .cornerRadius(12)
                        }

                        // Email
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Email Address")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.secondary)

                            TextField("Enter email", text: $email)
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                                .padding()
                                .background(Color(.systemBackground))
                                .cornerRadius(12)
                        }

                        // Hospital
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Hospital/Clinic")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.secondary)

                            TextField("Enter hospital name", text: $hospital)
                                .padding()
                                .background(Color(.systemBackground))
                                .cornerRadius(12)
                        }

                        // Specialization
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Specialization")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.secondary)

                            TextField("Enter specialization", text: $specialization)
                                .padding()
                                .background(Color(.systemBackground))
                                .cornerRadius(12)
                        }

                        // Change Password Button
                        Button(action: { showChangePassword = true }) {
                            HStack {
                                Image(systemName: "lock.rotation")
                                Text("Change Password")
                                    .font(.system(size: 16, weight: .medium))
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 14))
                            }
                            .foregroundColor(.primary)
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal)

                    // Save Button
                    Button(action: saveProfile) {
                        if isSaving {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Text("Save Changes")
                                .font(.system(size: 18, weight: .semibold))
                        }
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(isSaving ? Color.gray : Color(red: 0.4, green: 0.5, blue: 0.9))
                    .cornerRadius(12)
                    .disabled(isSaving)
                    .padding(.horizontal)
                    .padding(.bottom, 30)
                }
            }
        }
        .navigationTitle("Edit Profile")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(image: $appState.profileImage)
        }
        .sheet(isPresented: $showChangePassword) {
            // present change password inside its own nav stack as a sheet (keeps Cancel toolbar)
            NavigationStack { ChangePasswordView() }
        }
        .alert("Profile Updated", isPresented: $showSaveAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Your profile has been updated successfully.")
        }
        .onAppear {
            loadProfile()
        }
    }

    private func loadProfile() {
        // Load from UserManager
        fullName = userManager.userName
        email = userManager.userEmail
        hospital = userManager.userHospital
        specialization = appState.currentUser?.specialization ?? ""
    }

    private func saveProfile() {
        // Validation
        guard !fullName.isEmpty else { return }
        guard !email.isEmpty, email.contains("@") else { return }

        isSaving = true

        // Update UserManager (syncs to Dashboard automatically)
        userManager.updateProfile(
            name: fullName,
            email: email,
            hospital: hospital
        )

        // Simulate API call delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            isSaving = false
            showSaveAlert = true

        }
    }
}

struct ChangePasswordView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var userManager = UserManager.shared
    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var showCurrentPassword = false
    @State private var showNewPassword = false
    @State private var showConfirmPassword = false
    @State private var isChanging = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var alertTitle = ""

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // Current Password
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Current Password")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.secondary)

                            HStack {
                                if showCurrentPassword {
                                    TextField("Enter current password", text: $currentPassword)
                                } else {
                                    SecureField("Enter current password", text: $currentPassword)
                                }

                                Button(action: { showCurrentPassword.toggle() }) {
                                    Image(systemName: showCurrentPassword ? "eye.slash" : "eye")
                                        .foregroundColor(.gray)
                                }
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(12)
                        }

                        // New Password
                        VStack(alignment: .leading, spacing: 8) {
                            Text("New Password")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.secondary)

                            HStack {
                                if showNewPassword {
                                    TextField("Enter new password", text: $newPassword)
                                } else {
                                    SecureField("Enter new password", text: $newPassword)
                                }

                                Button(action: { showNewPassword.toggle() }) {
                                    Image(systemName: showNewPassword ? "eye.slash" : "eye")
                                        .foregroundColor(.gray)
                                }
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(12)
                        }

                        // Confirm Password
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Confirm New Password")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.secondary)

                            HStack {
                                if showConfirmPassword {
                                    TextField("Confirm new password", text: $confirmPassword)
                                } else {
                                    SecureField("Confirm new password", text: $confirmPassword)
                                }

                                Button(action: { showConfirmPassword.toggle() }) {
                                    Image(systemName: showConfirmPassword ? "eye.slash" : "eye")
                                        .foregroundColor(.gray)
                                }
                            }
                            .padding()
                            .background(Color(.systemBackground))
                            .cornerRadius(12)
                        }

                        // Change Password Button
                        Button(action: changePassword) {
                            if isChanging {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Change Password")
                                    .font(.system(size: 18, weight: .semibold))
                            }
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(isButtonDisabled ? Color.gray : Color(red: 0.4, green: 0.5, blue: 0.9))
                        .cornerRadius(12)
                        .disabled(isButtonDisabled || isChanging)
                    }
                    .padding()
                }
            }
            .navigationTitle("Change Password")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.9))
                    .disabled(isChanging)
                }
            }
            .alert(alertTitle, isPresented: $showAlert) {
                Button("OK") {
                    if alertTitle == "Success" {
                        dismiss()
                    }
                }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private var isButtonDisabled: Bool {
        currentPassword.isEmpty || newPassword.isEmpty || confirmPassword.isEmpty || newPassword != confirmPassword
    }
    
    private func changePassword() {
        guard newPassword == confirmPassword else {
            alertTitle = "Error"
            alertMessage = "New passwords do not match"
            showAlert = true
            return
        }
        
        guard newPassword.count >= 6 else {
            alertTitle = "Error"
            alertMessage = "Password must be at least 6 characters"
            showAlert = true
            return
        }
        
        isChanging = true
        
        PHPBackend.changePassword(
            email: userManager.userEmail,
            oldPassword: currentPassword,
            newPassword: newPassword
        ) { result in
            DispatchQueue.main.async {
                isChanging = false
                switch result {
                case .success:
                    alertTitle = "Success"
                    alertMessage = "Your password has been changed successfully"
                    showAlert = true
                case .failure(let error):
                    alertTitle = "Error"
                    alertMessage = error.localizedDescription
                    showAlert = true
                }
            }
        }
    }
}

