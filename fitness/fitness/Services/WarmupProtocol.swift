import Foundation

struct WarmupSet {
    let percentage: Double
    let reps: Int
    let weight: Double
}

struct WarmupProtocol {
    /// Generate warmup sets for a given working weight.
    /// - Parameters:
    ///   - workingWeight: The target working weight in kg
    ///   - isDumbbell: Whether this is a dumbbell exercise (per-hand weight)
    /// - Returns: Array of warmup sets with calculated weights, or empty if no warmup needed
    static func warmupSets(workingWeight: Double, isDumbbell: Bool) -> [WarmupSet] {
        let threshold: Double = isDumbbell ? 10 : 20
        guard workingWeight >= threshold else { return [] }

        let tiers: [(ceiling: Double, percentagesAndReps: [(Double, Int)])] = [
            (70,  [(0.40, 8), (0.65, 5)]),
            (110, [(0.40, 8), (0.60, 5), (0.80, 3)]),
            (150, [(0.30, 8), (0.50, 5), (0.70, 3), (0.85, 2)]),
            (.infinity, [(0.20, 10), (0.40, 6), (0.60, 4), (0.75, 2), (0.875, 1)])
        ]

        // For dumbbells, compare the total (2× per-hand) against barbell tiers
        let compareWeight = isDumbbell ? workingWeight * 2 : workingWeight

        let tier = tiers.first { compareWeight < $0.ceiling } ?? tiers.last!

        return tier.percentagesAndReps.map { (pct, reps) in
            let raw = workingWeight * pct
            let rounded = isDumbbell ? roundToNearest(raw, increment: 2.0) : roundToNearest(raw, increment: 2.5)
            return WarmupSet(percentage: pct, reps: reps, weight: max(rounded, isDumbbell ? 2.0 : 2.5))
        }
    }

    static let warmupRestSeconds: Int = 45

    private static func roundToNearest(_ value: Double, increment: Double) -> Double {
        (value / increment).rounded() * increment
    }
}
