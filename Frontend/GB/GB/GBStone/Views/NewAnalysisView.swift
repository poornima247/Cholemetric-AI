//
//  NewAnalysisView.swift
//  GallbladderApp
//
//  Professional radiologist-focused design for new scan analysis
//

import SwiftUI
import UIKit

struct NewAnalysisView: View {
    @StateObject private var userManager = UserManager.shared
    @EnvironmentObject var appState: AppState
    @State private var patientId = ""
    @State private var patientName = ""
    @State private var patientAge = ""
    @State private var patientGender = "Prefer not to say"
    @State private var selectedImage: UIImage?
    @State private var showImagePicker = false
    @State private var isAnalyzing = false
    @State private var showResult = false
    @State private var errorMessage: String?
    @State private var scanDate = Date()
    @State private var showAdvancedOptions = false
    
    let genders = ["Male", "Female", "Prefer not to say"]

    var body: some View {
        ZStack {
            // Professional gradient background
            LinearGradient(
                colors: [
                    Color(.systemGroupedBackground),
                    Color(red: 0.4, green: 0.5, blue: 0.9).opacity(0.05)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // MARK: - Header Card
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.4, green: 0.5, blue: 0.9),
                                            Color(red: 0.5, green: 0.6, blue: 0.95)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 80, height: 80)
                                .shadow(color: Color(red: 0.4, green: 0.5, blue: 0.9).opacity(0.3), radius: 12)
                            
                            Image(systemName: "stethoscope")
                                .font(.system(size: 36, weight: .medium))
                                .foregroundColor(.white)
                        }
                        
                        Text("New Scan Analysis")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(.primary)
                        
                        Text("AI-Powered Gallbladder Detection")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 10)
                    
