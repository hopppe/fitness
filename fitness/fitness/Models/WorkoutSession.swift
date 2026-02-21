import Foundation
import SwiftData

@Model
final class WorkoutSession {
    var id: UUID
    var startedAt: Date
    var completedAt: Date?
    var durationSeconds: Int
    var trainingDayLabel: String
    var planName: String
    var weekNumber: Int
    var isCompleted: Bool
    var notes: String

    // Relationships
    var user: UserProfile?

    @Relationship(deleteRule: .cascade, inverse: \ExerciseLog.session)
    var exerciseLogs: [ExerciseLog] = []

    init(trainingDayLabel: String, planName: String, weekNumber: Int) {
        self.id = UUID()
        self.startedAt = Date()
        self.completedAt = nil
        self.durationSeconds = 0
        self.trainingDayLabel = trainingDayLabel
        self.planName = planName
        self.weekNumber = weekNumber
        self.isCompleted = false
        self.notes = ""
    }

    var sortedExerciseLogs: [ExerciseLog] {
        exerciseLogs.sorted { $0.orderIndex < $1.orderIndex }
    }

    func complete() {
        completedAt = Date()
        isCompleted = true
        if let start = Optional(startedAt) {
            durationSeconds = Int(Date().timeIntervalSince(start))
        }
    }

    var formattedDuration: String {
        let hours = durationSeconds / 3600
        let minutes = (durationSeconds % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }

    var formattedDate: String {
        startedAt.formatted(date: .abbreviated, time: .omitted)
    }

    var totalVolume: Double {
        exerciseLogs.reduce(0) { total, log in
            total + log.totalVolume
        }
    }
}
