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
            .navigationTitle(viewModel.activeSession?.trainingDayLabel ?? "Workout")
            .navigationBarTitleDisplayMode(.inline)
            .liquidGlassToolbar()
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.completeWorkout(plan: plan, user: user, context: modelContext)
                    } label: {
                        Text("End")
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
                Text("\(Int(viewModel.totalProgress * 100))% Complete")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                if let session = viewModel.activeSession {
                    Text("Week \(session.weekNumber)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.horizontal)
    }

    private var restTimerCard: some View {
        VStack(spacing: 12) {
            Text("Rest")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("\(viewModel.restTimeRemaining)")
                .font(.system(size: 64, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(ThemeManager.shared.currentAccent)

            if #available(iOS 26.0, *) {
                Button("Skip") {
                    viewModel.skipRestTimer()
                }
                .buttonStyle(.glass)
            } else {
                Button("Skip") {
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
            Text("Up Next")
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
                    Button {
                        viewModel.jumpToExercise(exercise, context: modelContext)
                    } label: {
                        CollapsedExerciseRow(
                            exerciseLog: exercise,
                            glassNamespace: glassNamespace,
                            style: .upcoming
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        } else {
            ForEach(viewModel.upcomingExercises) { exercise in
                Button {
                    viewModel.jumpToExercise(exercise, context: modelContext)
                } label: {
                    CollapsedExerciseRow(
                        exerciseLog: exercise,
                        glassNamespace: glassNamespace,
                        style: .upcoming
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    @ViewBuilder
    private var completedSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Completed")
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
            Label("Complete Workout", systemImage: "checkmark.circle.fill")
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
