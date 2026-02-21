import Foundation
import SwiftData

@Model
final class ScheduledWorkout {
    var id: UUID
    var date: Date
    var isCompleted: Bool

    // Relationships
    var trainingDay: TrainingDay?
    var session: WorkoutSession?
    var user: UserProfile?

    init(date: Date, trainingDay: TrainingDay? = nil) {
        self.id = UUID()
        self.date = Calendar.current.startOfDay(for: date)
        self.isCompleted = false
        self.trainingDay = trainingDay
    }

    var dayLabel: String {
        trainingDay?.label.displayName ?? "Rest Day"
    }
}
