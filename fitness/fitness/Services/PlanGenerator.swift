import Foundation
import SwiftData

struct PlanGenerator {

    let exerciseDB: ExerciseDatabase

    init(exerciseDB: ExerciseDatabase = .shared) {
        self.exerciseDB = exerciseDB
    }

    // MARK: - Main Entry Point

    func generatePlan(
        goal: FitnessGoal,
        experience: ExperienceLevel,
        equipment: EquipmentTier,
        daysPerWeek: Int,
        sessionMinutes: Int,
        context: ModelContext,
        knownMaxes: StrengthEstimator.KnownMaxes? = nil
    ) -> WorkoutPlan {
        let split = selectSplit(daysPerWeek: daysPerWeek, experience: experience)
        let periodization = selectPeriodization(experience: experience, goal: goal)
        let mesoLength = experience.mesocycleLengthWeeks

        let planName = "\(experience.displayName) \(goal.displayName) \(split.displayName)"

        let plan = WorkoutPlan(
            name: planName,
            goal: goal,
            experience: experience,
            equipment: equipment,
            split: split,
            periodization: periodization,
            daysPerWeek: daysPerWeek,
            mesocycleLengthWeeks: mesoLength,
            scienceNote: scienceNote(for: goal, experience: experience)
        )
        context.insert(plan)

        let availableEquipment = equipment.availableEquipment
        let dayConfigs = buildDayConfigs(split: split, daysPerWeek: daysPerWeek, periodization: periodization)

        for (index, config) in dayConfigs.enumerated() {
            let trainingDay = TrainingDay(dayIndex: index, label: config.label, focus: config.focus)
            trainingDay.plan = plan

            let exercises = selectExercises(
                for: config,
                goal: goal,
                experience: experience,
                equipment: availableEquipment,
                sessionMinutes: sessionMinutes
            )

            for (exIdx, exDef) in exercises.enumerated() {
                let sets = setsForExercise(
                    isCompound: exDef.movementPattern.isCompound,
                    experience: experience,
                    goal: goal
                )
                let repRange = repRangeForExercise(
                    focus: config.focus,
                    goal: goal,
                    isCompound: exDef.movementPattern.isCompound
                )
                let rest = restForExercise(goal: goal, isCompound: exDef.movementPattern.isCompound)
                let rpe = experience.usesRPE ? rpeTarget(goal: goal, weekInMeso: 1, totalWeeks: mesoLength) : nil

                let planned = PlannedExercise(
                    orderIndex: exIdx,
                    exerciseTemplateId: UUID(), // will be linked at seed time
                    exerciseName: exDef.name,
                    targetSets: sets,
                    targetRepMin: repRange.lowerBound,
                    targetRepMax: repRange.upperBound,
                    targetRPE: rpe,
                    restSeconds: rest
                )

                // Prescribe specific weight from known maxes
                if let maxes = knownMaxes {
                    let midReps = (repRange.lowerBound + repRange.upperBound) / 2
                    planned.prescribedWeight = StrengthEstimator.prescribeWeight(
                        exerciseName: exDef.name,
                        knownMaxes: maxes,
                        targetReps: midReps,
                        targetRPE: rpe
                    )
                }

                planned.trainingDay = trainingDay
                context.insert(planned)
            }

            context.insert(trainingDay)
        }

        try? context.save()
        return plan
    }

    // MARK: - Split Selection (ACSM / NSCA guidelines)

    func selectSplit(daysPerWeek: Int, experience: ExperienceLevel) -> SplitType {
        switch daysPerWeek {
        case 2...3:
            return .fullBody
        case 4:
            return experience == .completeBeginner ? .fullBody : .upperLower
        case 5:
            return .upperLower
        case 6...7:
            return experience == .advanced ? .pushPullLegs : .upperLower
        default:
            return .fullBody
        }
    }

    // MARK: - Periodization Selection (Harries 2015, Grgic 2017)

    func selectPeriodization(experience: ExperienceLevel, goal: FitnessGoal) -> PeriodizationModel {
        switch experience {
        case .completeBeginner, .someExperience:
            return .linear
        case .intermediate:
            return goal == .buildStrength ? .dailyUndulating : .linear
        case .advanced:
            return .dailyUndulating
        }
    }

    // MARK: - Day Configurations

    struct DayConfig {
        let label: TrainingDayLabel
        let focus: SessionFocus?
        let targetMuscles: [MuscleGroup]
    }

