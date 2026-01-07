//
//  HelpView.swift
//  GallbladderApp
//

import SwiftUI

struct HelpView: View {
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""
    @State private var expandedItems: Set<String> = []

    let faqItems = [
        FAQItem(id: "1", question: "How do I upload a CT scan?", answer: "Tap 'New Analysis' from the dashboard, enter patient details, then tap the upload area to select an image from your device. Supported formats: DICOM, PNG, JPG.", category: "Upload"),
        FAQItem(id: "2", question: "What does the AI confidence score mean?", answer: "The AI confidence score indicates how certain the model is about its detection. Scores above 90% are considered highly reliable. However, all results should be verified by a qualified radiologist.", category: "Analysis"),
        FAQItem(id: "3", question: "How accurate is the AI detection?", answer: "Our AI model has been trained on a curated dataset of gallbladder CT scans and achieves high accuracy on internal validation. The app uses an EfficientNet-based TensorFlow Lite model with separate heads for stone count and largest stone size.", category: "AI Model"),
        FAQItem(id: "4", question: "Can I export reports as PDF?", answer: "Yes! After analysis is complete, tap the 'Share / Save PDF' button on the report page. You can then share or print the PDF report.", category: "Reports"),
        FAQItem(id: "5", question: "How do I interpret the results?", answer: "Positive results indicate gallbladder stones detected. The report shows the number of stones, the largest stone size in millimetres, and an AI confidence estimate (when available). Always consult with a radiologist for final diagnosis.", category: "Analysis"),
        FAQItem(id: "6", question: "Is my patient data secure?", answer: "Yes. Scans, reports, and identifiers are stored locally on the device in encrypted storage and are never uploaded unless you explicitly share a PDF or connect to an online API.", category: "Privacy"),
        FAQItem(id: "7", question: "What if the analysis fails?", answer: "Ensure the image is a valid CT scan with reasonable quality and size. If issues persist, contact support at support@choliscan.com", category: "Troubleshooting"),
        FAQItem(id: "8", question: "How do I change my password?", answer: "Go to Settings > Edit Profile > Change Password. Enter your current password and new password to update.", category: "Account"),
        FAQItem(id: "9", question: "Can I use the app offline?", answer: "Yes. The app can run analyses fully offline using the on-device TensorFlow Lite model. Network access is only required for optional online services or syncing.", category: "Features"),
        FAQItem(id: "10", question: "How is federated learning used?", answer: "If enabled in Settings, federated learning can use anonymized model updates computed on your device to help improve future models. Raw images and patient identifiers are not sent to the server.", category: "AI Model")
    ]

    var filteredFAQs: [FAQItem] {
        if searchText.isEmpty {
            return faqItems
        } else {
            return faqItems.filter { faq in
                faq.question.localizedCaseInsensitiveContains(searchText) ||
                faq.answer.localizedCaseInsensitiveContains(searchText) ||
                faq.category.localizedCaseInsensitiveContains(searchText)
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

                    TextField("Search help topics...", text: $searchText)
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
                .padding(.horizontal)

                // 📚 FAQ List
                ScrollView {
                    VStack(spacing: 15) {
                        ForEach(filteredFAQs) { faq in
                            FAQCard(
                                faq: faq,
                                isExpanded: expandedItems.contains(faq.id),
                                onTap: {
                                    withAnimation(.easeInOut(duration: 0.25)) {
                                        if expandedItems.contains(faq.id) {
                                            expandedItems.remove(faq.id)
                                        } else {
                                            expandedItems.insert(faq.id)
                                        }
                                    }
                                }
                            )
                        }

                        // No Results
                        if filteredFAQs.isEmpty {
                            VStack(spacing: 10) {
                                Image(systemName: "questionmark.circle")
                                    .font(.system(size: 50))
                                    .foregroundColor(.gray)
                                Text("No results found")
                                    .font(.system(size: 16))
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 60)
                        }

                        // 📧 Contact Support
                        VStack(spacing: 15) {
                            Text("Still need help?")
                                .font(.system(size: 16, weight: .semibold))

                            Button(action: {
                                if let url = URL(string: "mailto:support@choliscan.com") {
                                    UIApplication.shared.open(url)
                                }
                            }) {
                                HStack {
                                    Image(systemName: "envelope.fill")
                                    Text("Contact Support")
                                }
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Color(red: 0.4, green: 0.5, blue: 0.9))
                                .cornerRadius(12)
                            }

                            Text("support@choliscan.com")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(15)
                        .padding(.top, 20)
                    }
                    .padding()
                }
                .id(filteredFAQs.count) // ✅ Prevents layout freeze on animation updates
            }
        }
        .navigationTitle("Help & FAQ")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - FAQ Item Model
struct FAQItem: Identifiable {
    let id: String
    let question: String
    let answer: String
    let category: String
}

// MARK: - FAQ Card View
struct FAQCard: View {
    let faq: FAQItem
    let isExpanded: Bool
    let onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button(action: onTap) {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(faq.category)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.9))

                        Text(faq.question)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.leading)
                    }

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
            }

            if isExpanded {
                Text(faq.answer)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(.opacity.combined(with: .slide))
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 3)
    }
}

