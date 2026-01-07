//
//  TermsOfServiceView.swift
//  GallbladderApp
//

import SwiftUI

struct TermsOfServiceView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                
                Text("Last Updated: November 2025")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                
                Group {
                    Section {
                        Text("1. Acceptance of Terms")
                            .font(.system(size: 18, weight: .bold))
                        
                        Text("""
                        By accessing and using this application, you accept and agree to be bound by these Terms of Service.
                        """)
                        .font(.system(size: 15))
                        .foregroundColor(.secondary)
                    }
                    
                    Section {
                        Text("2. Medical Disclaimer")
                            .font(.system(size: 18, weight: .bold))
                        
                        Text("""
                        IMPORTANT: This AI tool is designed to assist healthcare professionals and should not replace clinical judgment. All diagnoses must be confirmed by qualified medical professionals.
                        """)
                        .font(.system(size: 15))
                        .foregroundColor(.secondary)
                    }
                    
                    Section {
                        Text("3. User Responsibilities")
                            .font(.system(size: 18, weight: .bold))
                        
                        Text("""
                        You agree to:
                        • Provide accurate information
                        • Maintain confidentiality of login credentials
                        • Use the app only for legitimate medical purposes
                        • Comply with HIPAA and relevant regulations
                        """)
                        .font(.system(size: 15))
                        .foregroundColor(.secondary)
                    }
                    
                    Section {
                        Text("4. Limitations of Liability")
                            .font(.system(size: 18, weight: .bold))
                        
                        Text("""
                        The service is provided 'as is' without warranties. We are not liable for:
                        • Medical decisions based on AI results
                        • Data loss or system failures
                        • Indirect or consequential damages
                        """)
                        .font(.system(size: 15))
                        .foregroundColor(.secondary)
                    }
                }
                
                Group {
                    Section {
                        Text("5. Intellectual Property")
                            .font(.system(size: 18, weight: .bold))
                        
                        Text("""
                        All AI models, algorithms, and content are proprietary. You may not:
                        • Reverse engineer the software
                        • Copy or distribute the application
                        • Use our technology for competing services
                        """)
                        .font(.system(size: 15))
                        .foregroundColor(.secondary)
                    }
                    
                    Section {
                        Text("6. Termination")
                            .font(.system(size: 18, weight: .bold))
                        
                        Text("""
                        We reserve the right to terminate access for:
                        • Violation of terms
                        • Misuse of the service
                        • Security concerns
                        """)
                        .font(.system(size: 15))
                        .foregroundColor(.secondary)
                    }
                    
                    Section {
                        Text("7. Changes to Terms")
                            .font(.system(size: 18, weight: .bold))
                        
                        Text("""
                        We may update these terms at any time. Continued use constitutes acceptance of new terms.
                        """)
                        .font(.system(size: 15))
                        .foregroundColor(.secondary)
                    }
                    
                    Section {
                        Text("8. Contact")
                            .font(.system(size: 18, weight: .bold))
                        
                        Text("""
                        For questions about these terms:
                        Email: support@choliscan.com
                        """)
                        .font(.system(size: 15))
                        .foregroundColor(.secondary)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Terms of Service")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done") {
                    dismiss()
                }
                .foregroundColor(Color(red: 0.4, green: 0.5, blue: 0.9))
            }
        }
    }
}

#Preview {
    TermsOfServiceView()
}

