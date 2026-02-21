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
        // Core exercises that are always available even without JSON
        let exercises: [[String: Any]] = [
            // Horizontal Push
            ex("Barbell Bench Press", "بنش بريس بالبار", "horizontal_push", ["chest"], ["triceps", "shoulders"], ["barbell", "bench"], 2),
            ex("Dumbbell Bench Press", "بنش بريس بالدمبل", "horizontal_push", ["chest"], ["triceps", "shoulders"], ["dumbbells", "bench"], 1),
            ex("Push-ups", "تمرين الضغط", "horizontal_push", ["chest"], ["triceps", "shoulders"], ["bodyweight"], 1, progression: 1),
            ex("Incline Push-ups", "ضغط مائل", "horizontal_push", ["chest"], ["triceps", "shoulders"], ["bodyweight"], 1, progression: 0),

            // Vertical Push
            ex("Overhead Press", "رفع فوق الرأس بالبار", "vertical_push", ["shoulders"], ["triceps"], ["barbell"], 2),
            ex("Dumbbell Shoulder Press", "رفع الكتف بالدمبل", "vertical_push", ["shoulders"], ["triceps"], ["dumbbells"], 1),
            ex("Pike Push-ups", "ضغط بايك", "vertical_push", ["shoulders"], ["triceps"], ["bodyweight"], 2, progression: 1),

            // Horizontal Pull
            ex("Barbell Row", "تجديف بالبار", "horizontal_pull", ["back"], ["biceps"], ["barbell"], 2),
            ex("Dumbbell Row", "تجديف بالدمبل", "horizontal_pull", ["back"], ["biceps"], ["dumbbells"], 1),
            ex("Cable Row", "تجديف بالكيبل", "horizontal_pull", ["back"], ["biceps"], ["cables"], 1),
            ex("Inverted Row", "تجديف معكوس", "horizontal_pull", ["back"], ["biceps"], ["bodyweight", "pull_up_bar"], 2, progression: 1),
            ex("Band Row", "تجديف بالحبل", "horizontal_pull", ["back"], ["biceps"], ["resistance_bands"], 1),

            // Vertical Pull
            ex("Pull-ups", "عقلة", "vertical_pull", ["back"], ["biceps"], ["pull_up_bar"], 3, progression: 2),
            ex("Lat Pulldown", "سحب علوي", "vertical_pull", ["back"], ["biceps"], ["cables"], 1),
            ex("Band Pulldown", "سحب بالحبل", "vertical_pull", ["back"], ["biceps"], ["resistance_bands"], 1),

            // Quad Dominant
            ex("Barbell Squat", "سكوات بالبار", "quad_dominant", ["quads"], ["glutes", "hamstrings"], ["barbell"], 3),
            ex("Goblet Squat", "سكوات جوبلت", "quad_dominant", ["quads"], ["glutes"], ["dumbbells"], 1),
            ex("Leg Press", "ليج بريس", "quad_dominant", ["quads"], ["glutes"], ["machines"], 1),
            ex("Bulgarian Split Squat", "سبليت سكوات بلغاري", "quad_dominant", ["quads"], ["glutes"], ["bodyweight"], 2, progression: 2),
            ex("Bodyweight Squat", "سكوات", "quad_dominant", ["quads"], ["glutes"], ["bodyweight"], 1, progression: 1),
            ex("Lunges", "لنجز", "quad_dominant", ["quads"], ["glutes"], ["bodyweight"], 1, progression: 1),

            // Hip Hinge
            ex("Barbell Deadlift", "ديدلفت بالبار", "hip_hinge", ["hamstrings", "back"], ["glutes"], ["barbell"], 3),
            ex("Romanian Deadlift", "ديدلفت روماني", "hip_hinge", ["hamstrings"], ["glutes", "back"], ["barbell"], 2),
            ex("Dumbbell RDL", "ديدلفت روماني بالدمبل", "hip_hinge", ["hamstrings"], ["glutes"], ["dumbbells"], 1),
            ex("Single-Leg RDL", "ديدلفت رجل واحدة", "hip_hinge", ["hamstrings"], ["glutes"], ["bodyweight"], 2, progression: 1),
            ex("Hip Thrust", "هيب ثرست", "hip_hinge", ["glutes"], ["hamstrings"], ["barbell", "bench"], 2),

            // Isolation Arms
            ex("Barbell Curl", "كيرل بالبار", "isolation_arms", ["biceps"], [], ["barbell"], 1),
            ex("Dumbbell Curl", "كيرل بالدمبل", "isolation_arms", ["biceps"], [], ["dumbbells"], 1),
            ex("Cable Curl", "كيرل بالكيبل", "isolation_arms", ["biceps"], [], ["cables"], 1),
            ex("Band Curl", "كيرل بالحبل", "isolation_arms", ["biceps"], [], ["resistance_bands"], 1),
            ex("Tricep Pushdown", "بوش داون ترايسبس", "isolation_arms", ["triceps"], [], ["cables"], 1),
            ex("Dumbbell Tricep Extension", "تمديد ترايسبس بالدمبل", "isolation_arms", ["triceps"], [], ["dumbbells"], 1),
            ex("Diamond Push-ups", "ضغط ماسي", "isolation_arms", ["triceps"], ["chest"], ["bodyweight"], 2),
            ex("Hammer Curl", "كيرل هامر", "isolation_arms", ["biceps"], ["forearms"], ["dumbbells"], 1),
            ex("Skull Crusher", "سكل كرشر", "isolation_arms", ["triceps"], [], ["barbell", "bench"], 2),

            // Isolation Shoulders
            ex("Lateral Raise", "رفع جانبي", "isolation_shoulders", ["shoulders"], [], ["dumbbells"], 1),
            ex("Cable Lateral Raise", "رفع جانبي بالكيبل", "isolation_shoulders", ["shoulders"], [], ["cables"], 1),
            ex("Band Lateral Raise", "رفع جانبي بالحبل", "isolation_shoulders", ["shoulders"], [], ["resistance_bands"], 1),
            ex("Face Pull", "فيس بول", "isolation_shoulders", ["shoulders"], ["traps"], ["cables"], 1),
            ex("Rear Delt Fly", "فلاي خلفي", "isolation_shoulders", ["shoulders"], [], ["dumbbells"], 1),

            // Isolation Legs
            ex("Leg Curl", "ليج كيرل", "isolation_legs", ["hamstrings"], [], ["machines"], 1),
            ex("Leg Extension", "ليج اكستنشن", "isolation_legs", ["quads"], [], ["machines"], 1),
            ex("Calf Raise", "رفع الساق", "isolation_legs", ["calves"], [], ["bodyweight"], 1),
            ex("Standing Calf Raise", "رفع الساق واقف", "isolation_legs", ["calves"], [], ["machines"], 1),

            // Core
            ex("Plank", "بلانك", "core", ["abs"], [], ["bodyweight"], 1),
            ex("Hanging Leg Raise", "رفع الأرجل معلق", "core", ["abs"], [], ["pull_up_bar"], 2),
            ex("Cable Crunch", "كرنش بالكيبل", "core", ["abs"], [], ["cables"], 1),
            ex("Ab Wheel Rollout", "عجلة البطن", "core", ["abs"], [], ["bodyweight"], 3),
        ]

        return exercises.compactMap { dict -> ExerciseDefinition? in
            guard let name = dict["name"] as? String,
                  let nameAr = dict["nameArabic"] as? String,
                  let pattern = dict["movementPatternRaw"] as? String,
                  let primary = dict["primaryMusclesRaw"] as? [String],
                  let secondary = dict["secondaryMusclesRaw"] as? [String],
                  let equipment = dict["requiredEquipmentRaw"] as? [String],
                  let difficulty = dict["difficultyLevel"] as? Int else { return nil }

            return ExerciseDefinition(
                name: name,
                nameArabic: nameAr,
                movementPatternRaw: pattern,
                primaryMusclesRaw: primary,
                secondaryMusclesRaw: secondary,
                requiredEquipmentRaw: equipment,
                instructions: "",
                instructionsArabic: "",
                commonMistakes: "",
                difficultyLevel: difficulty,
                bodyweightProgressionOrder: dict["bodyweightProgressionOrder"] as? Int
            )
        }
    }

    private static func ex(
        _ name: String, _ nameAr: String, _ pattern: String,
        _ primary: [String], _ secondary: [String], _ equipment: [String],
        _ difficulty: Int, progression: Int? = nil
    ) -> [String: Any] {
        var dict: [String: Any] = [
            "name": name, "nameArabic": nameAr, "movementPatternRaw": pattern,
            "primaryMusclesRaw": primary, "secondaryMusclesRaw": secondary,
            "requiredEquipmentRaw": equipment, "difficultyLevel": difficulty
        ]
        if let p = progression { dict["bodyweightProgressionOrder"] = p }
        return dict
    }
}
