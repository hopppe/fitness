import Foundation
import SwiftData

@Model
final class SetLog {
    var id: UUID
    var setNumber: Int
    var weight: Double
    var repsCompleted: Int
    var targetRepMin: Int
    var targetRepMax: Int
    var rpe: Double? // nil if not using RPE
    var setTypeRaw: String
    var isCompleted: Bool
    var completedAt: Date?

    // Relationships
    var exerciseLog: ExerciseLog?

    init(
        setNumber: Int,
        weight: Double = 0,
        repsCompleted: Int = 0,
        targetRepMin: Int = 8,
        targetRepMax: Int = 12,
        rpe: Double? = nil,
        setType: SetType = .working
    ) {
        self.id = UUID()
        self.setNumber = setNumber
        self.weight = weight
        self.repsCompleted = repsCompleted
        self.targetRepMin = targetRepMin
        self.targetRepMax = targetRepMax
        self.rpe = rpe
        self.setTypeRaw = setType.rawValue
        self.isCompleted = false
        self.completedAt = nil
    }

    var setType: SetType {
        SetType(rawValue: setTypeRaw) ?? .working
    }

    var volume: Double {
        weight * Double(repsCompleted)
    }

    var targetRepRange: String {
        if targetRepMin == targetRepMax {
            return "\(targetRepMin)"
        }
        return "\(targetRepMin)-\(targetRepMax)"
    }

    func complete(weight: Double, reps: Int, rpe: Double? = nil) {
        self.weight = weight
        self.repsCompleted = reps
        self.rpe = rpe
        self.isCompleted = true
        self.completedAt = Date()
    }

    /// Whether the user hit the top of the rep range (signals weight increase)
    var hitTopOfRange: Bool {
        repsCompleted >= targetRepMax
    }

    /// Whether the user missed the bottom of the rep range (signals potential deload)
    var missedBottomOfRange: Bool {
        isCompleted && repsCompleted < targetRepMin
    }
}