    func buildDayConfigs(split: SplitType, daysPerWeek: Int, periodization: PeriodizationModel) -> [DayConfig] {
        switch split {
        case .fullBody:
            return (0..<daysPerWeek).map { i in
                let labels: [TrainingDayLabel] = [.fullBodyA, .fullBodyB, .fullBodyC]
                let label = labels[i % labels.count]
                let focus: SessionFocus? = periodization == .dailyUndulating ?
                    [SessionFocus.strength, .hypertrophy, .power][i % 3] : nil
                return DayConfig(label: label, focus: focus, targetMuscles: MuscleGroup.allCases.filter(\.isLargeMuscle) + [.shoulders, .biceps, .triceps])
            }

        case .upperLower:
            return (0..<daysPerWeek).map { i in
                let isUpper = i % 2 == 0
                let label: TrainingDayLabel = isUpper ? (i < 2 ? .upperA : .upperB) : (i < 3 ? .lowerA : .lowerB)
                let muscles: [MuscleGroup] = isUpper ?
                    [.chest, .back, .shoulders, .biceps, .triceps] :
                    [.quads, .hamstrings, .glutes, .calves, .abs]
                return DayConfig(label: label, focus: nil, targetMuscles: muscles)
            }

        case .pushPullLegs:
            return (0..<daysPerWeek).map { i in
                let cycle = i % 3
                switch cycle {
                case 0: return DayConfig(label: .push, focus: nil, targetMuscles: [.chest, .shoulders, .triceps])
                case 1: return DayConfig(label: .pull, focus: nil, targetMuscles: [.back, .biceps, .forearms])
                default: return DayConfig(label: .legs, focus: nil, targetMuscles: [.quads, .hamstrings, .glutes, .calves])
                }
            }

        case .bodyPart:
            let configs: [(TrainingDayLabel, [MuscleGroup])] = [
                (.chestTriceps, [.chest, .triceps]),
                (.backBiceps, [.back, .biceps]),
                (.shoulders, [.shoulders, .traps]),
                (.legsGlutes, [.quads, .hamstrings, .glutes, .calves]),
            ]
            return (0..<daysPerWeek).map { i in
                let c = configs[i % configs.count]
                return DayConfig(label: c.0, focus: nil, targetMuscles: c.1)
            }
        }
    }

    // MARK: - Day Config from TrainingDay (for equipment adaptation)

    func dayConfig(for trainingDay: TrainingDay) -> DayConfig {
        let label = trainingDay.label
        let focus = trainingDay.focus

        let targetMuscles: [MuscleGroup]
        switch label {
        case .fullBodyA, .fullBodyB, .fullBodyC:
            targetMuscles = MuscleGroup.allCases.filter(\.isLargeMuscle) + [.shoulders, .biceps, .triceps]
        case .upperA, .upperB:
            targetMuscles = [.chest, .back, .shoulders, .biceps, .triceps]
        case .lowerA, .lowerB:
            targetMuscles = [.quads, .hamstrings, .glutes, .calves, .abs]
        case .push:
            targetMuscles = [.chest, .shoulders, .triceps]
        case .pull:
            targetMuscles = [.back, .biceps, .forearms]
        case .legs:
            targetMuscles = [.quads, .hamstrings, .glutes, .calves]
        case .chestTriceps:
            targetMuscles = [.chest, .triceps]
        case .backBiceps:
            targetMuscles = [.back, .biceps]
        case .shoulders:
            targetMuscles = [.shoulders, .traps]
        case .legsGlutes:
            targetMuscles = [.quads, .hamstrings, .glutes, .calves]
        }

        return DayConfig(label: label, focus: focus, targetMuscles: targetMuscles)
    }

    // MARK: - Exercise Selection (NSCA order rules)

    func selectExercises(
        for config: DayConfig,
        goal: FitnessGoal,
        experience: ExperienceLevel,
        equipment: Set<Equipment>,
        sessionMinutes: Int
    ) -> [ExerciseDefinition] {
        var selected: [ExerciseDefinition] = []
        let maxExercises = exerciseCount(sessionMinutes: sessionMinutes, experience: experience)

        // Determine movement patterns for this day's muscles
        let patterns = movementPatterns(for: config.targetMuscles)

        // Select one exercise per movement pattern
        for pattern in patterns {
            guard selected.count < maxExercises else { break }
            if let exercise = exerciseDB.bestExercise(for: pattern, equipment: equipment, experience: experience) {
                // Avoid duplicates
                if !selected.contains(where: { $0.name == exercise.name }) {
                    selected.append(exercise)
                }
            }
        }

        // Sort by NSCA rules: compounds first, large muscles first
        selected.sort { a, b in
            a.movementPattern.sortPriority < b.movementPattern.sortPriority
        }

        return selected
    }

