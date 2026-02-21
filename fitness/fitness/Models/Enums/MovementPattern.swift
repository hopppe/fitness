import Foundation

enum MovementPattern: String, Codable, CaseIterable, Identifiable {
    case horizontalPush = "horizontal_push"
    case verticalPush = "vertical_push"
    case horizontalPull = "horizontal_pull"
    case verticalPull = "vertical_pull"
    case quadDominant = "quad_dominant"
    case hipHinge = "hip_hinge"
    case isolationArms = "isolation_arms"
    case isolationShoulders = "isolation_shoulders"
    case isolationLegs = "isolation_legs"
    case core
    case carry
    case conditioning

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .horizontalPush: return "Horizontal Push"
        case .verticalPush: return "Vertical Push"
        case .horizontalPull: return "Horizontal Pull"
        case .verticalPull: return "Vertical Pull"
        case .quadDominant: return "Squat / Quad Dominant"
        case .hipHinge: return "Hip Hinge"
        case .isolationArms: return "Arm Isolation"
        case .isolationShoulders: return "Shoulder Isolation"
        case .isolationLegs: return "Leg Isolation"
        case .core: return "Core"
        case .carry: return "Carry"
        case .conditioning: return "Conditioning"
        }
    }

    var isCompound: Bool {
        switch self {
        case .horizontalPush, .verticalPush, .horizontalPull, .verticalPull, .quadDominant, .hipHinge:
            return true
        default:
            return false
        }
    }

    var primaryMuscles: [MuscleGroup] {
        switch self {
        case .horizontalPush: return [.chest, .triceps, .shoulders]
        case .verticalPush: return [.shoulders, .triceps]
        case .horizontalPull: return [.back, .biceps]
        case .verticalPull: return [.back, .biceps]
        case .quadDominant: return [.quads, .glutes]
        case .hipHinge: return [.hamstrings, .glutes, .back]
        case .isolationArms: return [.biceps, .triceps]
        case .isolationShoulders: return [.shoulders]
        case .isolationLegs: return [.quads, .hamstrings, .calves]
        case .core: return [.abs]
        case .carry: return [.forearms, .traps, .abs]
        case .conditioning: return []
        }
    }

    /// Sort priority for exercise ordering (NSCA rules: compound before isolation, large before small)
    var sortPriority: Int {
        switch self {
        case .quadDominant, .hipHinge: return 0
        case .horizontalPush, .horizontalPull: return 1
        case .verticalPush, .verticalPull: return 2
        case .core, .carry: return 3
        case .isolationShoulders, .isolationLegs: return 4
        case .isolationArms: return 5
        case .conditioning: return 6
        }
    }
}
