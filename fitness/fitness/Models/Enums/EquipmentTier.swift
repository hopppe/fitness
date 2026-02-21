import Foundation

enum EquipmentTier: String, Codable, CaseIterable, Identifiable {
    case fullGym = "full_gym"
    case homeGym = "home_gym"
    case minimal = "minimal"
    case bodyweightOnly = "bodyweight_only"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .fullGym: return String(localized: "equipment.fullGym", defaultValue: "Full Gym")
        case .homeGym: return String(localized: "equipment.homeGym", defaultValue: "Home Gym")
        case .minimal: return String(localized: "equipment.minimal", defaultValue: "Minimal Equipment")
        case .bodyweightOnly: return String(localized: "equipment.bodyweight", defaultValue: "Bodyweight Only")
        }
    }

    var subtitle: String {
        switch self {
        case .fullGym: return String(localized: "equipment.fullGym.sub", defaultValue: "Barbells, dumbbells, cables, machines")
        case .homeGym: return String(localized: "equipment.homeGym.sub", defaultValue: "Dumbbells, bench, pull-up bar")
        case .minimal: return String(localized: "equipment.minimal.sub", defaultValue: "Resistance bands, bodyweight")
        case .bodyweightOnly: return String(localized: "equipment.bodyweight.sub", defaultValue: "No equipment needed")
        }
    }

    var iconName: String {
        switch self {
        case .fullGym: return "dumbbell.fill"
        case .homeGym: return "house.fill"
        case .minimal: return "figure.flexibility"
        case .bodyweightOnly: return "figure.stand"
        }
    }

    var availableEquipment: Set<Equipment> {
        switch self {
        case .fullGym: return Set(Equipment.allCases)
        case .homeGym: return [.dumbbells, .bench, .pullUpBar, .bodyweight]
        case .minimal: return [.resistanceBands, .bodyweight]
        case .bodyweightOnly: return [.bodyweight]
        }
    }
}

enum Equipment: String, Codable, CaseIterable, Identifiable {
    case barbell
    case dumbbells
    case cables
    case machines
    case bench
    case pullUpBar = "pull_up_bar"
    case resistanceBands = "resistance_bands"
    case bodyweight
    case kettlebell
    case dipStation = "dip_station"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .barbell: return String(localized: "equip.barbell", defaultValue: "Barbell")
        case .dumbbells: return String(localized: "equip.dumbbells", defaultValue: "Dumbbells")
        case .cables: return String(localized: "equip.cables", defaultValue: "Cables")
        case .machines: return String(localized: "equip.machines", defaultValue: "Machines")
        case .bench: return String(localized: "equip.bench", defaultValue: "Bench")
        case .pullUpBar: return String(localized: "equip.pullUpBar", defaultValue: "Pull-up Bar")
        case .resistanceBands: return String(localized: "equip.bands", defaultValue: "Resistance Bands")
        case .bodyweight: return String(localized: "equip.bodyweight", defaultValue: "Bodyweight")
        case .kettlebell: return String(localized: "equip.kettlebell", defaultValue: "Kettlebell")
        case .dipStation: return String(localized: "equip.dipStation", defaultValue: "Dip Station")
        }
    }
}
