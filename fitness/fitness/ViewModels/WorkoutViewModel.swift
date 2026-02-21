import Foundation
import SwiftData
import SwiftUI

@Observable
final class WorkoutViewModel {
    var activeSession: WorkoutSession?
    var activeExerciseIndex: Int = 0
    var activeSetIndex: Int = 0
    var isResting: Bool = false
    var restTimeRemaining: Int = 0
    var currentWeight: Double = 0
    var currentReps: Int = 0
    var currentRPE: Double? = nil
    var showExerciseInfo: Bool = false
    var showSkipConfirmation: Bool = false
    var activeExerciseTemplate: ExerciseDefinition? = nil
    var showSetComplete: Bool = false
    var showExerciseComplete: Bool = false
    var showWorkoutComplete: Bool = false
    var showEquipmentPicker: Bool = false

    /// Whether the current active set is an AMRAP set
    var isCurrentSetAMRAP: Bool {
        activeSetLog?.setType == .amrap
    }

    private var restTimer: Timer?

    var isWorkoutActive: Bool {
        activeSession != nil && !(activeSession?.isCompleted ?? true)
    }

    var activeExerciseLog: ExerciseLog? {
        guard let session = activeSession else { return nil }
        let sorted = session.sortedExerciseLogs
        guard activeExerciseIndex < sorted.count else { return nil }
        return sorted[activeExerciseIndex]
    }

    var activeSetLog: SetLog? {
        guard let exercise = activeExerciseLog else { return nil }
        let sorted = exercise.sortedSetLogs
        guard activeSetIndex < sorted.count else { return nil }
        return sorted[activeSetIndex]
    }

    var completedExercises: [ExerciseLog] {
        activeSession?.sortedExerciseLogs.filter(\.isCompleted) ?? []
    }

    var upcomingExercises: [ExerciseLog] {
        guard let session = activeSession else { return [] }
        let activeId = activeExerciseLog?.id
        return session.sortedExerciseLogs.filter { log in
            log.id != activeId && !log.isCompleted && !log.isSkipped
        }
    }

    var totalProgress: Double {
        guard let session = activeSession else { return 0 }
        let total = session.exerciseLogs.count
        guard total > 0 else { return 0 }
        let completed = session.exerciseLogs.filter { $0.isCompleted || $0.isSkipped }.count
        return Double(completed) / Double(total)
    }

    // MARK: - Workout Lifecycle

    func startWorkout(from trainingDay: TrainingDay, plan: WorkoutPlan, context: ModelContext) {
        let session = WorkoutSession(
            trainingDayLabel: trainingDay.label.displayName,
            planName: plan.name,
            weekNumber: plan.currentWeek
        )
        context.insert(session)

        for exercise in trainingDay.sortedExercises {
            let log = ExerciseLog(
                orderIndex: exercise.orderIndex,
                exerciseTemplateId: exercise.exerciseTemplateId,
                exerciseName: exercise.exerciseName,
                targetSets: exercise.targetSets,
                targetRepMin: exercise.targetRepMin,
                targetRepMax: exercise.targetRepMax
            )
            log.session = session
            context.insert(log)

            for setNum in 1...exercise.targetSets {
                let isLastSet = setNum == exercise.targetSets && exercise.lastSetIsAMRAP
                let setLog = SetLog(
                    setNumber: setNum,
                    targetRepMin: isLastSet ? 1 : exercise.targetRepMin,
                    targetRepMax: isLastSet ? 99 : exercise.targetRepMax,
                    setType: isLastSet ? .amrap : .working
                )
                // Pre-fill prescribed weight if available
                if let prescribed = exercise.prescribedWeight {
                    setLog.weight = prescribed
                }
                setLog.exerciseLog = log
                context.insert(setLog)
            }
        }

        activeSession = session
        activeExerciseIndex = 0
        activeSetIndex = 0

        // Pre-fill weight from last session if available
        prefillWeightAndReps(context: context)

        try? context.save()
    }

