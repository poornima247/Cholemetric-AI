import Foundation
import CoreData

// Lightweight placeholder CoreData-style service so existing views compile
// This does NOT persist to a real database yet; it keeps everything in memory.

final class CoreDataService {
    static let shared = CoreDataService()

    // Dummy context that satisfies existing calls to `context.fetch`.
    let context = DummyContext()

    // In‑memory storage
    private var scans: [Scan] = []
    
    // Cache key for UserDefaults
    private let cacheKey = "cached_scans"

    private init() {
        // Load from cache on init
        loadScansFromCache()
    }

    // MARK: - Scans
    func fetchScans(for email: String) -> [Scan] {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        return scans.filter { $0.doctorEmail == trimmed }
    }

    @discardableResult
    func insertScan(
        patientId: String,
        patientName: String,
        scanDate: Date,
        isPositive: Bool,
        numberOfStones: Int,
        maxMeasurement: Double,
        aiConfidence: Double,
        radiologistText: String?,
        annotatedImagePath: String?,
        originalImagePath: String?,
        patientAge: Int16 = 0,
        patientGender: String = ""
    ) -> Scan {
        let scan = Scan()
        scan.id = UUID().uuidString
        // Associate scan with the currently logged-in doctor so each doctor only sees their own patients
        scan.doctorEmail = UserManager.shared.userEmail
        scan.patientId = patientId
        scan.patientName = patientName
        scan.scanDate = scanDate
        scan.isPositive = isPositive
        scan.numberOfStones = Int16(numberOfStones)
        scan.maxMeasurement = maxMeasurement
        scan.aiConfidence = aiConfidence
        scan.radiologistText = radiologistText
        scan.annotatedImagePath = annotatedImagePath
        scan.originalImagePath = originalImagePath
        scan.isSyncedToServer = false
        scan.patientAge = patientAge
        scan.patientGender = patientGender
        scans.append(scan)
        saveScansToCache() // Save to cache whenever new scan is added
        return scan
    }

    func deleteScan(_ scan: Scan) {
        scans.removeAll { $0.id == scan.id }
    }

    func deleteScan(withId id: String) {
        scans.removeAll { $0.id == id }
    }

    // MARK: - Sync with PHP backend
    func syncUnsyncedScansIfPossible() {
        let doctorId = UserManager.shared.remoteDoctorId
        let doctorEmail = UserManager.shared.userEmail.trimmingCharacters(in: .whitespacesAndNewlines)
        guard doctorId > 0, !doctorEmail.isEmpty else { return }

        let pending = scans.filter { !$0.isSyncedToServer && $0.doctorEmail == doctorEmail }
        for scan in pending {
            guard let patientId = scan.patientId,
                  let patientName = scan.patientName,
                  let scanDate = scan.scanDate else { continue }

            PHPBackend.saveScan(
                doctorId: doctorId,
                patientId: patientId,
                patientName: patientName,
                scanDate: scanDate,
                isPositive: scan.isPositive,
                stoneCount: Int(scan.numberOfStones),
                largestStoneMm: scan.maxMeasurement,
                aiConfidence: scan.aiConfidence,
                radiologistText: scan.radiologistText,
                annotatedImageURL: scan.annotatedImagePath,
                originalImageURL: scan.originalImagePath,
                patientAge: scan.patientAge,
                patientGender: scan.patientGender
            ) { success in
                if success {
                    scan.isSyncedToServer = true
                }
            }
        }
    }
    
    // MARK: - Load scans from database
    func loadScansFromDatabase(completion: @escaping () -> Void = {}) {
        let doctorId = UserManager.shared.remoteDoctorId
        let doctorEmail = UserManager.shared.userEmail.trimmingCharacters(in: .whitespacesAndNewlines)
        guard doctorId > 0, !doctorEmail.isEmpty else {
            print("⚠️ Cannot load scans: doctor not logged in")
            DispatchQueue.main.async { completion() }
            return
        }
        
        PHPBackend.fetchScans(doctorId: doctorId) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let scanData):
                    print("📥 Loading \(scanData.count) scans from database")
                    // Clear existing scans and reload from database
                    self.scans.removeAll()
                    
