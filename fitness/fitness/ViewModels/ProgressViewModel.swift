import Foundation
import SwiftData
import SwiftUI

@Observable
final class ProgressViewModel {
    var selectedTimeRange: TimeRange = .month

    enum TimeRange: String, CaseIterable {
        case week = "1W"
        case month = "1M"
        case threeMonths = "3M"
        case sixMonths = "6M"
        case year = "1Y"

        var days: Int {
            switch self {
            case .week: return 7
            case .month: return 30
            case .threeMonths: return 90
            case .sixMonths: return 180
            case .year: return 365
            }
        }
    }

    // MARK: - Weight Tracking

    func addWeighIn(weightKg: Double, user: UserProfile, context: ModelContext) {
        let weighIn = WeighIn(weightKg: weightKg)
        weighIn.user = user
        context.insert(weighIn)
        try? context.save()
    }

    func recentWeighIns(user: UserProfile) -> [WeighIn] {
        user.weighIns
            .sorted { $0.date > $1.date }
    }

    func weighInsForRange(user: UserProfile, range: TimeRange) -> [WeighIn] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -range.days, to: Date()) ?? Date()
        return user.weighIns
            .filter { $0.date >= cutoff }
            .sorted { $0.date < $1.date }
    }

    // MARK: - Workout Stats

    func completedSessions(user: UserProfile) -> [WorkoutSession] {
        user.sessions
            .filter(\.isCompleted)
            .sorted { $0.startedAt > $1.startedAt }
    }

    func sessionsThisWeek(user: UserProfile) -> Int {
        let startOfWeek = Calendar.current.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        return user.sessions.filter { $0.isCompleted && $0.startedAt >= startOfWeek }.count
    }

    func totalWorkouts(user: UserProfile) -> Int {
        user.sessions.filter(\.isCompleted).count
    }

    func currentStreak(user: UserProfile) -> Int {
        let sessions = completedSessions(user: user)
        guard !sessions.isEmpty else { return 0 }

        var streak = 0
        var checkDate = Calendar.current.startOfDay(for: Date())

        for _ in 0..<365 {
            let hasWorkout = sessions.contains { session in
                Calendar.current.isDate(session.startedAt, inSameDayAs: checkDate)
            }
            if hasWorkout {
                streak += 1
            } else if streak > 0 {
                break
            }
            checkDate = Calendar.current.date(byAdding: .day, value: -1, to: checkDate)!
        }
        return streak
    }

    // MARK: - Estimated 1RM per Exercise

    struct ExerciseProgress: Identifiable {
        let id = UUID()
        let exerciseName: String
        let estimated1RM: Double
        let date: Date
    }

    func estimated1RMHistory(user: UserProfile, exerciseName: String) -> [ExerciseProgress] {
        user.sessions
            .filter(\.isCompleted)
            .sorted { $0.startedAt < $1.startedAt }
            .compactMap { session -> ExerciseProgress? in
                guard let log = session.exerciseLogs.first(where: { $0.exerciseName == exerciseName }),
                      let e1rm = log.estimated1RM, e1rm > 0 else { return nil }
                return ExerciseProgress(exerciseName: exerciseName, estimated1RM: e1rm, date: session.startedAt)
            }
    }

    func topExercisesByVolume(user: UserProfile, limit: Int = 5) -> [(name: String, volume: Double)] {
        var volumeByExercise: [String: Double] = [:]
        for session in user.sessions.filter(\.isCompleted) {
            for log in session.exerciseLogs {
                volumeByExercise[log.exerciseName, default: 0] += log.totalVolume
            }
        }
        return volumeByExercise
            .sorted { $0.value > $1.value }
            .prefix(limit)
            .map { (name: $0.key, volume: $0.value) }
    }

    // MARK: - Volume Over Time

    struct VolumeDataPoint: Identifiable {
        let id = UUID()
        let date: Date
        let volume: Double
    }

    func volumeOverTime(user: UserProfile, range: TimeRange) -> [VolumeDataPoint] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -range.days, to: Date()) ?? Date()
        return user.sessions
            .filter { $0.isCompleted && $0.startedAt >= cutoff }
            .sorted { $0.startedAt < $1.startedAt }
            .map { VolumeDataPoint(date: $0.startedAt, volume: $0.totalVolume) }
    }

    // MARK: - Cardio / VO2max

    func latestVO2Max(user: UserProfile) -> Double? {
        user.cardioSessions
            .sorted { $0.date > $1.date }
            .compactMap(\.estimatedVO2Max)
            .first
    }

    struct VO2MaxDataPoint: Identifiable {
        let id = UUID()
        let date: Date
        let vo2Max: Double
    }

    func vo2MaxHistory(user: UserProfile) -> [VO2MaxDataPoint] {
        user.cardioSessions
            .filter { $0.estimatedVO2Max != nil }
            .sorted { $0.date < $1.date }
            .map { VO2MaxDataPoint(date: $0.date, vo2Max: $0.estimatedVO2Max!) }
    }

    func recentCardioSessions(user: UserProfile) -> [CardioSession] {
        user.cardioSessions
            .sorted { $0.date > $1.date }
    }

    // MARK: - Weekly Volume by Muscle Group

    struct MuscleVolumeData: Identifiable {
        let id = UUID()
        let muscle: MuscleGroup
        let weeklySets: Int
    }

    func weeklyVolumeByMuscle(user: UserProfile) -> [MuscleVolumeData] {
        let startOfWeek = Calendar.current.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
        let thisWeekSessions = user.sessions.filter { $0.isCompleted && $0.startedAt >= startOfWeek }

        var setsByMuscle: [MuscleGroup: Int] = [:]
        for session in thisWeekSessions {
            for log in session.exerciseLogs.filter(\.isCompleted) {
                let completedSets = log.setLogs.filter(\.isCompleted).count
                if let def = ExerciseDatabase.shared.exercises.first(where: { $0.name == log.exerciseName }) {
                    for muscle in def.primaryMuscles {
                        setsByMuscle[muscle, default: 0] += completedSets
                    }
                }
            }
        }

        return setsByMuscle
            .map { MuscleVolumeData(muscle: $0.key, weeklySets: $0.value) }
            .sorted { $0.weeklySets > $1.weeklySets }
    }

    // MARK: - Per-Exercise Progress

    enum TrendDirection {
        case up, down, flat
    }

    func topExercises(user: UserProfile, limit: Int = 6) -> [(name: String, trend: TrendDirection)] {
        var latestByExercise: [String: [ExerciseProgress]] = [:]
        for session in user.sessions.filter(\.isCompleted).sorted(by: { $0.startedAt < $1.startedAt }) {
            for log in session.exerciseLogs {
                if let e1rm = log.estimated1RM, e1rm > 0 {
                    latestByExercise[log.exerciseName, default: []].append(
                        ExerciseProgress(exerciseName: log.exerciseName, estimated1RM: e1rm, date: session.startedAt)
                    )
                }
            }
        }

        return latestByExercise
            .sorted { ($0.value.last?.estimated1RM ?? 0) > ($1.value.last?.estimated1RM ?? 0) }
            .prefix(limit)
            .map { entry in
                let history = entry.value
                let trend: TrendDirection
                if history.count >= 2 {
                    let last = history[history.count - 1].estimated1RM
                    let prev = history[history.count - 2].estimated1RM
                    trend = last > prev ? .up : (last < prev ? .down : .flat)
                } else {
                    trend = .flat
                }
                return (name: entry.key, trend: trend)
            }
    }

    func exerciseHistory(user: UserProfile, name: String) -> [ExerciseProgress] {
        estimated1RMHistory(user: user, exerciseName: name)
    }

    // MARK: - Estimated 1RM Summary (Big 3)

    struct LiftMax: Identifiable {
        let id = UUID()
        let name: String
        let estimated1RM: Double
        let trend: Trend
    }

    enum Trend {
        case up, down, flat
    }

    func big3Maxes(user: UserProfile) -> [LiftMax] {
        let lifts = ["Barbell Bench Press", "Barbell Squat", "Barbell Deadlift"]
        return lifts.compactMap { name in
            let history = estimated1RMHistory(user: user, exerciseName: name)
            guard let latest = history.last else { return nil }
            let trend: Trend
            if history.count >= 2 {
                let prev = history[history.count - 2].estimated1RM
                trend = latest.estimated1RM > prev ? .up : (latest.estimated1RM < prev ? .down : .flat)
            } else {
                trend = .flat
            }
            return LiftMax(name: name, estimated1RM: latest.estimated1RM, trend: trend)
        }
    }
}