    func startAdaptedWorkout(
        from trainingDay: TrainingDay,
        plan: WorkoutPlan,
        equipment: EquipmentTier,
        context: ModelContext
    ) {
        let generator = PlanGenerator()
        let config = generator.dayConfig(for: trainingDay)
        let goal = plan.fitnessGoal
        let experience = plan.experienceLevel

        let exercises = generator.selectExercises(
            for: config,
            goal: goal,
            experience: experience,
            equipment: equipment.availableEquipment,
            sessionMinutes: 60
        )

        let session = WorkoutSession(
            trainingDayLabel: trainingDay.label.displayName + " (Adapted)",
            planName: plan.name,
            weekNumber: plan.currentWeek
        )
        context.insert(session)

        for (exIdx, exDef) in exercises.enumerated() {
            let sets = generator.setsForExercise(
                isCompound: exDef.movementPattern.isCompound,
                experience: experience,
                goal: goal
            )
            let repRange = generator.repRangeForExercise(
                focus: config.focus,
                goal: goal,
                isCompound: exDef.movementPattern.isCompound
            )
            let log = ExerciseLog(
                orderIndex: exIdx,
                exerciseTemplateId: UUID(),
                exerciseName: exDef.name,
                targetSets: sets,
                targetRepMin: repRange.lowerBound,
                targetRepMax: repRange.upperBound
            )
            log.session = session
            context.insert(log)

            for setNum in 1...sets {
                let setLog = SetLog(
                    setNumber: setNum,
                    targetRepMin: repRange.lowerBound,
                    targetRepMax: repRange.upperBound
                )
                setLog.exerciseLog = log
                context.insert(setLog)
            }
        }

        activeSession = session
        activeExerciseIndex = 0
        activeSetIndex = 0
        prefillWeightAndReps(context: context)
        try? context.save()
    }

    func completeSet(context: ModelContext) {
        guard let setLog = activeSetLog else { return }

        setLog.complete(weight: currentWeight, reps: currentReps, rpe: currentRPE)
        showSetComplete = true

        // Auto-update user's stored 1RM for big 3 lifts
        if let exerciseLog = activeExerciseLog {
            let userDescriptor = FetchDescriptor<UserProfile>()
            if let user = try? context.fetch(userDescriptor).first {
                ProgressionEngine.updateStoredMax(
                    user: user,
                    exerciseName: exerciseLog.exerciseName,
                    weight: currentWeight,
                    reps: currentReps
                )
            }
        }

        try? context.save()

        // Check if exercise is done
        guard let exerciseLog = activeExerciseLog else { return }
        let allDone = exerciseLog.sortedSetLogs.allSatisfy(\.isCompleted)

        if allDone {
            exerciseLog.isCompleted = true
            showExerciseComplete = true
            advanceToNextExercise(context: context)
        } else {
            activeSetIndex += 1
            // Pre-fill reps for the next set (keep same weight)
            if let nextSet = activeSetLog {
                if nextSet.setType == .amrap {
                    currentReps = 0 // User enters actual reps on AMRAP
                } else {
                    currentReps = exerciseLog.targetRepMin
                }
            }
            startRestTimer(seconds: activeExerciseRestTime)
        }
    }

    func jumpToExercise(_ exerciseLog: ExerciseLog, context: ModelContext) {
        guard let session = activeSession else { return }
        let sorted = session.sortedExerciseLogs
        guard let index = sorted.firstIndex(where: { $0.id == exerciseLog.id }) else { return }
        activeExerciseIndex = index
        activeSetIndex = 0
        stopRestTimer()
        prefillWeightAndReps(context: context)
    }

    func skipExercise(context: ModelContext) {
        guard let exerciseLog = activeExerciseLog else { return }
        exerciseLog.isSkipped = true
        advanceToNextExercise(context: context)
        try? context.save()
    }

    func addSet(context: ModelContext) {
        guard let exerciseLog = activeExerciseLog else { return }
        let newSetNumber = exerciseLog.setLogs.count + 1
        let setLog = SetLog(
            setNumber: newSetNumber,
            targetRepMin: exerciseLog.targetRepMin,
            targetRepMax: exerciseLog.targetRepMax
        )
        setLog.exerciseLog = exerciseLog
        exerciseLog.targetSets += 1
        context.insert(setLog)
        try? context.save()
    }

