import Foundation
import SwiftData

@Model
final class ExerciseTemplate {
    var id: UUID
    var name: String
    var nameArabic: String
    var movementPatternRaw: String
    var primaryMusclesRaw: [String]
    var secondaryMusclesRaw: [String]
    var requiredEquipmentRaw: [String]
    var instructions: String
    var instructionsArabic: String
    var commonMistakes: String
    var isCompound: Bool
    var difficultyLevel: Int // 1-5
    var bodyweightProgressionOrder: Int? // for bodyweight exercise progressions

    init(
        name: String,
        nameArabic: String = "",
        movementPattern: MovementPattern,
        primaryMuscles: [MuscleGroup],
        secondaryMuscles: [MuscleGroup] = [],
        requiredEquipment: [Equipment],
        instructions: String = "",
        instructionsArabic: String = "",
        commonMistakes: String = "",
        isCompound: Bool = true,
        difficultyLevel: Int = 2,
        bodyweightProgressionOrder: Int? = nil
    ) {
        self.id = UUID()
        self.name = name
        self.nameArabic = nameArabic
        self.movementPatternRaw = movementPattern.rawValue
        self.primaryMusclesRaw = primaryMuscles.map(\.rawValue)
        self.secondaryMusclesRaw = secondaryMuscles.map(\.rawValue)
        self.requiredEquipmentRaw = requiredEquipment.map(\.rawValue)
        self.instructions = instructions
        self.instructionsArabic = instructionsArabic
        self.commonMistakes = commonMistakes
        self.isCompound = isCompound
        self.difficultyLevel = difficultyLevel
        self.bodyweightProgressionOrder = bodyweightProgressionOrder
    }

    // MARK: - Computed Properties

    var movementPattern: MovementPattern {
        get { MovementPattern(rawValue: movementPatternRaw) ?? .horizontalPush }
        set { movementPatternRaw = newValue.rawValue }
    }

    var primaryMuscles: [MuscleGroup] {
        primaryMusclesRaw.compactMap { MuscleGroup(rawValue: $0) }
    }

    var secondaryMuscles: [MuscleGroup] {
        secondaryMusclesRaw.compactMap { MuscleGroup(rawValue: $0) }
    }

    var requiredEquipment: [Equipment] {
        requiredEquipmentRaw.compactMap { Equipment(rawValue: $0) }
    }

    func isAvailable(with equipment: Set<Equipment>) -> Bool {
        let required = Set(requiredEquipment)
        return required.isSubset(of: equipment)
    }

    func localizedName(language: AppLanguage) -> String {
        switch language {
        case .arabic: return nameArabic.isEmpty ? name : nameArabic
        case .english: return name
        }
    }
}