                    for data in scanData {
                        let scan = Scan()
                        scan.id = String(data.id)
                        scan.doctorEmail = doctorEmail
                        scan.patientId = data.patient_id
                        scan.patientName = data.patient_name
                        
                        // Parse scan_date string to Date
                        let dateFormatter = ISO8601DateFormatter()
                        scan.scanDate = dateFormatter.date(from: data.scan_date) ?? Date()
                        
                        scan.isPositive = data.is_positive == 1
                        scan.numberOfStones = Int16(data.stone_count)
                        scan.maxMeasurement = data.largest_stone_mm
                        scan.aiConfidence = data.ai_confidence
                        scan.radiologistText = data.radiologist_text
                        scan.annotatedImagePath = data.annotated_image_url
                        scan.originalImagePath = data.original_image_url
                        scan.isSyncedToServer = true // Already in database
                        
                        // Patient demographics from database
                        scan.patientAge = Int16(data.patient_age ?? 0)
                        scan.patientGender = data.patient_gender ?? ""
                        
                        self.scans.append(scan)
                    }
                    print("✅ Loaded \(self.scans.count) scans successfully")
                    // Save to cache for offline access
                    self.saveScansToCache()
                    
                case .failure(let error):
                    print("⚠️ Failed to load scans from server: \(error.localizedDescription)")
                    print("📂 Loading from cache instead...")
                    self.loadScansFromCache()
                }
                
                // Notify completion
                completion()
            }
        }
    }

    // MARK: - Caching
    private func saveScansToCache() {
        do {
            let data = try JSONEncoder().encode(scans)
            UserDefaults.standard.set(data, forKey: cacheKey)
            print("💾 Scans saved to cache. Count: \(scans.count)")
        } catch {
            print("❌ Failed to save scans to cache: \(error.localizedDescription)")
        }
    }

    private func loadScansFromCache() {
        guard let data = UserDefaults.standard.data(forKey: cacheKey) else {
            print("🗄️ No cached scans found.")
            return
        }
        do {
            let cachedScans = try JSONDecoder().decode([Scan].self, from: data)
            self.scans = cachedScans
            print("✅ Loaded \(scans.count) scans from cache.")
        } catch {
            print("❌ Failed to load scans from cache: \(error.localizedDescription)")
        }
    }
    
    func clearCache() {
        UserDefaults.standard.removeObject(forKey: cacheKey)
        scans.removeAll()
        print("🗑️ Cache cleared")
    }

    // MARK: - Patients / Doctors (stubs)
    func savePatient(
        patientId: String,
        fullName: String,
        age: Int16,
        gender: String,
        scanDate: Date
    ) {
        // No‑op for now; can be implemented later if needed
    }

    func fetchDoctor(by id: String) -> Doctor? {
        return nil
    }

    func saveDoctor(id: String, fullName: String, email: String) {
        // No‑op stub
    }
}

// Dummy CoreData-like types used only so existing code compiles.

final class Scan: Codable {
    var id: String?
    var doctorEmail: String = ""
    var patientId: String?
    var patientName: String?
    var scanDate: Date?
    var isPositive: Bool = false
    var numberOfStones: Int16 = 0
    var maxMeasurement: Double = 0.0
    var aiConfidence: Double = 0.0
    var radiologistText: String?
    var annotatedImagePath: String?
    var originalImagePath: String?
    var isSyncedToServer: Bool = false
    // Patient demographics
    var patientAge: Int16 = 0
    var patientGender: String = ""
}

final class Patient: NSObject {
    var age: Int16 = 0
    var gender: String?
    var scanDate: Date = Date()
}

final class Doctor: NSObject {
}

final class DummyContext {
    func fetch<T>(_ request: NSFetchRequest<T>) throws -> [T] where T: NSFetchRequestResult {
        // Always return empty; DetailedReportView falls back gracefully
        return []
    }
}
