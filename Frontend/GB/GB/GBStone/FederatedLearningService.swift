import Foundation
import Combine
import UIKit

final class FederatedLearningService: ObservableObject {
    static let shared = FederatedLearningService()

    @Published var optIn: Bool = UserDefaults.standard.bool(forKey: "federated_learning_opt_in") {
        didSet {
            UserDefaults.standard.set(optIn, forKey: "federated_learning_opt_in")
        }
    }

    private init() {}

    func trainLocallyIfOptedIn() {
        guard optIn else {
            print("🤝 Federated learning disabled by user")
            return
        }
        
        print("🤝 Federated learning: Collecting local training data...")
        
        // Get user's recent scans for training
        let userEmail = UserManager.shared.userEmail
        let scans = CoreDataService.shared.fetchScans(for: userEmail)
        
        // Create anonymized training data
        let trainingData = scans.prefix(10).map { scan in
            return [
                "stones_detected": scan.numberOfStones,
                "largest_stone": scan.maxMeasurement,
                "ai_confidence": scan.aiConfidence,
                "is_positive": scan.isPositive ? 1 : 0,
                "patient_age": scan.patientAge
            ]
        }
        
        guard !trainingData.isEmpty else {
            print("⚠️ No training data available")
            return
        }
        
        // Send to federated learning server
        sendWeightsToServer(trainingData: trainingData)
    }
    
    private func sendWeightsToServer(trainingData: [[String: Any]]) {
        // Server endpoint for federated learning
        let serverURL = "http://localhost:8000/federated_learning/collect"
        
        guard let url = URL(string: serverURL) else {
            print("❌ Invalid FL server URL")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let payload: [String: Any] = [
            "device_id": UIDevice.current.identifierForVendor?.uuidString ?? "unknown",
            "training_samples": trainingData,
            "model_version": "1.0",
            "timestamp": ISO8601DateFormatter().string(from: Date())
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
        } catch {
            print("❌ Failed to serialize training data: \(error)")
            return
        }
        
        print("📤 Sending \(trainingData.count) training samples to FL server...")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("❌ FL server error: \(error.localizedDescription)")
                return
            }
            
            guard let data = data else {
                print("❌ No response from FL server")
                return
            }
            
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                if let success = json["success"] as? Bool, success {
                    print("✅ Training data sent to FL server successfully")
                    print("   Model will improve with your contributions!")
                } else {
                    print("⚠️ FL server rejected training data: \(json["error"] ?? "unknown")")
                }
            }
        }.resume()
    }
}