    private func movementPatterns(for muscles: [MuscleGroup]) -> [MovementPattern] {
        var patterns: [MovementPattern] = []

        for muscle in muscles {
            switch muscle {
            case .chest: patterns.append(.horizontalPush)
            case .back: patterns.append(contentsOf: [.horizontalPull, .verticalPull])
            case .shoulders: patterns.append(.verticalPush)
            case .quads: patterns.append(.quadDominant)
            case .hamstrings, .glutes: patterns.append(.hipHinge)
            case .biceps, .triceps: patterns.append(.isolationArms)
            case .abs: patterns.append(.core)
            case .calves: patterns.append(.isolationLegs)
            case .forearms, .traps: break // covered by compounds
            }
        }

        // Remove duplicates while preserving order
        var seen = Set<MovementPattern>()
        return patterns.filter { seen.insert($0).inserted }
    }

    private func exerciseCount(sessionMinutes: Int, experience: ExperienceLevel) -> Int {
        let base: Int
        switch sessionMinutes {
        case ..<45: base = 4
        case 45..<60: base = 5
        case 60..<90: base = 6
        default: base = 8
        }
        return experience == .completeBeginner ? max(3, base - 1) : base
    }

    // MARK: - Programming Parameters (ACSM 2009, NSCA)

    func setsForExercise(isCompound: Bool, experience: ExperienceLevel, goal: FitnessGoal) -> Int {
        let base = isCompound ? 3 : 2
        let experienceBonus: Int
        switch experience {
        case .completeBeginner: experienceBonus = 0
        case .someExperience: experienceBonus = 1
        case .intermediate: experienceBonus = 1
        case .advanced: experienceBonus = 2
        }
        let goalBonus = (goal == .buildMuscle || goal == .buildStrength) ? 1 : 0
        return min(base + experienceBonus + goalBonus, 6)
    }

    func repRangeForExercise(focus: SessionFocus?, goal: FitnessGoal, isCompound: Bool) -> ClosedRange<Int> {
        if let focus = focus {
            return focus.repRange
        }
        return goal.primaryRepRange
    }

    func restForExercise(goal: FitnessGoal, isCompound: Bool) -> Int {
        let base = goal.defaultRestSeconds
        return isCompound ? base : max(45, base - 30)
    }

    func rpeTarget(goal: FitnessGoal, weekInMeso: Int, totalWeeks: Int) -> Double {
        // Ramp from RPE 7 to RPE 9 across mesocycle
        let startRPE = 7.0
        let endRPE: Double
        switch goal {
        case .buildStrength: endRPE = 9.5
        case .buildMuscle, .getLean: endRPE = 9.0
        case .loseWeight, .generalFitness: endRPE = 8.5
        }
        let progress = Double(weekInMeso - 1) / Double(max(1, totalWeeks - 1))
        return startRPE + (endRPE - startRPE) * progress
    }

    // MARK: - Science Notes

    func scienceNote(for goal: FitnessGoal, experience: ExperienceLevel) -> String {
        switch goal {
        case .buildMuscle:
            return "Hypertrophy programming based on Schoenfeld 2017 dose-response meta-analysis: 10-20 sets/muscle/week, 6-12 rep range at 67-85% 1RM, with volume ramping across the mesocycle (RP volume landmarks)."
        case .getLean:
            return "Body recomposition combines moderate hypertrophy training (6-12 reps) with metabolic conditioning. Research shows 'toning' is hypertrophy + low body fat (Schoenfeld 2010). Training preserves muscle while in a caloric deficit."
        case .buildStrength:
            return "Strength programming follows ACSM 2009 guidelines: 1-6 reps at ≥85% 1RM for advanced, compound-focused with 3-5 min rest. DUP periodization shows superior strength gains in trained individuals (Harries 2015)."
        case .loseWeight:
            return "Fat loss training maintains muscle mass during a deficit. Higher rep ranges (8-15) with shorter rest periods increase metabolic demand. Compound movements maximize caloric expenditure per exercise."
        case .generalFitness:
            return "Hybrid program combining compound strength (6-12 reps), conditioning circuits, and power work. Backed by Suchomel 2016 and Cormie 2011 for well-rounded fitness development."
        }
    }
}
