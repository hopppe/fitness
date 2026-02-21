import Foundation
import SwiftData

@Model
final class TrainingDay {
    var id: UUID
    var dayIndex: Int // 0-based index within the week
    var labelRaw: String // TrainingDayLabel rawValue
    var focusRaw: String? // SessionFocus rawValue (for DUP)

    // Relationships
    var plan: WorkoutPlan?

    @Relationship(deleteRule: .cascade, inverse: \PlannedExercise.trainingDay)
    var exercises: [PlannedExercise] = []

    init(dayIndex: Int, label: TrainingDayLabel, focus: SessionFocus? = nil) {
        self.id = UUID()
        self.dayIndex = dayIndex
        self.labelRaw = label.rawValue
        self.focusRaw = focus?.rawValue
    }

    var label: TrainingDayLabel {
        TrainingDayLabel(rawValue: labelRaw) ?? .fullBodyA
    }

    var focus: SessionFocus? {
        guard let raw = focusRaw else { return nil }
        return SessionFocus(rawValue: raw)
    }

    var sortedExercises: [PlannedExercise] {
        exercises.sorted { $0.orderIndex < $1.orderIndex }
    }
}
