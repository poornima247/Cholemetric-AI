import Foundation

struct ScanResult: Identifiable {
    let id: String
    let patientId: String
    let patientName: String
    let scanDate: String
    let isPositive: Bool
    let numberOfStones: Int
    let maxMeasurement: Double
    let aiConfidence: Double
    let radiologistText: String?
}
