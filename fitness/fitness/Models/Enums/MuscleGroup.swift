import Foundation

enum MuscleGroup: String, Codable, CaseIterable, Identifiable {
    case chest
    case back
    case quads
    case hamstrings
    case glutes
    case shoulders
    case biceps
    case triceps
    case abs
    case calves
    case forearms
    case traps

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .chest: return L("muscle.chest", defaultValue: "Chest")
        case .back: return L("muscle.back", defaultValue: "Back")
        case .quads: return L("muscle.quads", defaultValue: "Quads")
        case .hamstrings: return L("muscle.hamstrings", defaultValue: "Hamstrings")
        case .glutes: return L("muscle.glutes", defaultValue: "Glutes")
        case .shoulders: return L("muscle.shoulders", defaultValue: "Shoulders")
        case .biceps: return L("muscle.biceps", defaultValue: "Biceps")
        case .triceps: return L("muscle.triceps", defaultValue: "Triceps")
        case .abs: return L("muscle.abs", defaultValue: "Abs")
        case .calves: return L("muscle.calves", defaultValue: "Calves")
        case .forearms: return L("muscle.forearms", defaultValue: "Forearms")
        case .traps: return L("muscle.traps", defaultValue: "Traps")
        }
    }

    // RP Volume Landmarks (sets per week)
    var maintenanceVolume: Int {
        switch self {
        case .chest: return 4
        case .back: return 6
        case .quads: return 6
        case .hamstrings: return 4
        case .glutes: return 0
        case .shoulders: return 4
        case .biceps: return 4
        case .triceps: return 2
        case .abs: return 0
        case .calves: return 4
        case .forearms: return 0
        case .traps: return 0
        }
    }

    var minEffectiveVolume: Int {
        switch self {
        case .chest: return 6
        case .back: return 8
        case .quads: return 8
        case .hamstrings: return 6
        case .glutes: return 4
        case .shoulders: return 8
        case .biceps: return 6
        case .triceps: return 4
        case .abs: return 4
        case .calves: return 6
        case .forearms: return 2
        case .traps: return 4
        }
    }

    var maxAdaptiveVolume: Int {
        switch self {
        case .chest: return 16
        case .back: return 18
        case .quads: return 15
        case .hamstrings: return 13
        case .glutes: return 10
        case .shoulders: return 19
        case .biceps: return 17
        case .triceps: return 12
        case .abs: return 14
        case .calves: return 14
        case .forearms: return 8
        case .traps: return 12
        }
    }

    var maxRecoverableVolume: Int {
        switch self {
        case .chest: return 22
        case .back: return 25
        case .quads: return 20
        case .hamstrings: return 18
        case .glutes: return 16
        case .shoulders: return 26
        case .biceps: return 24
        case .triceps: return 18
        case .abs: return 20
        case .calves: return 20
        case .forearms: return 14
        case .traps: return 20
        }
    }

    var isLargeMuscle: Bool {
        switch self {
        case .chest, .back, .quads, .hamstrings, .glutes: return true
        default: return false
        }
    }
}
