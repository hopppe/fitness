import Foundation
import SwiftData

@Model
final class UserProfile {
    var id: UUID
    var createdAt: Date
    var language: String // AppLanguage rawValue
    var experienceLevelRaw: String // ExperienceLevel rawValue
    var fitnessGoalRaw: String // FitnessGoal rawValue
    var equipmentTierRaw: String // EquipmentTier rawValue
    var customEquipmentRaw: [String] // Equipment rawValues for custom selection
    var trainingDaysPerWeek: Int
    var sessionDurationMinutes: Int
    var hasCompletedOnboarding: Bool
    var accentColorRaw: String // AccentColorOption rawValue (legacy)
    var themeRaw: String // AppTheme rawValue
    var prefersDarkMode: Bool

    // Known maxes (kg) — user-entered or estimated from logged workouts
    var benchPress1RM: Double?
    var squat1RM: Double?
    var deadlift1RM: Double?
    var bodyweightKg: Double?
    var usesMetric: Bool

    // Audio preferences
    var restTimerSoundEnabled: Bool

    // Notification preferences
    var notificationsEnabled: Bool
    var notificationTimeHour: Int
    var notificationTimeMinute: Int

    // Goal targets (kg) — optional user-set goals
    var goalBodyweightKg: Double?
    var goalBenchPress1RM: Double?
    var goalSquat1RM: Double?
    var goalDeadlift1RM: Double?

    // Relationships
    @Relationship(deleteRule: .cascade, inverse: \WorkoutPlan.user)
    var plans: [WorkoutPlan] = []

    @Relationship(deleteRule: .cascade, inverse: \WorkoutSession.user)
    var sessions: [WorkoutSession] = []

    @Relationship(deleteRule: .cascade, inverse: \WeighIn.user)
    var weighIns: [WeighIn] = []

    @Relationship(deleteRule: .cascade, inverse: \CardioSession.user)
    var cardioSessions: [CardioSession] = []

    @Relationship(deleteRule: .cascade, inverse: \ScheduledWorkout.user)
    var scheduledWorkouts: [ScheduledWorkout] = []

    init(
        language: AppLanguage = .english,
        experienceLevel: ExperienceLevel = .completeBeginner,
        fitnessGoal: FitnessGoal = .buildMuscle,
        equipmentTier: EquipmentTier = .fullGym,
        trainingDaysPerWeek: Int = 4,
        sessionDurationMinutes: Int = 60
    ) {
        self.id = UUID()
        self.createdAt = Date()
        self.language = language.rawValue
        self.experienceLevelRaw = experienceLevel.rawValue
        self.fitnessGoalRaw = fitnessGoal.rawValue
        self.equipmentTierRaw = equipmentTier.rawValue
        self.customEquipmentRaw = []
        self.trainingDaysPerWeek = trainingDaysPerWeek
        self.sessionDurationMinutes = sessionDurationMinutes
        self.hasCompletedOnboarding = false
        self.accentColorRaw = "green"
        self.themeRaw = "midnight"
        self.prefersDarkMode = true
        self.benchPress1RM = nil
        self.squat1RM = nil
        self.deadlift1RM = nil
        self.bodyweightKg = nil
        self.usesMetric = true
        self.restTimerSoundEnabled = true
        self.notificationsEnabled = false
        self.notificationTimeHour = 8
        self.notificationTimeMinute = 0
    }

    // MARK: - Computed Properties

    var experienceLevel: ExperienceLevel {
        get { ExperienceLevel(rawValue: experienceLevelRaw) ?? .completeBeginner }
        set { experienceLevelRaw = newValue.rawValue }
    }

    var fitnessGoal: FitnessGoal {
        get { FitnessGoal(rawValue: fitnessGoalRaw) ?? .buildMuscle }
        set { fitnessGoalRaw = newValue.rawValue }
    }

    var equipmentTier: EquipmentTier {
        get { EquipmentTier(rawValue: equipmentTierRaw) ?? .fullGym }
        set { equipmentTierRaw = newValue.rawValue }
    }

    var appLanguage: AppLanguage {
        get { AppLanguage(rawValue: language) ?? .english }
        set { language = newValue.rawValue }
    }

    var availableEquipment: Set<Equipment> {
        if customEquipmentRaw.isEmpty {
            return equipmentTier.availableEquipment
        }
        return Set(customEquipmentRaw.compactMap { Equipment(rawValue: $0) })
    }

    var activePlan: WorkoutPlan? {
        plans.first { $0.isActive }
    }

    var knownMaxes: StrengthEstimator.KnownMaxes {
        StrengthEstimator.KnownMaxes(
            benchPress: benchPress1RM,
            squat: squat1RM,
            deadlift: deadlift1RM
        )
    }

    var hasAnyMaxes: Bool {
        benchPress1RM != nil || squat1RM != nil || deadlift1RM != nil
    }

    var weightUnit: String {
        usesMetric ? "kg" : "lbs"
    }

    /// Convert kg to display weight respecting unit preference
    func displayWeight(_ kg: Double) -> Double {
        usesMetric ? kg : kg * 2.20462
    }

    /// Format a weight in kg to a display string with unit
    func formatWeight(_ kg: Double) -> String {
        let value = displayWeight(kg)
        return String(format: "%.1f %@", value, weightUnit)
    }

    /// Convert display-unit weight back to kg for storage
    func storeWeight(_ displayValue: Double) -> Double {
        usesMetric ? displayValue : displayValue / 2.20462
    }
}
