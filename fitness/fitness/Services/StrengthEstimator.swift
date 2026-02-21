import Foundation

/// Estimates 1RM from submaximal performance and prescribes working weights.
/// Uses multiple peer-reviewed formulas and exercise strength ratios.
struct StrengthEstimator {

    // MARK: - 1RM Estimation Formulas

    /// All major 1RM estimation formulas from the literature.
    /// Each returns estimated 1RM given weight lifted and reps completed.
    /// Most accurate in the 1-10 rep range; accuracy decreases above 10 reps.

    /// Epley (1985) — Most widely used, linear model
    /// Citation: Epley B. Poundage Chart. Boyd Epley Workout. 1985.
    static func epley(weight: Double, reps: Int) -> Double {
        guard reps > 0, weight > 0 else { return 0 }
        if reps == 1 { return weight }
        return weight * (1.0 + Double(reps) / 30.0)
    }

    /// Brzycki (1993) — Very popular, slightly more conservative at high reps
    /// Citation: Brzycki M. Strength testing: predicting a one-rep max from reps-to-fatigue. JOPERD. 1993;64(1):88-90.
    static func brzycki(weight: Double, reps: Int) -> Double {
        guard reps > 0, reps < 37, weight > 0 else { return 0 }
        if reps == 1 { return weight }
        return weight * (36.0 / (37.0 - Double(reps)))
    }

    /// Lander (1985)
    static func lander(weight: Double, reps: Int) -> Double {
        guard reps > 0, weight > 0 else { return 0 }
        if reps == 1 { return weight }
        return (100.0 * weight) / (101.3 - 2.67123 * Double(reps))
    }

    /// Lombardi (1989)
    static func lombardi(weight: Double, reps: Int) -> Double {
        guard reps > 0, weight > 0 else { return 0 }
        if reps == 1 { return weight }
        return weight * pow(Double(reps), 0.10)
    }

    /// Mayhew et al. (1992)
    /// Citation: Mayhew JL et al. Relative muscular endurance performance as a predictor of bench press strength in college men and women. J Appl Sport Sci Res. 1992;6(4):200-206.
    static func mayhew(weight: Double, reps: Int) -> Double {
        guard reps > 0, weight > 0 else { return 0 }
        if reps == 1 { return weight }
        return (100.0 * weight) / (52.2 + 41.9 * exp(-0.055 * Double(reps)))
    }

    /// O'Conner et al. (1989)
    static func oconner(weight: Double, reps: Int) -> Double {
        guard reps > 0, weight > 0 else { return 0 }
        if reps == 1 { return weight }
        return weight * (1.0 + 0.025 * Double(reps))
    }

    /// Wathen (1994)
    /// Citation: Wathen D. Load assignment. In: Essentials of Strength Training and Conditioning. Human Kinetics. 1994.
    static func wathen(weight: Double, reps: Int) -> Double {
        guard reps > 0, weight > 0 else { return 0 }
        if reps == 1 { return weight }
        return (100.0 * weight) / (48.8 + 53.8 * exp(-0.075 * Double(reps)))
    }

    // MARK: - Best Estimate (Average of Top Formulas)

    /// Returns the average of Epley, Brzycki, and Mayhew — the three most validated formulas.
    /// Research shows averaging multiple formulas improves accuracy (LeSuer et al. 1997).
    static func estimatedMax(weight: Double, reps: Int) -> Double {
        guard reps > 0, weight > 0 else { return 0 }
        if reps == 1 { return weight }

        let estimates = [
            epley(weight: weight, reps: reps),
            brzycki(weight: weight, reps: reps),
            mayhew(weight: weight, reps: reps),
        ]
        return estimates.reduce(0, +) / Double(estimates.count)
    }

    // MARK: - Percentage of 1RM Table

    /// Returns the estimated percentage of 1RM for a given rep count.
    /// Based on Brzycki and widely-used NSCA rep-percentage table.
    static func percentageOf1RM(forReps reps: Int) -> Double {
        let table: [Int: Double] = [
            1: 1.00, 2: 0.97, 3: 0.94, 4: 0.92, 5: 0.89,
            6: 0.86, 7: 0.83, 8: 0.81, 9: 0.78, 10: 0.75,
            11: 0.73, 12: 0.71, 13: 0.70, 14: 0.68, 15: 0.67,
            16: 0.65, 17: 0.64, 18: 0.63, 19: 0.61, 20: 0.60,
        ]
        if let pct = table[reps] { return pct }
        if reps > 20 { return max(0.50, 0.60 - Double(reps - 20) * 0.01) }
        return 1.0
    }