    func completeWorkout(plan: WorkoutPlan, user: UserProfile, context: ModelContext) {
        guard let session = activeSession else { return }
        session.complete()
        session.user = user
        plan.advanceDay()
        stopRestTimer()
        showWorkoutComplete = true
        try? context.save()
    }

    func dismissWorkout() {
        showWorkoutComplete = false
        activeSession = nil
    }

    // MARK: - Rest Timer

    private var activeExerciseRestTime: Int {
        90 // default; ideally read from planned exercise
    }

    func startRestTimer(seconds: Int) {
        restTimeRemaining = seconds
        isResting = true
        restTimer?.invalidate()
        restTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self else { return }
            if self.restTimeRemaining > 0 {
                self.restTimeRemaining -= 1
            } else {
                self.stopRestTimer()
            }
        }
    }

    func skipRestTimer() {
        stopRestTimer()
    }

    func stopRestTimer() {
        restTimer?.invalidate()
        restTimer = nil
        isResting = false
        restTimeRemaining = 0
    }

    // MARK: - Helpers

    private func advanceToNextExercise(context: ModelContext) {
        guard let session = activeSession else { return }
        let sorted = session.sortedExerciseLogs
        let nextIndex = sorted.firstIndex(where: { !$0.isCompleted && !$0.isSkipped })

        if let next = nextIndex {
            activeExerciseIndex = next
            activeSetIndex = 0
            prefillWeightAndReps(context: context)
        } else {
            // All exercises done — auto-complete if desired
        }

        stopRestTimer()
    }

    private func prefillWeightAndReps(context: ModelContext) {
        guard let exerciseLog = activeExerciseLog else { return }

        let name = exerciseLog.exerciseName

        // Look up exercise template for info sheet
        activeExerciseTemplate = ExerciseDatabase.shared.exercises.first { $0.name == name }

        // Pre-fill target reps (use mid-range for working sets, 0 for AMRAP so user enters actual)
        if isCurrentSetAMRAP {
            currentReps = 0
        } else {
            currentReps = exerciseLog.targetRepMin
        }

        // 1. Try last completed session with this exercise
        let descriptor = FetchDescriptor<WorkoutSession>(
            predicate: #Predicate { $0.isCompleted },
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)]
        )

        if let sessions = try? context.fetch(descriptor) {
            for session in sessions.prefix(5) {
                if let prevLog = session.exerciseLogs.first(where: { $0.exerciseName == name }),
                   let lastSet = prevLog.sortedSetLogs.last(where: \.isCompleted) {
                    currentWeight = lastSet.weight

                    // Apply progression: if they hit top of range last time, bump weight
                    let completedSets = prevLog.sortedSetLogs.filter(\.isCompleted)
                    let allHitTop = completedSets.allSatisfy(\.hitTopOfRange)
                    if allHitTop && !completedSets.isEmpty {
                        let isCompound = activeExerciseTemplate?.movementPattern.isCompound ?? true
                        currentWeight += isCompound ? 2.5 : 1.25
                    }
                    return
                }
            }
        }

        // 2. Fall back to estimated weight from user's known maxes
        let userDescriptor = FetchDescriptor<UserProfile>()
        if let user = try? context.fetch(userDescriptor).first, user.hasAnyMaxes {
            let targetReps = (exerciseLog.targetRepMin + exerciseLog.targetRepMax) / 2
            if let prescribed = StrengthEstimator.prescribeWeight(
                exerciseName: name,
                knownMaxes: user.knownMaxes,
                targetReps: targetReps
            ) {
                currentWeight = prescribed
                return
            }
        }

        // 3. Check if prescribed weight was set on the planned exercise
        if let setLog = activeSetLog, setLog.weight > 0 {
            currentWeight = setLog.weight
            return
        }

        currentWeight = 0
    }
}
