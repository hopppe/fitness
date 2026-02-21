import Foundation
import SwiftData

@Model
final class ExerciseLog {
    var id: UUID
    var orderIndex: Int
    var exerciseTemplateId: UUID
    var exerciseName: String
    var targetSets: Int
    var targetRepMin: Int
    var targetRepMax: Int
    var isCompleted: Bool
    var isSkipped: Bool

    // Relationships
    var session: WorkoutSession?

    @Relationship(deleteRule: .cascade, inverse: \SetLog.exerciseLog)
    var setLogs: [SetLog] = []

    init(
        orderIndex: Int,
        exerciseTemplateId: UUID,
        exerciseName: String,
        targetSets: Int,
        targetRepMin: Int,
        targetRepMax: Int
    ) {
        self.id = UUID()
        self.orderIndex = orderIndex
        self.exerciseTemplateId = exerciseTemplateId
        self.exerciseName = exerciseName
        self.targetSets = targetSets
        self.targetRepMin = targetRepMin
        self.targetRepMax = targetRepMax
        self.isCompleted = false
        self.isSkipped = false
    }

    var sortedSetLogs: [SetLog] {
        setLogs.sorted { $0.setNumber < $1.setNumber }
    }

    var completedSets: Int {
        setLogs.filter(\.isCompleted).count
    }

    var totalVolume: Double {
        setLogs.filter(\.isCompleted).reduce(0) { total, set in
            total + (set.weight * Double(set.repsCompleted))
        }
    }

    var bestSet: SetLog? {
        setLogs.filter(\.isCompleted).max { a, b in
            (a.weight * Double(a.repsCompleted)) < (b.weight * Double(b.repsCompleted))
        }
    }

    /// Estimated 1RM using Epley formula: weight × (1 + reps/30)
    var estimated1RM: Double? {
        guard let best = bestSet, best.weight > 0, best.repsCompleted > 0 else { return nil }
        if best.repsCompleted == 1 { return best.weight }
        return best.weight * (1.0 + Double(best.repsCompleted) / 30.0)
    }

    var targetRepRange: String {
        if targetRepMin == targetRepMax {
            return "\(targetRepMin)"
        }
        return "\(targetRepMin)-\(targetRepMax)"
    }
}