    /// Calculate the working weight for a target rep range from a known 1RM.
    static func workingWeight(from oneRepMax: Double, targetReps: Int) -> Double {
        let pct = percentageOf1RM(forReps: targetReps)
        return roundToNearest(oneRepMax * pct, increment: 2.5)
    }

    // MARK: - RPE/RIR to Percentage Table

    /// Maps (reps, RPE) to percentage of 1RM.
    /// Based on Helms et al. (2016) and Zourdos et al. (2016).
    /// RPE 10 = 0 RIR, RPE 9 = 1 RIR, RPE 8 = 2 RIR, etc.
    static func percentageFor(reps: Int, rpe: Double) -> Double {
        // Each rep "costs" roughly 3% of 1RM
        // Each RIR "costs" roughly 3% as well
        // Base: 1 rep at RPE 10 = 100%
        let rir = 10.0 - rpe
        let repDeduction = Double(reps - 1) * 0.03
        let rirDeduction = rir * 0.03
        return max(0.50, 1.0 - repDeduction - rirDeduction)
    }

    /// Prescribe a working weight from 1RM, target reps, and target RPE.
    static func prescribedWeight(oneRepMax: Double, targetReps: Int, targetRPE: Double) -> Double {
        let pct = percentageFor(reps: targetReps, rpe: targetRPE)
        return roundToNearest(oneRepMax * pct, increment: 2.5)
    }

    // MARK: - Exercise Strength Ratios

    /// Ratios relative to bench press 1RM (the most commonly known lift).
    /// Sources: Symmetric Strength standards, ExRx.net strength standards,
    /// Rippetoe's "Practical Programming", various coaching resources.
    /// These are approximate population averages for intermediate male lifters.

    enum ReferenceExercise: String, CaseIterable {
        case barbellBenchPress = "Barbell Bench Press"
        case barbellSquat = "Barbell Squat"
        case barbellDeadlift = "Barbell Deadlift"
    }

    struct ExerciseRatio {
        let exerciseName: String
        let ratioToBench: Double      // multiplier relative to bench 1RM
        let ratioToSquat: Double       // multiplier relative to squat 1RM
        let ratioToDeadlift: Double    // multiplier relative to deadlift 1RM
    }

    /// Comprehensive ratio table for estimating exercise weights from the big 3.
    static let exerciseRatios: [ExerciseRatio] = [
        // The Big 3 (relative to each other)
        // Average male intermediate: Bench 1.0x, Squat 1.25x, Deadlift 1.5x (of bench)
        ExerciseRatio(exerciseName: "Barbell Bench Press",     ratioToBench: 1.00, ratioToSquat: 0.80, ratioToDeadlift: 0.67),
        ExerciseRatio(exerciseName: "Barbell Squat",           ratioToBench: 1.25, ratioToSquat: 1.00, ratioToDeadlift: 0.83),
        ExerciseRatio(exerciseName: "Barbell Deadlift",        ratioToBench: 1.50, ratioToSquat: 1.20, ratioToDeadlift: 1.00),

        // Upper Body Push
        ExerciseRatio(exerciseName: "Dumbbell Bench Press",    ratioToBench: 0.80, ratioToSquat: 0.64, ratioToDeadlift: 0.53),
        ExerciseRatio(exerciseName: "Overhead Press",          ratioToBench: 0.65, ratioToSquat: 0.52, ratioToDeadlift: 0.43),
        ExerciseRatio(exerciseName: "Dumbbell Shoulder Press", ratioToBench: 0.55, ratioToSquat: 0.44, ratioToDeadlift: 0.37),

        // Upper Body Pull
        ExerciseRatio(exerciseName: "Barbell Row",             ratioToBench: 0.80, ratioToSquat: 0.64, ratioToDeadlift: 0.53),
        ExerciseRatio(exerciseName: "Dumbbell Row",            ratioToBench: 0.45, ratioToSquat: 0.36, ratioToDeadlift: 0.30),

        // Lower Body
        ExerciseRatio(exerciseName: "Romanian Deadlift",       ratioToBench: 1.00, ratioToSquat: 0.80, ratioToDeadlift: 0.67),
        ExerciseRatio(exerciseName: "Dumbbell RDL",            ratioToBench: 0.55, ratioToSquat: 0.44, ratioToDeadlift: 0.37),
        ExerciseRatio(exerciseName: "Goblet Squat",            ratioToBench: 0.45, ratioToSquat: 0.36, ratioToDeadlift: 0.30),
        ExerciseRatio(exerciseName: "Hip Thrust",              ratioToBench: 1.10, ratioToSquat: 0.88, ratioToDeadlift: 0.73),

        // Isolation
        ExerciseRatio(exerciseName: "Dumbbell Curl",           ratioToBench: 0.22, ratioToSquat: 0.18, ratioToDeadlift: 0.15),
        ExerciseRatio(exerciseName: "Barbell Curl",            ratioToBench: 0.40, ratioToSquat: 0.32, ratioToDeadlift: 0.27),
        ExerciseRatio(exerciseName: "Tricep Pushdown",         ratioToBench: 0.35, ratioToSquat: 0.28, ratioToDeadlift: 0.23),
        ExerciseRatio(exerciseName: "Lateral Raise",           ratioToBench: 0.12, ratioToSquat: 0.10, ratioToDeadlift: 0.08),
        ExerciseRatio(exerciseName: "Skull Crusher",           ratioToBench: 0.35, ratioToSquat: 0.28, ratioToDeadlift: 0.23),
        ExerciseRatio(exerciseName: "Hammer Curl",             ratioToBench: 0.25, ratioToSquat: 0.20, ratioToDeadlift: 0.17),
        ExerciseRatio(exerciseName: "Face Pull",               ratioToBench: 0.25, ratioToSquat: 0.20, ratioToDeadlift: 0.17),
    ]

