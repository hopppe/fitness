import Foundation

enum FitnessGoal: String, Codable, CaseIterable, Identifiable {
    case buildMuscle = "build_muscle"
    case getLean = "get_lean"
    case buildStrength = "build_strength"
    case loseWeight = "lose_weight"
    case generalFitness = "general_fitness"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .buildMuscle: return String(localized: "goal.buildMuscle", defaultValue: "Build Muscle")
        case .getLean: return String(localized: "goal.getLean", defaultValue: "Get Lean / Toned")
        case .buildStrength: return String(localized: "goal.buildStrength", defaultValue: "Build Strength")
        case .loseWeight: return String(localized: "goal.loseWeight", defaultValue: "Lose Weight")
        case .generalFitness: return String(localized: "goal.generalFitness", defaultValue: "General Fitness")
        }
    }

    var subtitle: String {
        switch self {
        case .buildMuscle: return String(localized: "goal.buildMuscle.sub", defaultValue: "Hypertrophy-focused training")
        case .getLean: return String(localized: "goal.getLean.sub", defaultValue: "Build muscle, lose fat")
        case .buildStrength: return String(localized: "goal.buildStrength.sub", defaultValue: "Heavy compounds, low reps")
        case .loseWeight: return String(localized: "goal.loseWeight.sub", defaultValue: "Fat loss with muscle preservation")
        case .generalFitness: return String(localized: "goal.generalFitness.sub", defaultValue: "Strength + conditioning + power")
        }
    }

    var iconName: String {
        switch self {
        case .buildMuscle: return "figure.strengthtraining.traditional"
        case .getLean: return "figure.mixed.cardio"
        case .buildStrength: return "figure.strengthtraining.functional"
        case .loseWeight: return "flame.fill"
        case .generalFitness: return "figure.run"
        }
    }

    // MARK: - Programming Parameters

    var primaryRepRange: ClosedRange<Int> {
        switch self {
        case .buildMuscle, .getLean: return 6...12
        case .buildStrength: return 1...6
        case .loseWeight: return 8...15
        case .generalFitness: return 6...12
        }
    }

    var primaryLoadPercentage: ClosedRange<Double> {
        switch self {
        case .buildMuscle, .getLean: return 0.67...0.85
        case .buildStrength: return 0.80...1.0
        case .loseWeight: return 0.60...0.75
        case .generalFitness: return 0.60...0.80
        }
    }

    var defaultRestSeconds: Int {
        switch self {
        case .buildMuscle, .getLean: return 90
        case .buildStrength: return 180
        case .loseWeight: return 60
        case .generalFitness: return 90
        }
    }
}
