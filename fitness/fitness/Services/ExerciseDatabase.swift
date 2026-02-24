import Foundation
import SwiftData

@Observable
final class ExerciseDatabase {
    static let shared = ExerciseDatabase()

    private(set) var exercises: [ExerciseDefinition] = []

    init() {
        loadExercises()
    }

    private func loadExercises() {
        guard let url = Bundle.main.url(forResource: "ExerciseData", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([ExerciseDefinition].self, from: data) else {
            exercises = Self.fallbackExercises()
            return
        }
        exercises = decoded
    }

    // MARK: - Queries

    func exercises(for pattern: MovementPattern, equipment: Set<Equipment>) -> [ExerciseDefinition] {
        exercises
            .filter { $0.movementPattern == pattern }
            .filter { $0.isAvailable(with: equipment) }
            .sorted { $0.difficultyLevel < $1.difficultyLevel }
    }

    func exercises(for muscle: MuscleGroup, equipment: Set<Equipment>) -> [ExerciseDefinition] {
        exercises
            .filter { $0.primaryMuscles.contains(muscle) }
            .filter { $0.isAvailable(with: equipment) }
    }

    func bestExercise(for pattern: MovementPattern, equipment: Set<Equipment>, experience: ExperienceLevel) -> ExerciseDefinition? {
        let available = exercises(for: pattern, equipment: equipment)
        // Beginners get easier exercises
        let maxDifficulty = experience == .completeBeginner ? 2 : 5
        return available.first { $0.difficultyLevel <= maxDifficulty } ?? available.first
    }

    func search(query: String) -> [ExerciseDefinition] {
        let lowered = query.lowercased()
        return exercises.filter {
            $0.name.lowercased().contains(lowered) ||
            $0.nameArabic.lowercased().contains(lowered) ||
            $0.primaryMuscles.contains { $0.rawValue.contains(lowered) }
        }
    }

    func alternatives(for exercise: ExerciseDefinition, equipment: Set<Equipment>) -> [ExerciseDefinition] {
        exercises
            .filter { $0.name != exercise.name }
            .filter { $0.movementPattern == exercise.movementPattern }
            .filter { $0.isAvailable(with: equipment) }
            .sorted { $0.difficultyLevel < $1.difficultyLevel }
    }

    func exercises(forEquipment equipment: Set<Equipment>) -> [ExerciseDefinition] {
        exercises.filter { $0.isAvailable(with: equipment) }
    }

    /// Seed ExerciseTemplate models into SwiftData from the JSON data
    func seedTemplates(into context: ModelContext) {
        let descriptor = FetchDescriptor<ExerciseTemplate>()
        let existingCount = (try? context.fetchCount(descriptor)) ?? 0
        guard existingCount == 0 else { return }

        for def in exercises {
            let template = ExerciseTemplate(
                name: def.name,
                nameArabic: def.nameArabic,
                movementPattern: def.movementPattern,
                primaryMuscles: def.primaryMuscles,
                secondaryMuscles: def.secondaryMuscles,
                requiredEquipment: def.requiredEquipment,
                instructions: def.instructions,
                instructionsArabic: def.instructionsArabic,
                commonMistakes: def.commonMistakes,
                isCompound: def.movementPattern.isCompound,
                difficultyLevel: def.difficultyLevel,
                bodyweightProgressionOrder: def.bodyweightProgressionOrder
            )
            context.insert(template)
        }
        try? context.save()
    }
}

// MARK: - JSON Model

struct ExerciseDefinition: Codable, Identifiable {
    var id: String { name }
    let name: String
    let nameArabic: String
    let movementPatternRaw: String
    let primaryMusclesRaw: [String]
    let secondaryMusclesRaw: [String]
    let requiredEquipmentRaw: [String]
    let instructions: String
    let instructionsArabic: String
    let commonMistakes: String
    let difficultyLevel: Int
    let bodyweightProgressionOrder: Int?

    var movementPattern: MovementPattern {
        MovementPattern(rawValue: movementPatternRaw) ?? .horizontalPush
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

// MARK: - Fallback Exercises

extension ExerciseDatabase {
    static func fallbackExercises() -> [ExerciseDefinition] {
        // JSON is comprehensive; return empty if it fails to load
        []
    }
}