    // MARK: - Estimate All Exercises From Known Maxes

    struct KnownMaxes {
        var benchPress: Double?  // 1RM in kg
        var squat: Double?       // 1RM in kg
        var deadlift: Double?    // 1RM in kg
    }

    /// Estimate 1RM for any exercise based on the user's known big 3 maxes.
    /// Uses the best available reference lift (prefers the one closest in movement pattern).
    static func estimate1RM(for exerciseName: String, from maxes: KnownMaxes) -> Double? {
        guard let ratio = exerciseRatios.first(where: { $0.exerciseName == exerciseName }) else {
            return nil
        }

        // Use the best available reference
        // Priority: most closely related lift
        var estimates: [Double] = []

        if let bench = maxes.benchPress, bench > 0 {
            estimates.append(bench * ratio.ratioToBench)
        }
        if let squat = maxes.squat, squat > 0 {
            estimates.append(squat * ratio.ratioToSquat)
        }
        if let deadlift = maxes.deadlift, deadlift > 0 {
            estimates.append(deadlift * ratio.ratioToDeadlift)
        }

        guard !estimates.isEmpty else { return nil }
        // Average available estimates
        return estimates.reduce(0, +) / Double(estimates.count)
    }

    /// Get prescribed working weight for an exercise based on known maxes and target programming.
    static func prescribeWeight(
        exerciseName: String,
        knownMaxes: KnownMaxes,
        targetReps: Int,
        targetRPE: Double? = nil
    ) -> Double? {
        guard let estimated1RM = estimate1RM(for: exerciseName, from: knownMaxes) else {
            return nil
        }

        if let rpe = targetRPE {
            return prescribedWeight(oneRepMax: estimated1RM, targetReps: targetReps, targetRPE: rpe)
        } else {
            return workingWeight(from: estimated1RM, targetReps: targetReps)
        }
    }

    // MARK: - 1RM Table Generation (for display in app)

    struct RepMaxRow: Identifiable {
        let id = UUID()
        let reps: Int
        let weight: Double
        let percentage: Double
    }

    /// Generate a full rep-max table from a known 1RM.
    static func repMaxTable(from oneRepMax: Double) -> [RepMaxRow] {
        (1...20).map { reps in
            let pct = percentageOf1RM(forReps: reps)
            let weight = roundToNearest(oneRepMax * pct, increment: 2.5)
            return RepMaxRow(reps: reps, weight: weight, percentage: pct * 100)
        }
    }

    /// Generate a rep-max table from a known weight × reps performance.
    static func repMaxTable(weight: Double, reps: Int) -> [RepMaxRow] {
        let estimated = estimatedMax(weight: weight, reps: reps)
        return repMaxTable(from: estimated)
    }

    // MARK: - Helpers

    static func roundToNearest(_ value: Double, increment: Double) -> Double {
        (value / increment).rounded() * increment
    }
}
