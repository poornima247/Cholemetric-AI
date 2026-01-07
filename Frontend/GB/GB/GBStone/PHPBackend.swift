import Foundation

struct PHPBackend {
    // Base URL for deployed PHP Backend
    // Tested and confirmed working: December 1, 2025
    // All 7 endpoints verified in Postman
    static let baseURL = "http://14.139.187.229:8081/sept_batch2025/cholemetric"


    // MARK: - Models
    struct LoginDoctor: Decodable {
        let id: Int
        let email: String
        let full_name: String
        let hospital: String?
        let specialization: String?
    }

    struct LoginResponse: Decodable {
        let success: Bool
        let doctor: LoginDoctor?
        let error: String?
    }

    struct SimpleResponse: Decodable {
        let success: Bool
        let error: String?
    }

    enum PHPBackendError: Error {
        case message(String)

        var localizedDescription: String {
            switch self {
            case .message(let text): return text
            }
        }
    }

    // MARK: - Endpoints
    static func validateEmail(email: String,
                              completion: @escaping (Result<Void, PHPBackendError>) -> Void) {
        guard let url = URL(string: "\(baseURL)/check_email.php") else {
            completion(.failure(.message("Invalid validate email URL")))
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 15
        let body: [String: Any] = ["email": email]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(.message(error.localizedDescription)))
                return
            }
            guard let data = data else {
                completion(.failure(.message("No response from server")))
                return
            }
            do {
                let decoded = try JSONDecoder().decode(SimpleResponse.self, from: data)
                if decoded.success {
                    completion(.success(()))
                } else {
                    completion(.failure(.message(decoded.error ?? "Email not found")))
                }
            } catch {
                completion(.failure(.message("Validate email parse error: \(error.localizedDescription)")))
            }
        }.resume()
    }

    static func resetPassword(email: String,
                              newPassword: String,
                              completion: @escaping (Result<Void, PHPBackendError>) -> Void) {
        guard let url = URL(string: "\(baseURL)/reset_password.php") else {
            completion(.failure(.message("Invalid reset password URL")))
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 15
        let body: [String: Any] = [
            "email": email,
            "new_password": newPassword
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(.message(error.localizedDescription)))
                return
            }
            guard let data = data else {
                completion(.failure(.message("No response from server")))
                return
            }
            do {
                let decoded = try JSONDecoder().decode(SimpleResponse.self, from: data)
                if decoded.success {
                    completion(.success(()))
                } else {
                    completion(.failure(.message(decoded.error ?? "Reset password failed")))
                }
            } catch {
                completion(.failure(.message("Reset password parse error: \(error.localizedDescription)")))
            }
        }.resume()
    }
    static func login(email: String, password: String, completion: @escaping (Result<LoginDoctor, PHPBackendError>) -> Void) {
        guard let url = URL(string: "\(baseURL)/login.php") else {
            completion(.failure(.message("Invalid login URL")))
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 15
        let body: [String: Any] = ["email": email, "password": password]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(.message(error.localizedDescription)))
                return
            }
            guard let data = data else {
                completion(.failure(.message("No response from server")))
                return
            }
            do {
                if let raw = String(data: data, encoding: .utf8) {
                    print("🔍 login.php raw response:", raw)
                }
                let decoded = try JSONDecoder().decode(LoginResponse.self, from: data)
                if decoded.success, let doctor = decoded.doctor {
                    completion(.success(doctor))
                } else {
                    completion(.failure(.message(decoded.error ?? "Invalid credentials")))
                }
            } catch {
                completion(.failure(.message("Login parse error: \(error.localizedDescription)")))
            }
        }.resume()
    }

    static func register(email: String,
                         password: String,
                         fullName: String,
                         hospital: String,
                         completion: @escaping (Result<Void, PHPBackendError>) -> Void) {
        guard let url = URL(string: "\(baseURL)/register.php") else {
            completion(.failure(.message("Invalid register URL")))
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 15
        let body: [String: Any] = [
            "email": email,
            "password": password,
            "full_name": fullName,
            "hospital": hospital,
            "specialization": "Radiologist"
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(.message(error.localizedDescription)))
                return
            }
            guard let data = data else {
                completion(.failure(.message("No response from server")))
                return
            }
            do {
                if let raw = String(data: data, encoding: .utf8) {
                    print("🔍 register.php raw response:", raw)
                }
                let decoded = try JSONDecoder().decode(SimpleResponse.self, from: data)
                if decoded.success {
                    completion(.success(()))
                } else {
                    completion(.failure(.message(decoded.error ?? "Registration failed")))
                }
            } catch {
                completion(.failure(.message("Register parse error: \(error.localizedDescription)")))
            }
        }.resume()
    }

    static func saveScan(
        doctorId: Int,
        patientId: String,
        patientName: String,
        scanDate: Date,
        isPositive: Bool,
        stoneCount: Int,
        largestStoneMm: Double,
        aiConfidence: Double,
        radiologistText: String?,
        annotatedImageURL: String?,
        originalImageURL: String?,
        patientAge: Int16 = 0,
        patientGender: String = "",
        completion: ((Bool) -> Void)? = nil
    ) {
        guard let url = URL(string: "\(baseURL)/save_scan.php") else {
            print("❌ saveScan: Invalid URL")
            completion?(false)
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 20

        let df = ISO8601DateFormatter()
        let scanDateISO = df.string(from: scanDate)

        let body: [String: Any] = [
            "doctor_id": doctorId,
            "patient_id": patientId,
            "patient_name": patientName,
            "scan_date": scanDateISO,
            "is_positive": isPositive,
            "stone_count": stoneCount,
            "largest_stone_mm": largestStoneMm,
            "ai_confidence": aiConfidence,
            "radiologist_text": radiologistText ?? NSNull(),
            "annotated_image_url": annotatedImageURL ?? NSNull(),
            "original_image_url": originalImageURL ?? NSNull(),
            "patient_age": patientAge,
            "patient_gender": patientGender
        ]

        guard let jsonData = try? JSONSerialization.data(withJSONObject: body) else {
            print("❌ Failed to encode save_scan body")
            completion?(false)
            return
        }
        request.httpBody = jsonData
        if let jsonString = String(data: jsonData, encoding: .utf8) {
            print("📤 save_scan body:", jsonString)
        }

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("❌ save_scan network error: \(error.localizedDescription)")
                completion?(false)
                return
            }
            guard let data = data else {
                print("❌ save_scan: empty response")
                completion?(false)
                return
            }
            if let raw = String(data: data, encoding: .utf8) {
                print("🔍 save_scan.php raw response:", raw)
            }
            if let decoded = try? JSONDecoder().decode(SimpleResponse.self, from: data) {
                if decoded.success {
                    print("✅ Scan saved to PHP backend")
                    completion?(true)
                } else {
                    print("❌ save_scan backend error: \(decoded.error ?? "unknown")")
                    completion?(false)
                }
            } else {
                print("❌ save_scan parse error")
                completion?(false)
            }
        }.resume()
    }
    
    // MARK: - Change Password
    static func changePassword(
        email: String,
        oldPassword: String,
        newPassword: String,
        completion: @escaping (Result<Void, PHPBackendError>) -> Void
    ) {
        guard let url = URL(string: "\(baseURL)/change_password.php") else {
            completion(.failure(.message("Invalid change password URL")))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 15
        
        let body: [String: Any] = [
            "email": email,
            "old_password": oldPassword,
            "new_password": newPassword
        ]
        
        guard let jsonData = try? JSONSerialization.data(withJSONObject: body) else {
            completion(.failure(.message("Failed to encode request")))
            return
        }
        request.httpBody = jsonData
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(.message("Network error: \(error.localizedDescription)")))
                return
            }
            
            guard let data = data else {
                completion(.failure(.message("No response from server")))
                return
            }
            
            if let decoded = try? JSONDecoder().decode(SimpleResponse.self, from: data) {
                if decoded.success {
                    print("✅ Password changed successfully")
                    completion(.success(()))
                } else {
                    completion(.failure(.message(decoded.error ?? "Password change failed")))
                }
            } else {
                completion(.failure(.message("Invalid server response")))
            }
        }.resume()
    }
    
    // MARK: - Fetch Scans
    struct ScanData: Decodable {
        let id: Int
        let patient_id: String
        let patient_name: String
        let scan_date: String
        let is_positive: Int
        let stone_count: Int
        let largest_stone_mm: Double
        let ai_confidence: Double
        let radiologist_text: String?
        let annotated_image_url: String?
        let original_image_url: String?
        let patient_age: Int?
        let patient_gender: String?
        let created_at: String
    }
    
    struct FetchScansResponse: Decodable {
        let success: Bool
        let error: String?
        let scans: [ScanData]?
    }
    
    static func fetchScans(
        doctorId: Int,
        completion: @escaping (Result<[ScanData], PHPBackendError>) -> Void
    ) {
        guard let url = URL(string: "\(baseURL)/get_scans.php?doctor_id=\(doctorId)") else {
            completion(.failure(.message("Invalid fetch scans URL")))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 15
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(.message("Network error: \(error.localizedDescription)")))
                return
            }
            
            guard let data = data else {
                completion(.failure(.message("No response from server")))
                return
            }
            
            if let decoded = try? JSONDecoder().decode(FetchScansResponse.self, from: data) {
                if decoded.success, let scans = decoded.scans {
                    print("✅ Fetched \(scans.count) scans from database")
                    completion(.success(scans))
                } else {
                    completion(.failure(.message(decoded.error ?? "Failed to fetch scans")))
                }
            } else {
                completion(.failure(.message("Invalid server response")))
            }
        }.resume()
    }
}
