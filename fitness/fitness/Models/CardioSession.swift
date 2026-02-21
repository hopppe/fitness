import Foundation
import SwiftData

@Model
final class CardioSession {
    var id: UUID
    var date: Date
    var activityTypeRaw: String // "run", "walk", "cooper_test"
    var distanceMeters: Double
    var durationSeconds: Int
    var averageHeartRate: Int?
    var maxHeartRate: Int?
    var estimatedVO2Max: Double?
    var notes: String

    // Relationships
    var user: UserProfile?

    init(
        activityType: ActivityType = .run,
        distanceMeters: Double = 0,
        durationSeconds: Int = 0,
        averageHeartRate: Int? = nil,
        maxHeartRate: Int? = nil,
        notes: String = ""
    ) {
        self.id = UUID()
        self.date = Date()
        self.activityTypeRaw = activityType.rawValue
        self.distanceMeters = distanceMeters
        self.durationSeconds = durationSeconds
        self.averageHeartRate = averageHeartRate
        self.maxHeartRate = maxHeartRate
        self.estimatedVO2Max = nil
        self.notes = notes
    }

    enum ActivityType: String, CaseIterable, Identifiable {
        case run
        case walk
        case cooperTest = "cooper_test"

        var id: String { rawValue }
        var displayName: String {
            switch self {
            case .run: return "Run"
            case .walk: return "Walk"
            case .cooperTest: return "Cooper Test (12 min)"
            }
        }
    }

    var activityType: ActivityType {
        get { ActivityType(rawValue: activityTypeRaw) ?? .run }
        set { activityTypeRaw = newValue.rawValue }
    }

    var distanceKm: Double { distanceMeters / 1000.0 }
    var distanceMiles: Double { distanceMeters / 1609.34 }

    var paceMinPerKm: Double? {
        guard distanceMeters > 0, durationSeconds > 0 else { return nil }
        let minutes = Double(durationSeconds) / 60.0
        let km = distanceMeters / 1000.0
        return minutes / km
    }

    var paceFormatted: String? {
        guard let pace = paceMinPerKm else { return nil }
        let mins = Int(pace)
        let secs = Int((pace - Double(mins)) * 60)
        return "\(mins):\(String(format: "%02d", secs)) /km"
    }

    var durationFormatted: String {
        let mins = durationSeconds / 60
        let secs = durationSeconds % 60
        return "\(mins):\(String(format: "%02d", secs))"
    }

    // MARK: - VO2max Estimation

    /// Cooper Test formula: VO2max = (distance_meters - 504.9) / 44.73
    /// Cooper K. A means of assessing maximal oxygen intake. JAMA. 1968.
    static func cooperTestVO2Max(distanceMeters: Double) -> Double {
        (distanceMeters - 504.9) / 44.73
    }

    /// 1.5 mile run: VO2max = 483 / time_minutes + 3.5
    static func mileRunVO2Max(distanceMeters: Double, durationSeconds: Int) -> Double {
        let miles = distanceMeters / 1609.34
        guard miles > 0 else { return 0 }
        let timeMinutes = Double(durationSeconds) / 60.0
        let timePerMile = timeMinutes / miles
        let timeFor1_5Miles = timePerMile * 1.5
        return (483.0 / timeFor1_5Miles) + 3.5
    }

    func calculateVO2Max() -> Double? {
        guard distanceMeters > 0 else { return nil }
        if activityType == .cooperTest {
            return CardioSession.cooperTestVO2Max(distanceMeters: distanceMeters)
        }
        if distanceMeters >= 2000, durationSeconds >= 600 {
            return CardioSession.mileRunVO2Max(distanceMeters: distanceMeters, durationSeconds: durationSeconds)
        }
        return nil
    }

    // MARK: - VO2max Classification

    static func vo2MaxRating(vo2Max: Double, age: Int = 25) -> String {
        // Male classifications (ACSM)
        switch vo2Max {
        case 55...: return "Superior"
        case 49..<55: return "Excellent"
        case 43..<49: return "Good"
        case 37..<43: return "Average"
        case 30..<37: return "Below Average"
        default: return "Poor"
        }
    }
}
