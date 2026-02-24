import Foundation
import SwiftData
import SwiftUI
import AudioToolbox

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
    var showDeloadSuggestion: Bool = false
    var deloadExerciseNames: [String] = []
    var previousPerformance: (weight: Double, reps: Int)? = nil
    var swapExerciseLog: ExerciseLog? = nil

    /// Whether the current active set is an AMRAP set
    var isCurrentSetAMRAP: Bool {
        activeSetLog?.setType == .amrap
    }

    /// Whether the current exercise uses dumbbells
    var isCurrentExerciseDumbbell: Bool {
        activeExerciseTemplate?.requiredEquipment.contains(.dumbbells) == true
    }

    /// Whether the current active set is a warmup set
    var isCurrentSetWarmup: Bool {
        activeSetLog?.setType == .warmup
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
                targetRepMax: exercise.targetRepMax,
                restSeconds: exercise.restSeconds,
                supersetGroupId: exercise.supersetGroupId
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

        // Sync rest timer sound preference
        let userDescriptor = FetchDescriptor<UserProfile>()
        if let user = try? context.fetch(userDescriptor).first {
            restTimerSoundEnabled = user.restTimerSoundEnabled
        }

        // Pre-fill weight from last session if available
        prefillWeightAndReps(context: context)

        // Create warmup sets for compound exercises
        for exercise in trainingDay.sortedExercises {
            let exDef = ExerciseDatabase.shared.exercises.first { $0.name == exercise.exerciseName }
            if let exDef, exDef.movementPattern.isCompound,
               let log = session.exerciseLogs.first(where: { $0.exerciseName == exercise.exerciseName }) {
                createWarmupSets(for: log, isDumbbell: exDef.requiredEquipment.contains(.dumbbells), context: context)
            }
        }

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

        // Create warmup sets for compound exercises
        for exDef in exercises where exDef.movementPattern.isCompound {
            if let log = session.exerciseLogs.first(where: { $0.exerciseName == exDef.name }) {
                createWarmupSets(for: log, isDumbbell: exDef.requiredEquipment.contains(.dumbbells), context: context)
            }
        }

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
            let wasWarmup = setLog.setType == .warmup
            activeSetIndex += 1

            // Pre-fill reps and weight for the next set
            if let nextSet = activeSetLog {
                if nextSet.setType == .amrap {
                    currentReps = 0 // User enters actual reps on AMRAP
                } else if nextSet.setType == .warmup {
                    currentReps = nextSet.targetRepMin
                    currentWeight = nextSet.weight
                } else {
                    currentReps = exerciseLog.targetRepMin
                    // Transitioning from warmup to working: restore working weight
                    if wasWarmup {
                        let workingSets = exerciseLog.sortedSetLogs.filter { $0.setType == .working || $0.setType == .amrap }
                        if let firstWorking = workingSets.first, firstWorking.weight > 0 {
                            currentWeight = firstWorking.weight
                        }
                    }
                }
            }

            // Superset: advance to partner exercise instead of resting
            if let groupId = exerciseLog.supersetGroupId,
               let partner = supersetPartner(for: exerciseLog, groupId: groupId) {
                jumpToExercise(partner, context: context)
            } else {
                let restTime = wasWarmup ? WarmupProtocol.warmupRestSeconds : activeExerciseRestTime
                startRestTimer(seconds: restTime)
            }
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

        // Check if any exercises need a deload
        let recentSessions = user.sessions
            .filter(\.isCompleted)
            .sorted { $0.startedAt > $1.startedAt }
        let exerciseNames = session.exerciseLogs.map(\.exerciseName)
        deloadExerciseNames = exerciseNames.filter { name in
            ProgressionEngine.shouldDeload(recentSessions: Array(recentSessions.prefix(10)), exerciseName: name)
        }
        if !deloadExerciseNames.isEmpty {
            showDeloadSuggestion = true
        }
    }

    func dismissWorkout() {
        showWorkoutComplete = false
        activeSession = nil
    }

    // MARK: - Rest Timer

    private var activeExerciseRestTime: Int {
        activeExerciseLog?.restSeconds ?? 90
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

    var restTimerSoundEnabled: Bool = true

    func stopRestTimer() {
        let wasResting = isResting && restTimeRemaining == 0
        restTimer?.invalidate()
        restTimer = nil
        isResting = false
        restTimeRemaining = 0

        // Play audio cue when timer naturally completes
        if wasResting && restTimerSoundEnabled {
            AudioServicesPlaySystemSound(1007)
        }
    }

    // MARK: - Exercise Counter

    var exerciseCountText: String {
        guard let session = activeSession else { return "" }
        let total = session.exerciseLogs.count
        let currentNum = activeExerciseIndex + 1
        return "\(currentNum) of \(total)"
    }

    func loadPreviousPerformance(context: ModelContext) {
        guard let exerciseLog = activeExerciseLog else {
            previousPerformance = nil
            return
        }
        let name = exerciseLog.exerciseName
        let descriptor = FetchDescriptor<WorkoutSession>(
            predicate: #Predicate { $0.isCompleted },
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)]
        )
        if let sessions = try? context.fetch(descriptor) {
            for session in sessions.prefix(10) {
                if let prevLog = session.exerciseLogs.first(where: { $0.exerciseName == name }),
                   let bestSet = prevLog.bestSet {
                    previousPerformance = (weight: bestSet.weight, reps: bestSet.repsCompleted)
                    return
                }
            }
        }
        previousPerformance = nil
    }

    // MARK: - Helpers

    private func supersetPartner(for current: ExerciseLog, groupId: UUID) -> ExerciseLog? {
        guard let session = activeSession else { return nil }
        let partners = session.sortedExerciseLogs.filter {
            $0.supersetGroupId == groupId && $0.id != current.id && !$0.isCompleted && !$0.isSkipped
        }
        // Find the next partner that still has incomplete sets
        return partners.first { log in
            log.sortedSetLogs.contains { !$0.isCompleted }
        }
    }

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

        // Load previous performance for "last time" display
        loadPreviousPerformance(context: context)

        // Pre-fill warmup set weight and reps directly
        if isCurrentSetWarmup, let warmupSet = activeSetLog {
            currentReps = warmupSet.targetRepMin
            currentWeight = warmupSet.weight
            return
        }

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
                    updateWarmupWeights()
                    return
                }
            }
        }

        // 2. Fall back to estimated weight from user's known maxes
        let userDescriptor = FetchDescriptor<UserProfile>()
        if let user = try? context.fetch(userDescriptor).first, user.hasAnyMaxes {
            let targetReps = (exerciseLog.targetRepMin + exerciseLog.targetRepMax) / 2
            if var prescribed = StrengthEstimator.prescribeWeight(
                exerciseName: name,
                knownMaxes: user.knownMaxes,
                targetReps: targetReps
            ) {
                // Dumbbell exercises: halve weight (StrengthEstimator returns total)
                if isCurrentExerciseDumbbell {
                    prescribed = (prescribed / 2.0 / 2.5).rounded() * 2.5
                }
                currentWeight = prescribed
                updateWarmupWeights()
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

    // MARK: - Warmup Sets

    func createWarmupSets(for exerciseLog: ExerciseLog, isDumbbell: Bool, context: ModelContext) {
        // Determine working weight from first working set
        let workingSets = exerciseLog.sortedSetLogs.filter { $0.setType == .working || $0.setType == .amrap }
        let workingWeight = workingSets.first?.weight ?? currentWeight
        guard workingWeight > 0 else { return }

        let warmups = WarmupProtocol.warmupSets(workingWeight: workingWeight, isDumbbell: isDumbbell)
        guard !warmups.isEmpty else { return }

        for (i, warmup) in warmups.enumerated() {
            let setLog = SetLog(
                setNumber: -(warmups.count - i), // negative so they sort before working sets
                weight: warmup.weight,
                targetRepMin: warmup.reps,
                targetRepMax: warmup.reps,
                setType: .warmup
            )
            setLog.exerciseLog = exerciseLog
            context.insert(setLog)
        }
    }

    private func updateWarmupWeights() {
        guard let exerciseLog = activeExerciseLog else { return }
        let isDumbbell = isCurrentExerciseDumbbell
        let warmupSets = exerciseLog.sortedSetLogs.filter { $0.setType == .warmup && !$0.isCompleted }
        guard !warmupSets.isEmpty else { return }

        let warmups = WarmupProtocol.warmupSets(workingWeight: currentWeight, isDumbbell: isDumbbell)
        for (i, setLog) in warmupSets.enumerated() where i < warmups.count {
            setLog.weight = warmups[i].weight
        }
    }
}
