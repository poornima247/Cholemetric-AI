//
//  GBStoneApp.swift
//  GBStone
//
//  Created by SR Taheer on 20/11/25.
//

import SwiftUI

@main
struct GBStoneApp: App {
    @StateObject private var appState = AppState()
    
    
    @AppStorage("isLoggedIn") var isLoggedInYes: Bool = false

    
    var body: some Scene {
        WindowGroup {
            Group {
                if isLoggedInYes {
                    DashboardView()
                } else {
                    WelcomeView()
                }
            }
            .environmentObject(appState)
            .preferredColorScheme(appState.isDarkMode ? .dark : .light)
            .onAppear {
                // Restore user data from UserDefaults if logged in
                if isLoggedInYes {
                    UserManager.shared.loadFromDefaults()
                    
                    // Restore user state in AppState
                    if !UserManager.shared.userEmail.isEmpty {
                        appState.currentUser = User(
                            id: UserManager.shared.userId,
                            username: UserManager.shared.userName,
                            email: UserManager.shared.userEmail,
                            fullName: UserManager.shared.userName,
                            role: "Radiologist",
                            hospital: UserManager.shared.userHospital,
                            specialization: "Radiologist"
                        )
                        appState.isLoggedIn = true
                        print("✅ User session restored: \(UserManager.shared.userName)")
                    }
                }
            }
        }
    }
}