                    // MARK: - Patient Information Card
                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            Image(systemName: "person.text.rectangle.fill")
                                .font(.system(size: 20))
                                .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.9))
                            Text("Patient Information")
                                .font(.system(size: 18, weight: .bold))
                            Spacer()
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(isPatientInfoComplete ? .green : .gray.opacity(0.3))
                        }
                        
                        VStack(spacing: 16) {
                            // Patient ID
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Patient ID *")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(.secondary)
                                HStack {
                                    Image(systemName: "number")
                                        .foregroundColor(.gray)
                                    TextField("Enter patient ID", text: $patientId)
                                        .textFieldStyle(PlainTextFieldStyle())
                                        .autocapitalization(.allCharacters)
                                }
                                .padding()
                                .background(Color(.systemBackground))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(patientId.isEmpty ? Color.gray.opacity(0.2) : Color(red: 0.4, green: 0.5, blue: 0.9), lineWidth: 1.5)
                                )
                            }
                            
                            // Patient Name
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Patient Name *")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(.secondary)
                                HStack {
                                    Image(systemName: "person.fill")
                                        .foregroundColor(.gray)
                                    TextField("Enter full name", text: $patientName)
                                        .textFieldStyle(PlainTextFieldStyle())
                                }
                                .padding()
                                .background(Color(.systemBackground))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(patientName.isEmpty ? Color.gray.opacity(0.2) : Color(red: 0.4, green: 0.5, blue: 0.9), lineWidth: 1.5)
                                )
                            }
                            
                            // Advanced Options Toggle
                            Button(action: { withAnimation { showAdvancedOptions.toggle() } }) {
                                HStack {
                                    Image(systemName: showAdvancedOptions ? "chevron.down.circle.fill" : "chevron.right.circle.fill")
                                    Text("Additional Details (Optional)")
                                        .font(.system(size: 14, weight: .medium))
                                    Spacer()
                                }
                                .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.9))
                            }
                            
                            if showAdvancedOptions {
                                VStack(spacing: 16) {
                                    HStack(spacing: 12) {
                                        // Age
                                        VStack(alignment: .leading, spacing: 8) {
                                            Text("Age")
                                                .font(.system(size: 13, weight: .semibold))
                                                .foregroundColor(.secondary)
                                            HStack {
                                                Image(systemName: "calendar")
                                                    .foregroundColor(.gray)
                                                    .font(.system(size: 14))
                                                TextField("Age", text: $patientAge)
                                                    .keyboardType(.numberPad)
                                                    .textFieldStyle(PlainTextFieldStyle())
                                            }
                                            .padding()
                                            .background(Color(.systemBackground))
                                            .cornerRadius(12)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                            )
                                        }
                                        
                                        // Gender
                                        VStack(alignment: .leading, spacing: 8) {
                                            Text("Gender")
                                                .font(.system(size: 13, weight: .semibold))
                                                .foregroundColor(.secondary)
                                            Picker("", selection: $patientGender) {
                                                ForEach(genders, id: \.self) { gender in
                                                    Text(gender).tag(gender)
                                                }
                                            }
                                            .pickerStyle(MenuPickerStyle())
                                            .padding()
                                            .background(Color(.systemBackground))
                                            .cornerRadius(12)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                            )
                                        }
                                    }
                                    
                                    // Scan Date
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("Scan Date")
                                            .font(.system(size: 13, weight: .semibold))
                                            .foregroundColor(.secondary)
                                        DatePicker("", selection: $scanDate, displayedComponents: [.date])
                                            .datePickerStyle(CompactDatePickerStyle())
                                            .padding()
                                            .background(Color(.systemBackground))
                                            .cornerRadius(12)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                            )
                                    }
                                }
                                .transition(.opacity.combined(with: .move(edge: .top)))
                            }
                        }
                    }
                    .padding(20)
                    .background(Color(.systemBackground))
                    .cornerRadius(20)
                    .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
                    .padding(.horizontal)
                    
                    // MARK: - CT Scan Image Upload Card
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "photo.on.rectangle.angled")
                                .font(.system(size: 20))
                                .foregroundColor(.orange)
                            Text("CT Scan Image")
                                .font(.system(size: 18, weight: .bold))
                            Spacer()
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(selectedImage != nil ? .green : .gray.opacity(0.3))
                        }
                        
                        if let image = selectedImage {
                            VStack(spacing: 12) {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(maxHeight: 280)
                                    .cornerRadius(16)
                                    .shadow(color: Color.black.opacity(0.15), radius: 8)
                                
                                HStack(spacing: 12) {
                                    Button(action: { showImagePicker = true }) {
                                        Label("Change Image", systemImage: "arrow.triangle.2.circlepath")
                                            .font(.system(size: 15, weight: .medium))
                                            .foregroundColor(.blue)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 12)
                                            .background(Color.blue.opacity(0.1))
                                            .cornerRadius(12)
                                    }
                                    
                                    Button(action: { selectedImage = nil }) {
                                        Label("Remove", systemImage: "trash")
                                            .font(.system(size: 15, weight: .medium))
                                            .foregroundColor(.red)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 12)
                                            .background(Color.red.opacity(0.1))
                                            .cornerRadius(12)
                                    }
                                }
                            }
                        } else {
                            Button(action: { showImagePicker = true }) {
                                VStack(spacing: 16) {
                                    ZStack {
                                        Circle()
                                            .fill(Color.orange.opacity(0.1))
                                            .frame(width: 80, height: 80)
                                        
                                        Image(systemName: "photo.badge.plus")
                                            .font(.system(size: 36))
                                            .foregroundColor(.orange)
                                    }
                                    
                                    VStack(spacing: 6) {
                                        Text("Upload CT Scan")
                                            .font(.system(size: 17, weight: .semibold))
                                            .foregroundColor(.primary)
                                        
                                        Text("Tap to select DICOM, PNG, or JPG")
                                            .font(.system(size: 13))
                                            .foregroundColor(.secondary)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 40)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .strokeBorder(
                                            style: StrokeStyle(lineWidth: 2, dash: [8])
                                        )
                                        .foregroundColor(.orange.opacity(0.5))
                                )
                            }
                        }
                    }
                    .padding(20)
                    .background(Color(.systemBackground))
                    .cornerRadius(20)
                    .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
                    .padding(.horizontal)
                    
                    // MARK: - Analysis Button
                    Button(action: analyzeImage) {
                        HStack(spacing: 12) {
                            if isAnalyzing {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(1.1)
                                Text("Analyzing Scan...")
                                    .font(.system(size: 18, weight: .bold))
                            } else {
                                Image(systemName: "brain.head.profile")
                                    .font(.system(size: 22))
                                Text("Start AI Analysis")
                                    .font(.system(size: 18, weight: .bold))
                                Image(systemName: "arrow.right")
                                    .font(.system(size: 16, weight: .bold))
                            }
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            LinearGradient(
                                colors: canAnalyze ? [
                                    Color(red: 0.0, green: 0.78, blue: 0.65),
                                    Color(red: 0.0, green: 0.68, blue: 0.55)
                                ] : [Color.gray, Color.gray.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: canAnalyze ? Color(red: 0.0, green: 0.78, blue: 0.65).opacity(0.4) : Color.clear, radius: 12, x: 0, y: 6)
                    }
                    .disabled(!canAnalyze || isAnalyzing)
                    .padding(.horizontal)
                    .padding(.bottom, 30)
                    
                    // Info Card
                    HStack(spacing: 12) {
                        Image(systemName: "info.circle.fill")
                            .foregroundColor(.blue)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("AI-Powered Detection")
                                .font(.system(size: 13, weight: .semibold))
                            Text("Using YOLOv8 with >92% accuracy")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    }
                    .padding()
                    .background(Color.blue.opacity(0.08))
                    .cornerRadius(12)
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
                .padding(.top, 10)
            }
        }
        .navigationTitle("New Analysis")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showResult) {
            AnalysisResultView(
                patientId: patientId,
                patientName: patientName,
                scanDate: scanDate,
                image: selectedImage,
                initialPatientAge: Int16(Int(patientAge) ?? 0),
                initialPatientGender: patientGender
            )
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(image: $selectedImage)
        }
        .alert(errorMessage ?? "", isPresented: Binding(get: { errorMessage != nil }, set: { _ in errorMessage = nil })) {
            Button("OK", role: .cancel) { errorMessage = nil }
        }
    }
    
    var isPatientInfoComplete: Bool {
        !patientId.isEmpty && !patientName.isEmpty
    }
    
    var canAnalyze: Bool {
        isPatientInfoComplete && selectedImage != nil
    }

    func analyzeImage() {
        guard let image = selectedImage else { return }
        isAnalyzing = true

        ImageValidator.validateForGallbladder(image: image) { validation in
            DispatchQueue.main.async {
                guard validation.isValid else {
                    isAnalyzing = false
                    errorMessage = validation.reason
                    return
                }
                isAnalyzing = false
                showResult = true
            }
        }
    }
}

