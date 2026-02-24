import SwiftUI
import SwiftData

struct ActiveWorkoutView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var viewModel: WorkoutViewModel
    let plan: WorkoutPlan
    let user: UserProfile
    @Namespace private var glassNamespace

    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    VStack(spacing: 16) {
                        // Workout progress
                        workoutProgressHeader

                        // Rest timer overlay with liquid glass
                        if viewModel.isResting {
                            restTimerCard
                        }

                        // Active exercise
                        if let activeExercise = viewModel.activeExerciseLog {
                            ActiveExerciseCard(
                                exerciseLog: activeExercise,
                                viewModel: viewModel,
                                modelContext: modelContext
                            )
                        }

                        // Upcoming exercises
                        if !viewModel.upcomingExercises.isEmpty {
                            upcomingSection
                        }

                        // Completed exercises
                        if !viewModel.completedExercises.isEmpty {
                            completedSection
                        }
                    }
                    .padding(.vertical)
                }

                // Floating complete button with glass effect
                VStack {
                    Spacer()
                    if viewModel.totalProgress >= 1.0 {
                        completeWorkoutButton
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .themeBackground()
            .navigationTitle(viewModel.activeSession?.trainingDayLabel ?? L("workout.title", defaultValue: "Workout"))
            .navigationBarTitleDisplayMode(.inline)
            .liquidGlassToolbar()
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.completeWorkout(plan: plan, user: user, context: modelContext)
                    } label: {
                        Text(L("workout.end", defaultValue: "End"))
                            .foregroundStyle(.red)
                    }
                }
            }
        }
        .overlay {
            if viewModel.showWorkoutComplete {
                VictoryExplosionView(session: viewModel.activeSession) {
                    viewModel.dismissWorkout()
                }
                .transition(.opacity)
            }
        }
        .alert(L("workout.deloadTitle", defaultValue: "Deload Suggested"), isPresented: $viewModel.showDeloadSuggestion) {
            Button(L("common.ok", defaultValue: "OK"), role: .cancel) {}
        } message: {
            Text(L("workout.deloadMessage", defaultValue: "You've been struggling on: \(viewModel.deloadExerciseNames.joined(separator: ", ")). Consider a deload week to recover and come back stronger."))
        }
        .sheet(isPresented: $viewModel.showExerciseInfo) {
            if let template = viewModel.activeExerciseTemplate {
                ExerciseInfoSheet(exercise: template)
            }
        }
    }

    // MARK: - Subviews

    private var workoutProgressHeader: some View {
        VStack(spacing: 8) {
            ProgressView(value: viewModel.totalProgress)
                .tint(ThemeManager.shared.currentAccent)

            HStack {
                Text("\(Int(viewModel.totalProgress * 100))% \(L("workout.complete", defaultValue: "Complete"))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                if !viewModel.exerciseCountText.isEmpty {
                    Text("\(L("workout.exercise", defaultValue: "Exercise")) \(viewModel.exerciseCountText)")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(ThemeManager.shared.currentAccent)
                }
                if let session = viewModel.activeSession {
                    Text("\(L("workout.week", defaultValue: "Week")) \(session.weekNumber)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.horizontal)
    }

    private var restTimerCard: some View {
        VStack(spacing: 12) {
            Text(L("workout.rest", defaultValue: "Rest"))
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("\(viewModel.restTimeRemaining)")
                .font(.system(size: 64, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(ThemeManager.shared.currentAccent)

            if #available(iOS 26.0, *) {
                Button(L("workout.skip", defaultValue: "Skip")) {
                    viewModel.skipRestTimer()
                }
                .buttonStyle(.glass)
            } else {
                Button(L("workout.skip", defaultValue: "Skip")) {
                    viewModel.skipRestTimer()
                }
                .font(.subheadline.weight(.medium))
                .tint(ThemeManager.shared.currentAccent)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background {
            if #available(iOS 26.0, *) {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.clear)
            } else {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
            }
        }
        .liquidGlassCard(
            tint: ThemeManager.shared.currentAccent.opacity(0.15),
            interactive: true,
            cornerRadius: 16
        )
        .padding(.horizontal)
    }

    @ViewBuilder
    private var upcomingSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(L("workout.upNext", defaultValue: "Up Next"))
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
                .padding(.horizontal)

            upcomingExercisesList
        }
    }
    
    @ViewBuilder
    private var upcomingExercisesList: some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: 12) {
                ForEach(viewModel.upcomingExercises) { exercise in
                    upcomingExerciseRow(exercise)
                }
                .onMove(perform: moveExercises)
            }
        } else {
            ForEach(viewModel.upcomingExercises) { exercise in
                upcomingExerciseRow(exercise)
            }
            .onMove(perform: moveExercises)
        }
    }

    private func upcomingExerciseRow(_ exercise: ExerciseLog) -> some View {
        Button {
            viewModel.jumpToExercise(exercise, context: modelContext)
        } label: {
            HStack(spacing: 8) {
                // Superset badge
                if exercise.supersetGroupId != nil {
                    Text(L("workout.ss", defaultValue: "SS"))
                        .font(.caption2.bold())
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .background(ThemeManager.shared.currentAccent.opacity(0.2))
                        .foregroundStyle(ThemeManager.shared.currentAccent)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                }

                CollapsedExerciseRow(
                    exerciseLog: exercise,
                    glassNamespace: glassNamespace,
                    style: .upcoming
                )
            }
        }
        .buttonStyle(.plain)
    }

    private func moveExercises(from source: IndexSet, to destination: Int) {
        var upcoming = viewModel.upcomingExercises
        upcoming.move(fromOffsets: source, toOffset: destination)
        for (i, log) in upcoming.enumerated() {
            // Offset past completed + active exercises
            log.orderIndex = (viewModel.completedExercises.count + 1) + i
        }
        try? modelContext.save()
    }

    @ViewBuilder
    private var completedSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(L("workout.completed", defaultValue: "Completed"))
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
                .padding(.horizontal)

            completedExercisesList
        }
    }
    
    @ViewBuilder
    private var completedExercisesList: some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: 12) {
                ForEach(viewModel.completedExercises) { exercise in
                    CollapsedExerciseRow(
                        exerciseLog: exercise,
                        glassNamespace: glassNamespace,
                        style: .completed
                    )
                }
            }
        } else {
            ForEach(viewModel.completedExercises) { exercise in
                CollapsedExerciseRow(
                    exerciseLog: exercise,
                    glassNamespace: glassNamespace,
                    style: .completed
                )
            }
        }
    }
    
    private var completeWorkoutButton: some View {
        Button {
            viewModel.completeWorkout(plan: plan, user: user, context: modelContext)
        } label: {
            Label(L("workout.completeWorkout", defaultValue: "Complete Workout"), systemImage: "checkmark.circle.fill")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .foregroundStyle(.white)
        }
        .background {
            if #available(iOS 26.0, *) {
                Capsule()
                    .fill(ThemeManager.shared.currentAccent.gradient)
            } else {
                Capsule()
                    .fill(ThemeManager.shared.currentAccent)
            }
        }
        .liquidGlassCard(
            tint: ThemeManager.shared.currentAccent.opacity(0.2),
            interactive: true,
            cornerRadius: 30
        )
        .padding(.horizontal, 24)
        .padding(.bottom, 8)
        .shadow(color: ThemeManager.shared.currentAccent.opacity(0.3), radius: 12, y: 6)
    }
}
