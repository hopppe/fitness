import Foundation
import SwiftData

@Model
final class WeighIn {
    var id: UUID
    var date: Date
    var weightKg: Double
    var notes: String

    // Relationships
    var user: UserProfile?

    init(weightKg: Double, date: Date = Date(), notes: String = "") {
        self.id = UUID()
        self.date = date
        self.weightKg = weightKg
        self.notes = notes
    }

    var weightLbs: Double {
        weightKg * 2.20462
    }

    var formattedDate: String {
        date.formatted(date: .abbreviated, time: .omitted)
    }
}
