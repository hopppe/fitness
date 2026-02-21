import Foundation
import SwiftData

struct ProgressionEngine {

    // MARK: - Double Progression (primary method)
    // Hit top of rep range on all sets → increase weight
    // Hit bottom on all sets → keep weight, aim for more reps
    // Miss bottom 2+ sets → flag for deload

    struct ProgressionAdvice {
        let weightChange: Double // positive = increase, negative = decrease, 0 = maintain
        let message: String
        let shouldDeload: Bool
    }

    /// Analyze completed sets for an exercise and recommend next session's weight
    static func analyzeProgression(
        setLogs: [SetLog],
        currentWeight: Double,
        targetRepMin: Int,
        targetRepMax: Int,
        isCompound: Bool
    ) -> ProgressionAdvice {
        let completedSets = setLogs.filter(\.isCompleted)
        guard !completedSets.isEmpty else {
            return ProgressionAdvice(weightChange: 0, message: "No data yet", shouldDeload: false)
        }

        let allHitTop = completedSets.allSatisfy { $0.repsCompleted >= targetRepMax }
        let allHitBottom = completedSets.allSatisfy { $0.repsCompleted >= targetRepMin }
        let missedBottom = completedSets.filter { $0.repsCompleted < targetRepMin }.count

        if allHitTop {
            let increment = isCompound ? 2.5 : 1.25 // kg
            return ProgressionAdvice(
                weightChange: increment,
                message: "Great work! Increase weight by \(increment)kg next session.",
                shouldDeload: false
            )
        }

        if allHitBottom {
            return ProgressionAdvice(
                weightChange: 0,
                message: "Good progress. Keep this weight and aim for more reps.",
                shouldDeload: false
            )
        }

        if missedBottom >= 2 {
            return ProgressionAdvice(
                weightChange: 0,
                message: "Struggled on \(missedBottom) sets. Consider a deload if this continues.",
                shouldDeload: false // only flag after 2-3 consecutive sessions
            )
        }

        return ProgressionAdvice(
            weightChange: 0,
            message: "Keep pushing. You're close to the target range.",
            shouldDeload: false
        )
    }

    // MARK: - Deload Detection

    /// Check if user needs a deload based on recent sessions
    static func shouldDeload(recentSessions: [WorkoutSession], exerciseName: String) -> Bool {
        // Look at last 3 sessions for this exercise
        let relevantLogs = recentSessions
            .flatMap(\.exerciseLogs)
            .filter { $0.exerciseName == exerciseName }
            .suffix(3)

        guard relevantLogs.count >= 2 else { return false }

        // If missed bottom of rep range in 2+ of the last 3 sessions
        let sessionsWithMissedReps = relevantLogs.filter { log in
            let missed = log.sortedSetLogs.filter { $0.missedBottomOfRange }.count
            return missed >= 2
        }.count

        return sessionsWithMissedReps >= 2
    }

    // MARK: - Deload Protocol

    struct DeloadParameters {
        let volumeMultiplier: Double // 0.4-0.6 (reduce 40-60%)
        let intensityMultiplier: Double // maintain or slight reduce
        let durationWeeks: Int
    }

    static func deloadProtocol(experience: ExperienceLevel) -> DeloadParameters {
        switch experience {
        case .completeBeginner, .someExperience:
            return DeloadParameters(volumeMultiplier: 0.5, intensityMultiplier: 1.0, durationWeeks: 1)
        case .intermediate:
            return DeloadParameters(volumeMultiplier: 0.5, intensityMultiplier: 0.95, durationWeeks: 1)
        case .advanced:
            return DeloadParameters(volumeMultiplier: 0.6, intensityMultiplier: 0.90, durationWeeks: 1)
        }
    }

    // MARK: - Volume Progression Across Mesocycle (RP Landmarks)

    /// Calculate target weekly sets for a muscle group at a given week in the mesocycle
    static func weeklyVolume(
        for muscle: MuscleGroup,
        weekInMeso: Int,
        totalWeeks: Int,
        isDeload: Bool
    ) -> Int {
        if isDeload {
            return muscle.maintenanceVolume
        }

        let mev = Double(muscle.minEffectiveVolume)
        let mrv = Double(muscle.maxRecoverableVolume)
        let progress = Double(weekInMeso - 1) / Double(max(1, totalWeeks - 1))

        // Don't go all the way to MRV — cap at ~90% to avoid overreaching
        let target = mev + (mrv - mev) * progress * 0.85
        return Int(target.rounded())
    }

    // MARK: - Estimated 1RM (average of Epley, Brzycki, Mayhew)

    static func estimated1RM(weight: Double, reps: Int) -> Double {
        StrengthEstimator.estimatedMax(weight: weight, reps: reps)
    }

    /// Update a user's stored 1RM for a big 3 lift if the new estimate is higher.
    static func updateStoredMax(user: UserProfile, exerciseName: String, weight: Double, reps: Int) {
        let estimated = estimated1RM(weight: weight, reps: reps)
        guard estimated > 0 else { return }

        switch exerciseName {
        case "Barbell Bench Press":
            if estimated > (user.benchPress1RM ?? 0) { user.benchPress1RM = estimated }
        case "Barbell Squat":
            if estimated > (user.squat1RM ?? 0) { user.squat1RM = estimated }
        case "Barbell Deadlift":
            if estimated > (user.deadlift1RM ?? 0) { user.deadlift1RM = estimated }
        default:
            break
        }
    }

    // MARK: - APRE Protocol (Li et al. 2025 — strongest evidence for strength)

    static func apreAdjustment(repsAchieved: Int, currentWeight: Double) -> Double {
        switch repsAchieved {
        case 0...2: return currentWeight - 5.0
        case 3...4: return currentWeight - 2.5
        case 5...7: return currentWeight
        case 8...12: return currentWeight + 2.5
        default: return currentWeight + 5.0
        }
    }

    // MARK: - RPE-Based Load Adjustment (Zourdos/Helms)

    static func rpeAdjustment(targetRPE: Double, actualRPE: Double, currentWeight: Double) -> Double {
        let diff = actualRPE - targetRPE
        if abs(diff) < 0.5 { return currentWeight } // close enough

        let adjustmentPercent: Double
        if diff > 0 {
            // Too hard — reduce
            adjustmentPercent = -0.025 * diff
        } else {
            // Too easy — increase
            adjustmentPercent = -0.025 * diff
        }

        return currentWeight * (1.0 + adjustmentPercent)
    }
}
