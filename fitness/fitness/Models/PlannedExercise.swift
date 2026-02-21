import Foundation
import SwiftData

@Model
final class PlannedExercise {
    var id: UUID
    var orderIndex: Int
    var exerciseTemplateId: UUID // reference to ExerciseTemplate
    var exerciseName: String // denormalized for quick display
    var targetSets: Int
    var targetRepMin: Int
    var targetRepMax: Int
    var targetRPE: Double? // nil for beginners (use percentage-based)
    var restSeconds: Int
    var setTypeRaw: String
    var supersetGroupId: UUID? // exercises with same ID are superset partners
    var notes: String
    var prescribedWeight: Double? // auto-calculated from user's maxes
    var lastSetIsAMRAP: Bool // last set goes to failure for 1RM tracking

    // Relationships
    var trainingDay: TrainingDay?

    init(
        orderIndex: Int,
        exerciseTemplateId: UUID,
        exerciseName: String,
        targetSets: Int,
        targetRepMin: Int,
        targetRepMax: Int,
        targetRPE: Double? = nil,
        restSeconds: Int = 90,
        setType: SetType = .working,
        supersetGroupId: UUID? = nil,
        notes: String = ""
    ) {
        self.id = UUID()
        self.orderIndex = orderIndex
        self.exerciseTemplateId = exerciseTemplateId
        self.exerciseName = exerciseName
        self.targetSets = targetSets
        self.targetRepMin = targetRepMin
        self.targetRepMax = targetRepMax
        self.targetRPE = targetRPE
        self.restSeconds = restSeconds
        self.setTypeRaw = setType.rawValue
        self.supersetGroupId = supersetGroupId
        self.notes = notes
        self.prescribedWeight = nil
        self.lastSetIsAMRAP = true // default: last set is always AMRAP
    }

    var setType: SetType {
        SetType(rawValue: setTypeRaw) ?? .working
    }

    var targetRepRange: String {
        if targetRepMin == targetRepMax {
            return "\(targetRepMin)"
        }
        return "\(targetRepMin)-\(targetRepMax)"
    }
}
