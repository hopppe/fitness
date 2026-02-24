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
    var restSeconds: Int = 90
    var supersetGroupId: UUID?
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
        targetRepMax: Int,
        restSeconds: Int = 90,
        supersetGroupId: UUID? = nil
    ) {
        self.id = UUID()
        self.orderIndex = orderIndex
        self.exerciseTemplateId = exerciseTemplateId
        self.exerciseName = exerciseName
        self.targetSets = targetSets
        self.targetRepMin = targetRepMin
        self.targetRepMax = targetRepMax
        self.restSeconds = restSeconds
        self.supersetGroupId = supersetGroupId
        self.isCompleted = false
        self.isSkipped = false
    }

    var sortedSetLogs: [SetLog] {
        setLogs.sorted { $0.setNumber < $1.setNumber }
    }

    var completedSets: Int {
        setLogs.filter(\.isCompleted).count
    }

    var completedWorkingSets: Int {
        setLogs.filter { $0.isCompleted && $0.setType != .warmup }.count
    }

    var workingSetCount: Int {
        setLogs.filter { $0.setType == .working || $0.setType == .amrap }.count
    }

    var warmupSetCount: Int {
        setLogs.filter { $0.setType == .warmup }.count
    }

    var totalVolume: Double {
        setLogs.filter { $0.isCompleted && $0.setType != .warmup }.reduce(0) { total, set in
            total + (set.weight * Double(set.repsCompleted))
        }
    }

    var bestSet: SetLog? {
        setLogs.filter { $0.isCompleted && $0.setType != .warmup }.max { a, b in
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
