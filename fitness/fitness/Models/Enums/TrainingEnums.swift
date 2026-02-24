import Foundation

// MARK: - Split Type

enum SplitType: String, Codable, CaseIterable, Identifiable {
    case fullBody = "full_body"
    case upperLower = "upper_lower"
    case pushPullLegs = "push_pull_legs"
    case bodyPart = "body_part"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .fullBody: return "Full Body"
        case .upperLower: return "Upper / Lower"
        case .pushPullLegs: return "Push / Pull / Legs"
        case .bodyPart: return "Body Part Split"
        }
    }

    var minDaysPerWeek: Int {
        switch self {
        case .fullBody: return 2
        case .upperLower: return 3
        case .pushPullLegs: return 3
        case .bodyPart: return 4
        }
    }
}

// MARK: - Periodization Model

enum PeriodizationModel: String, Codable {
    case linear
    case dailyUndulating = "daily_undulating"
    case block

    var displayName: String {
        switch self {
        case .linear: return "Linear Periodization"
        case .dailyUndulating: return "Daily Undulating (DUP)"
        case .block: return "Block Periodization"
        }
    }
}

// MARK: - Session Focus (for DUP)

enum SessionFocus: String, Codable {
    case strength
    case hypertrophy
    case power
    case endurance

    var repRange: ClosedRange<Int> {
        switch self {
        case .strength: return 3...5
        case .hypertrophy: return 8...12
        case .power: return 3...6
        case .endurance: return 12...20
        }
    }

    var restSeconds: Int {
        switch self {
        case .strength: return 240
        case .hypertrophy: return 90
        case .power: return 180
        case .endurance: return 45
        }
    }
}

// MARK: - Set Type

enum SetType: String, Codable {
    case working
    case warmup
    case dropSet = "drop_set"
    case restPause = "rest_pause"
    case amrap
    case myoReps = "myo_reps"

    var displayName: String {
        switch self {
        case .working: return "Working Set"
        case .warmup: return "Warm-up"
        case .dropSet: return "Drop Set"
        case .restPause: return "Rest-Pause"
        case .amrap: return "AMRAP"
        case .myoReps: return "Myo-Reps"
        }
    }
}

// MARK: - Day Label

enum TrainingDayLabel: String, Codable {
    case upperA = "upper_a"
    case upperB = "upper_b"
    case lowerA = "lower_a"
    case lowerB = "lower_b"
    case push
    case pull
    case legs
    case fullBodyA = "full_body_a"
    case fullBodyB = "full_body_b"
    case fullBodyC = "full_body_c"
    case chestTriceps = "chest_triceps"
    case backBiceps = "back_biceps"
    case shoulders
    case legsGlutes = "legs_glutes"

    var displayName: String {
        switch self {
        case .upperA: return "Push & Pull"
        case .upperB: return "Upper Volume"
        case .lowerA: return "Squat Day"
        case .lowerB: return "Hinge Day"
        case .push: return "Push Day"
        case .pull: return "Pull Day"
        case .legs: return "Leg Day"
        case .fullBodyA: return "Total Body: Power"
        case .fullBodyB: return "Total Body: Build"
        case .fullBodyC: return "Total Body: Burn"
        case .chestTriceps: return "Chest & Tris"
        case .backBiceps: return "Back & Bis"
        case .shoulders: return "Shoulder Day"
        case .legsGlutes: return "Legs & Glutes"
        }
    }

    var shortName: String {
        switch self {
        case .upperA: return "Push/Pull"
        case .upperB: return "Upper Vol"
        case .lowerA: return "Squat"
        case .lowerB: return "Hinge"
        case .push: return "Push"
        case .pull: return "Pull"
        case .legs: return "Legs"
        case .fullBodyA: return "Power"
        case .fullBodyB: return "Build"
        case .fullBodyC: return "Burn"
        case .chestTriceps: return "Ch+Tri"
        case .backBiceps: return "Bk+Bi"
        case .shoulders: return "Delts"
        case .legsGlutes: return "Lg/Gl"
        }
    }
}

// MARK: - App Language

enum AppLanguage: String, Codable, CaseIterable, Identifiable {
    case english = "en"
    case arabic = "ar"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .english: return "English"
        case .arabic: return "العربية"
        }
    }

    var isRTL: Bool {
        self == .arabic
    }
}
