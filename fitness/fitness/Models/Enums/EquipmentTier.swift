import Foundation

enum EquipmentTier: String, Codable, CaseIterable, Identifiable {
    case fullGym = "full_gym"
    case homeGym = "home_gym"
    case minimal = "minimal"
    case bodyweightOnly = "bodyweight_only"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .fullGym: return L("equipment.fullGym", defaultValue: "Full Gym")
        case .homeGym: return L("equipment.homeGym", defaultValue: "Home Gym")
        case .minimal: return L("equipment.minimal", defaultValue: "Minimal Equipment")
        case .bodyweightOnly: return L("equipment.bodyweight", defaultValue: "Bodyweight Only")
        }
    }

    var subtitle: String {
        switch self {
        case .fullGym: return L("equipment.fullGym.sub", defaultValue: "Barbells, dumbbells, cables, machines")
        case .homeGym: return L("equipment.homeGym.sub", defaultValue: "Dumbbells, bench, pull-up bar")
        case .minimal: return L("equipment.minimal.sub", defaultValue: "Resistance bands, bodyweight")
        case .bodyweightOnly: return L("equipment.bodyweight.sub", defaultValue: "No equipment needed")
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
        case .barbell: return L("equip.barbell", defaultValue: "Barbell")
        case .dumbbells: return L("equip.dumbbells", defaultValue: "Dumbbells")
        case .cables: return L("equip.cables", defaultValue: "Cables")
        case .machines: return L("equip.machines", defaultValue: "Machines")
        case .bench: return L("equip.bench", defaultValue: "Bench")
        case .pullUpBar: return L("equip.pullUpBar", defaultValue: "Pull-up Bar")
        case .resistanceBands: return L("equip.bands", defaultValue: "Resistance Bands")
        case .bodyweight: return L("equip.bodyweight", defaultValue: "Bodyweight")
        case .kettlebell: return L("equip.kettlebell", defaultValue: "Kettlebell")
        case .dipStation: return L("equip.dipStation", defaultValue: "Dip Station")
        }
    }
}
