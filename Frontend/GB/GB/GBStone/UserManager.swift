import Foundation
import Combine

final class UserManager: ObservableObject {
    static let shared = UserManager()

    @Published var userId: String = ""
    @Published var remoteDoctorId: Int = 0
    @Published var userName: String = ""
    @Published var userEmail: String = ""
    @Published var userHospital: String = ""

    private init() {
        loadFromDefaults()
    }

    func updateProfile(name: String, email: String, hospital: String) {
        userName = name
        userEmail = email
        userHospital = hospital
        saveToDefaults()
    }
    
    // MARK: - Persistence
    func saveToDefaults() {
        UserDefaults.standard.set(userId, forKey: "userId")
        UserDefaults.standard.set(remoteDoctorId, forKey: "remoteDoctorId")
        UserDefaults.standard.set(userName, forKey: "userName")
        UserDefaults.standard.set(userEmail, forKey: "userEmail")
        UserDefaults.standard.set(userHospital, forKey: "userHospital")
        print("✅ User data saved to UserDefaults")
    }
    
    func loadFromDefaults() {
        userId = UserDefaults.standard.string(forKey: "userId") ?? ""
        remoteDoctorId = UserDefaults.standard.integer(forKey: "remoteDoctorId")
        userName = UserDefaults.standard.string(forKey: "userName") ?? ""
        userEmail = UserDefaults.standard.string(forKey: "userEmail") ?? ""
        userHospital = UserDefaults.standard.string(forKey: "userHospital") ?? ""
        
        if !userEmail.isEmpty {
            print("✅ User data loaded from UserDefaults: \(userName) (\(userEmail))")
        }
    }
    
    func clearUserData() {
        userId = ""
        remoteDoctorId = 0
        userName = ""
        userEmail = ""
        userHospital = ""
        
        UserDefaults.standard.removeObject(forKey: "userId")
        UserDefaults.standard.removeObject(forKey: "remoteDoctorId")
        UserDefaults.standard.removeObject(forKey: "userName")
        UserDefaults.standard.removeObject(forKey: "userEmail")
        UserDefaults.standard.removeObject(forKey: "userHospital")
        print("✅ User data cleared from UserDefaults")
    }
}
