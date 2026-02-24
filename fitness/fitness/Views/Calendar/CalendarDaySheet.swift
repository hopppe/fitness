import SwiftUI
import SwiftData

struct CalendarDaySheet: View {
    let date: Date
    let user: UserProfile
    @Bindable var viewModel: CalendarViewModel
    @Bindable var workoutViewModel: WorkoutViewModel
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    private var scheduled: ScheduledWorkout? {
        viewModel.scheduledWorkout(on: date, user: user)
    }

    private var sessionsOnDate: [WorkoutSession] {
        user.sessions.filter { $0.isCompleted && Calendar.current.isDate($0.startedAt, inSameDayAs: date) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Date header
                    Text(date.formatted(date: .complete, time: .omitted))
                        .font(.headline)

                    // Completed sessions on this day
                    if !sessionsOnDate.isEmpty {
                        completedSessionsView
                    }

                    if let workout = scheduled {
                        scheduledWorkoutView(workout)
                    } else if sessionsOnDate.isEmpty {
                        assignWorkoutView
                    }
                }
                .padding()
            }
            .padding()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L("common.done", defaultValue: "Done")) { dismiss() }
                }
            }
        }
    }

    // MARK: - Scheduled Workout

    private func scheduledWorkoutView(_ workout: ScheduledWorkout) -> some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(workout.dayLabel)
                        .font(.title2.bold())
                    if let day = workout.trainingDay {
                        Text("\(day.exercises.count) \(L("common.exercises", defaultValue: "exercises"))")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()

                if workout.isCompleted {
                    Label(L("workout.completed", defaultValue: "Completed"), systemImage: "checkmark.circle.fill")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.green)
                }
            }
            .padding(16)
            .liquidGlassCard(tint: ThemeManager.shared.currentAccent.opacity(0.1), cornerRadius: 12)

            if Calendar.current.isDateInToday(date), !workout.isCompleted,
               let day = workout.trainingDay, let plan = user.activePlan {
                Button {
                    workoutViewModel.startWorkout(from: day, plan: plan, context: modelContext)
                    dismiss()
                } label: {
                    Label(L("calendar.startWorkout", defaultValue: "Start Workout"), systemImage: "play.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(ThemeManager.shared.currentAccent)
            }

            Button(role: .destructive) {
                viewModel.removeScheduledWorkout(workout, context: modelContext)
                dismiss()
            } label: {
                Label(L("calendar.removeFromSchedule", defaultValue: "Remove from Schedule"), systemImage: "trash")
                    .font(.subheadline)
            }
        }
    }

    // MARK: - Completed Sessions

    private var completedSessionsView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(L("workout.completed", defaultValue: "COMPLETED"))
                .sectionHeaderStyle()

            ForEach(sessionsOnDate, id: \.id) { session in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(session.trainingDayLabel)
                            .font(.subheadline.weight(.medium))
                        Text(session.formattedDuration)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                }
                .padding(12)
                .liquidGlassCard(tint: Color.green.opacity(0.08), cornerRadius: 10)
            }
        }
    }

    // MARK: - Assign Workout

    private var assignWorkoutView: some View {
        VStack(spacing: 16) {
            Text(L("calendar.noWorkout", defaultValue: "No workout scheduled"))
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if let plan = user.activePlan {
                Text(L("calendar.assignWorkout", defaultValue: "Assign a workout:"))
                    .font(.subheadline.weight(.medium))

                ForEach(plan.sortedTrainingDays, id: \.id) { day in
                    Button {
                        viewModel.scheduleWorkout(day, on: date, user: user, context: modelContext)
                        dismiss()
                    } label: {
                        HStack {
                            Text(day.label.displayName)
                                .font(.subheadline.weight(.medium))
                            Spacer()
                            Text("\(day.exercises.count) \(L("common.exercises", defaultValue: "exercises"))")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(ThemeManager.shared.currentAccent)
                        }
                        .padding(12)
                        .liquidGlassCard(tint: ThemeManager.shared.currentAccent.opacity(0.05), cornerRadius: 10)
                    }
                    .buttonStyle(.plain)
                }
            } else {
                Text(L("calendar.createPlanFirst", defaultValue: "Create a plan first to schedule workouts."))
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
    }
}
