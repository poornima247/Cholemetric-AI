//
//  SignupView.swift
//  GallbladderApp
//

import SwiftUI

struct SignupView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var userManager = UserManager.shared
    @Environment(\.dismiss) var dismiss
    
    @AppStorage("isLoggedIn") var isLoggedInYes: Bool = false

    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var fullName = ""
    @State private var hospital = ""
    @State private var showPassword = false
    @State private var showConfirmPassword = false
    @State private var isLoading = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var passwordStrength: PasswordStrength = .weak
    @State private var emailError: String = ""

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
                                .shadow(color: Color(red: 0.0, green: 0.78, blue: 0.65).opacity(0.3),
                                        radius: 10, x: 0, y: 5)

                            Image(systemName: "person.badge.plus")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 50, height: 50)
                                .foregroundColor(.white)
                        }

                        VStack(spacing: 8) {
                            Text("Create Account")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.primary)
                            Text("Join Cholemetric Platform")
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
                            // Full Name
                            LabeledField(label: "Full Name", icon: "person.fill", placeholder: "Dr. John Smith", text: $fullName, isFirstField: true)

                            // Hospital (optional)
                            LabeledField(label: "Hospital/Clinic (Optional)", icon: "cross.case.fill", placeholder: "Enter hospital name", text: $hospital)

                            // Email
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Email Address")
                                    .font(.system(size: 15, weight: .semibold))
                                HStack(spacing: 12) {
                                    Image(systemName: "envelope.fill")
                                        .foregroundColor(Color(red: 0.0, green: 0.78, blue: 0.65))
                                    TextField("Enter your email", text: $email)
                                        .keyboardType(.emailAddress)
                                        .autocapitalization(.none)
                                        .disableAutocorrection(true)
                                        .font(.system(size: 16))
                                        .onChange(of: email) { _, newValue in
                                            validateEmail(newValue)
                                        }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .background(Color(.systemBackground))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(emailError.isEmpty ? Color.gray.opacity(0.2) : Color.red, lineWidth: 1)
                                )

                                if !emailError.isEmpty {
                                    HStack {
                                        Image(systemName: "exclamationmark.circle.fill")
                                            .foregroundColor(.red)
                                        Text(emailError)
                                            .font(.system(size: 12))
                                            .foregroundColor(.red)
                                    }
                                }
                            }

                            // Password field
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Password")
                                    .font(.system(size: 15, weight: .semibold))
                                HStack(spacing: 12) {
                                    Image(systemName: "lock.fill")
                                        .foregroundColor(Color(red: 0.0, green: 0.78, blue: 0.65))

                                    if showPassword {
                                        TextField("Create a password", text: $password)
                                            .autocapitalization(.none)
                                            .disableAutocorrection(true)
                                            .font(.system(size: 16))
                                            .onChange(of: password) { _, newValue in
                                                calculatePasswordStrength(newValue)
                                            }
                                    } else {
                                        SecureField("Create a password", text: $password)
                                            .font(.system(size: 16))
                                            .onChange(of: password) { _, newValue in
                                                calculatePasswordStrength(newValue)
                                            }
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
                                        .stroke(passwordStrengthColor.opacity(0.5), lineWidth: 1)
                                )

                                // Strength meter + rules
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack(spacing: 6) {
                                        ForEach(0..<4) { i in
                                            Rectangle()
                                                .fill(i < passwordStrength.rawValue ? passwordStrengthColor : Color.gray.opacity(0.3))
                                                .frame(height: 4)
                                                .cornerRadius(2)
                                        }
                                    }

                                    Text(passwordStrengthText)
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(passwordStrengthColor)

                                    VStack(alignment: .leading, spacing: 3) {
                                        PasswordRequirement(text: "At least 8 characters", met: password.count >= 8)
                                        PasswordRequirement(text: "One uppercase letter", met: password.contains(where: { $0.isUppercase }))
                                        PasswordRequirement(text: "One number", met: password.contains(where: { $0.isNumber }))
                                        PasswordRequirement(text: "One special character", met: password.containsSpecialCharacter())
                                    }
                                }
                            }

                            // Confirm Password
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Confirm Password")
                                    .font(.system(size: 15, weight: .semibold))
                                HStack(spacing: 12) {
                                    Image(systemName: "lock.fill")
                                        .foregroundColor(Color(red: 0.0, green: 0.78, blue: 0.65))

                                    if showConfirmPassword {
                                        TextField("Re-enter password", text: $confirmPassword)
                                            .autocapitalization(.none)
                                            .disableAutocorrection(true)
                                    } else {
                                        SecureField("Re-enter password", text: $confirmPassword)
                                    }

                                    Button(action: { showConfirmPassword.toggle() }) {
                                        Image(systemName: showConfirmPassword ? "eye.slash.fill" : "eye.fill")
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

                        // Signup Button
                        Button(action: signup) {
                            HStack(spacing: 10) {
                                if isLoading {
                                    ProgressView().tint(.white)
                                } else {
                                    Image(systemName: "person.badge.plus")
                                    Text("Create Account")
                                }
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 55)
                            .background(isFormValid ? Color.green : Color.gray)
                            .cornerRadius(15)
                        }
                        .disabled(!isFormValid || isLoading)
                        .opacity(isFormValid ? 1.0 : 0.6)
                        .padding(.horizontal, 20)

                        // Already have account
                        HStack(spacing: 5) {
                            Text("Already have an account?")
                                .foregroundColor(.secondary)
                            NavigationLink(destination: LoginView()) {
                                Text("Sign In")
                                    .foregroundColor(Color(red: 0.0, green: 0.78, blue: 0.65))
                            }
                        }
                        .padding(.top, 15)
                    }

                    // Footer
                    VStack(spacing: 8) {
                        Text("🔒 Secure Medical Platform")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.secondary)
                        Text("For Licensed Medical Professionals Only")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 30)
                    .padding(.bottom, 40)
                }
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
            }
        }
        .alert("Signup", isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        } message: { Text(alertMessage) }
    }

    // MARK: - Validation & Signup Logic
    private var isFormValid: Bool {
        !fullName.isEmpty && isValidEmail(email) && emailError.isEmpty &&
        isStrongPassword(password) && password == confirmPassword
    }

    private var passwordStrengthColor: Color {
        switch passwordStrength {
        case .weak: return .red
        case .medium: return .orange
        case .good: return .yellow
        case .strong: return .green
        }
    }

    private var passwordStrengthText: String {
        switch passwordStrength {
        case .weak: return "Weak Password"
        case .medium: return "Medium Password"
        case .good: return "Good Password"
        case .strong: return "Strong Password"
        }
    }

    private func isValidEmail(_ email: String) -> Bool {
        let regex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: email)
    }

    private func validateEmail(_ email: String) {
        if email.isEmpty { emailError = ""; return }
        if !isValidEmail(email) {
            emailError = "Invalid email format"
        } else {
            emailError = ""
        }
    }

    private func isStrongPassword(_ password: String) -> Bool {
        password.count >= 8 &&
        password.contains(where: { $0.isUppercase }) &&
        password.contains(where: { $0.isNumber }) &&
        password.containsSpecialCharacter()
    }

    private func calculatePasswordStrength(_ password: String) {
        var score = 0
        if password.count >= 8 { score += 1 }
        if password.contains(where: { $0.isUppercase }) { score += 1 }
        if password.contains(where: { $0.isNumber }) { score += 1 }
        if password.containsSpecialCharacter() { score += 1 }
        passwordStrength = PasswordStrength(rawValue: max(score, 1)) ?? .weak
    }

    private func signup() {
        validateEmail(email)
        if !emailError.isEmpty {
            alertMessage = emailError
            showAlert = true
            return
        }

        guard isStrongPassword(password) else {
            alertMessage = "Password must contain at least 8 characters, one uppercase, one number, and one special symbol (!@#$%^&*)."
            showAlert = true
            return
        }

        guard password == confirmPassword else {
            alertMessage = "Passwords do not match."
            showAlert = true
            return
        }

        isLoading = true
        let normalizedEmail = email.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)

        PHPBackend.register(email: normalizedEmail, password: password, fullName: fullName, hospital: hospital) { result in
            DispatchQueue.main.async {
                switch result {
                case .failure(let message):
                    self.isLoading = false
                    self.alertMessage = message.localizedDescription
                    self.showAlert = true

                case .success:
                    // After successful registration, immediately log in to fetch doctor id
                    PHPBackend.login(email: normalizedEmail, password: self.password) { loginResult in
                        DispatchQueue.main.async {
                            self.isLoading = false
                            switch loginResult {
                            case .failure(let msg):
                                self.alertMessage = msg.localizedDescription
                                self.showAlert = true
                            case .success(let doctor):
                                UserManager.shared.userId = String(doctor.id)
                                UserManager.shared.remoteDoctorId = doctor.id
                                UserManager.shared.userName = doctor.full_name
                                UserManager.shared.userEmail = normalizedEmail
                                UserManager.shared.userHospital = doctor.hospital ?? ""
                                UserManager.shared.saveToDefaults()

                                self.appState.currentUser = User(
                                    id: String(doctor.id),
                                    username: doctor.full_name,
                                    email: normalizedEmail,
                                    fullName: doctor.full_name,
                                    role: "Radiologist",
                                    hospital: doctor.hospital ?? "",
                                    specialization: doctor.specialization ?? "Radiologist"
                                )
                                self.appState.isLoggedIn = true
                                self.isLoggedInYes = true
                            }
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Helper Subviews
struct LabeledField: View {
    let label: String
    let icon: String
    let placeholder: String
    @Binding var text: String
    var isFirstField: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(label)
                .font(.system(size: 15, weight: .semibold))
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundColor(Color(red: 0.0, green: 0.78, blue: 0.65))
                TextField(placeholder, text: $text)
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
    }
}

enum PasswordStrength: Int {
    case weak = 1, medium = 2, good = 3, strong = 4
}

struct PasswordRequirement: View {
    let text: String
    let met: Bool
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: met ? "checkmark.circle.fill" : "circle")
                .foregroundColor(met ? .green : .gray)
                .font(.system(size: 12))
            Text(text)
                .font(.system(size: 12))
                .foregroundColor(met ? .green : .gray)
        }
    }
}

extension String {
    func containsSpecialCharacter() -> Bool {
        let specialCharacters = "!@#$%^&*()_+-=[]{}|;:',.<>?/"
        return self.contains(where: { specialCharacters.contains($0) })
    }
}

