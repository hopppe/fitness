import Foundation
import SwiftData

@Model
final class WorkoutPlan {
    var id: UUID
    var name: String
    var createdAt: Date
    var isActive: Bool
    var fitnessGoalRaw: String
    var experienceLevelRaw: String
    var equipmentTierRaw: String
    var splitTypeRaw: String
    var periodizationRaw: String
    var daysPerWeek: Int
    var mesocycleLengthWeeks: Int
    var currentWeek: Int
    var currentDay: Int
    var scienceNote: String // "Why this works" explanation

    // Relationships
    var user: UserProfile?

    @Relationship(deleteRule: .cascade, inverse: \TrainingDay.plan)
    var trainingDays: [TrainingDay] = []

    init(
        name: String,
        goal: FitnessGoal,
        experience: ExperienceLevel,
        equipment: EquipmentTier,
        split: SplitType,
        periodization: PeriodizationModel,
        daysPerWeek: Int,
        mesocycleLengthWeeks: Int,
        scienceNote: String = ""
    ) {
        self.id = UUID()
        self.name = name
        self.createdAt = Date()
        self.isActive = true
        self.fitnessGoalRaw = goal.rawValue
        self.experienceLevelRaw = experience.rawValue
        self.equipmentTierRaw = equipment.rawValue
        self.splitTypeRaw = split.rawValue
        self.periodizationRaw = periodization.rawValue
        self.daysPerWeek = daysPerWeek
        self.mesocycleLengthWeeks = mesocycleLengthWeeks
        self.currentWeek = 1
        self.currentDay = 0
        self.scienceNote = scienceNote
    }

    // MARK: - Computed Properties

    var fitnessGoal: FitnessGoal {
        FitnessGoal(rawValue: fitnessGoalRaw) ?? .buildMuscle
    }

    var experienceLevel: ExperienceLevel {
        ExperienceLevel(rawValue: experienceLevelRaw) ?? .completeBeginner
    }

    var splitType: SplitType {
        SplitType(rawValue: splitTypeRaw) ?? .fullBody
    }

    var periodization: PeriodizationModel {
        PeriodizationModel(rawValue: periodizationRaw) ?? .linear
    }

    var isDeloadWeek: Bool {
        currentWeek > mesocycleLengthWeeks
    }

    var sortedTrainingDays: [TrainingDay] {
        trainingDays.sorted { $0.dayIndex < $1.dayIndex }
    }

    var todaysTrainingDay: TrainingDay? {
        let dayIndex = currentDay % trainingDays.count
        return sortedTrainingDays.indices.contains(dayIndex) ? sortedTrainingDays[dayIndex] : nil
    }

    func advanceDay() {
        currentDay += 1
        if currentDay >= daysPerWeek {
            currentDay = 0
            currentWeek += 1
            if currentWeek > mesocycleLengthWeeks + 1 { // +1 for deload
                currentWeek = 1
            }
        }
    }
}
