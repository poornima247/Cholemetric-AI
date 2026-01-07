import Foundation
import SwiftUI
import UIKit
import Combine

/// Simple shared app state used across views
final class AppState: ObservableObject {
    @Published var isLoggedIn: Bool = false
    @Published var currentUser: User? = nil
    @Published var isDarkMode: Bool = false
    @Published var profileImage: UIImage? = nil
}

/// Lightweight user model used by authentication and profile screens
struct User {
    let id: String
    let username: String
    let email: String
    let fullName: String
    let role: String
    let hospital: String
    let specialization: String
}
