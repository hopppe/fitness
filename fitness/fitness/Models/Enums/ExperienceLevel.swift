import Foundation

enum ExperienceLevel: String, Codable, CaseIterable, Identifiable {
    case completeBeginner = "complete_beginner"
    case someExperience = "some_experience"
    case intermediate = "intermediate"
    case advanced = "advanced"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .completeBeginner: return String(localized: "experience.beginner", defaultValue: "Complete Beginner")
        case .someExperience: return String(localized: "experience.some", defaultValue: "Some Experience")
        case .intermediate: return String(localized: "experience.intermediate", defaultValue: "Intermediate")
        case .advanced: return String(localized: "experience.advanced", defaultValue: "Advanced")
        }
    }

    var subtitle: String {
        switch self {
        case .completeBeginner: return String(localized: "experience.beginner.sub", defaultValue: "New to lifting or less than 3 months")
        case .someExperience: return String(localized: "experience.some.sub", defaultValue: "3-12 months of consistent training")
        case .intermediate: return String(localized: "experience.intermediate.sub", defaultValue: "1-3 years of structured training")
        case .advanced: return String(localized: "experience.advanced.sub", defaultValue: "3+ years with periodized programming")
        }
    }

    var iconName: String {
        switch self {
        case .completeBeginner: return "1.circle.fill"
        case .someExperience: return "2.circle.fill"
        case .intermediate: return "3.circle.fill"
        case .advanced: return "4.circle.fill"
        }
    }

    // MARK: - Programming Parameters (ACSM 2009)

    var setsPerExercise: ClosedRange<Int> {
        switch self {
        case .completeBeginner: return 1...3
        case .someExperience: return 2...4
        case .intermediate: return 3...5
        case .advanced: return 3...6
        }
    }

    var trainingFrequencyRange: ClosedRange<Int> {
        switch self {
        case .completeBeginner: return 2...3
        case .someExperience: return 3...4
        case .intermediate: return 3...5
        case .advanced: return 4...6
        }
    }

    var usesRPE: Bool {
        switch self {
        case .completeBeginner, .someExperience: return false
        case .intermediate, .advanced: return true
        }
    }

    var mesocycleLengthWeeks: Int {
        switch self {
        case .completeBeginner: return 4
        case .someExperience: return 4
        case .intermediate: return 5
        case .advanced: return 6
        }
    }
}
