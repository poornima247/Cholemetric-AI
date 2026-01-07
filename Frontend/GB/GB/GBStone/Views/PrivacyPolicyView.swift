//
//  PrivacyPolicyView.swift
//  GallbladderApp
//

import SwiftUI

struct PrivacyPolicyView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Last Updated: October 2025")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)

                Group {
                    Text("Data Collection & Usage").font(.headline)
                    Text("We store only the minimum necessary data on your device using local encrypted storage. Patient data is tied to the logged-in doctor and is not shared with other users on this device or with third parties.")
                        .foregroundColor(.secondary)
                }

                Group {
                    Text("On-Device Processing").font(.headline)
                    Text("All AI analysis runs on-device using a TensorFlow Lite model bundled with the app. Images and reports are saved locally unless you explicitly export or share them.")
                        .foregroundColor(.secondary)
                }

                Group {
                    Text("Federated Learning (Optional)").font(.headline)
                    Text("If you opt in, anonymized model updates (not raw images) may be computed on-device for aggregation. No personal identifiers or images leave the device.")
                        .foregroundColor(.secondary)
                }

                Group {
                    Text("Your Rights").font(.headline)
                    Text("You may delete data by uninstalling the app, or by contacting support if a cloud account is introduced in the future.")
                        .foregroundColor(.secondary)
                }

                Group {
                    Text("Contact").font(.headline)
                    Text("support@choliscan.com")
                        .foregroundColor(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle("Privacy Policy")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done") { dismiss() }
                    .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.9))
            }
        }
    }
}
