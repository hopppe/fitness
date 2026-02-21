import SwiftUI
import SwiftData

struct PlanDetailView: View {
    @Environment(\.modelContext) private var modelContext
    let plan: WorkoutPlan
    let user: UserProfile
    @Bindable var workoutViewModel: WorkoutViewModel
    @State private var showScienceNote = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Plan info header
                    planHeader

                    // Current week indicator
                    weekIndicator

                    // Training days
                    trainingDaysSection

                    // Science note
                    if !plan.scienceNote.isEmpty {
                        scienceNoteSection
                    }
                }
                .padding(.vertical)
            }
            .scrollContentBackground(.hidden)
            .themeBackground()
            .navigationTitle(plan.name)
            .navigationBarTitleDisplayMode(.inline)
            .liquidGlassToolbar()
        }
    }

    private var planHeader: some View {
        VStack(spacing: 12) {
            HStack(spacing: 16) {
                LargeStatCard(
                    title: "Days/Week",
                    value: "\(plan.daysPerWeek)",
                    subtitle: plan.splitType.displayName,
                    icon: "calendar"
                )
                LargeStatCard(
                    title: "Cycle",
                    value: "\(plan.mesocycleLengthWeeks)wk",
                    subtitle: plan.periodization.displayName,
                    icon: "arrow.triangle.2.circlepath"
                )
            }
        }
        .padding(.horizontal)
    }

    private var weekIndicator: some View {
        HStack {
            ForEach(1...(plan.mesocycleLengthWeeks + 1), id: \.self) { week in
                let isCurrent = week == plan.currentWeek
                let isDeload = week > plan.mesocycleLengthWeeks
                VStack(spacing: 4) {
                    Circle()
                        .fill(isCurrent ? ThemeManager.shared.currentAccent :
                                (week < plan.currentWeek ? ThemeManager.shared.currentAccent.opacity(0.3) : ThemeManager.shared.tertiaryFill))
                        .frame(width: 28, height: 28)
                        .overlay {
                            if isCurrent {
                                Text("\(week)")
                                    .font(.caption2.bold())
                                    .foregroundStyle(.white)
                            } else {
                                Text("\(week)")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    Text(isDeload ? "DL" : "W\(week)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                if week <= plan.mesocycleLengthWeeks {
                    Rectangle()
                        .fill(week < plan.currentWeek ? ThemeManager.shared.currentAccent.opacity(0.3) : ThemeManager.shared.tertiaryFill)
                        .frame(height: 2)
                }
            }
        }
        .padding(.horizontal, 24)
    }

    private var trainingDaysSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Training Days")
                .font(.headline)
                .padding(.horizontal)

            ForEach(plan.sortedTrainingDays) { day in
                trainingDayCard(day)
            }
        }
    }

    private func trainingDayCard(_ day: TrainingDay) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(day.label.displayName)
                    .font(.subheadline.weight(.semibold))

                if let focus = day.focus {
                    Text(focus.rawValue.capitalized)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(ThemeManager.shared.currentAccent.opacity(0.15))
                        .clipShape(Capsule())
                }

                Spacer()

                if #available(iOS 26.0, *) {
                    Button {
                        workoutViewModel.startWorkout(from: day, plan: plan, context: modelContext)
                    } label: {
                        Label("Start", systemImage: "play.fill")
                            .font(.caption.weight(.semibold))
                    }
                    .buttonStyle(.glass)
                } else {
                    Button {
                        workoutViewModel.startWorkout(from: day, plan: plan, context: modelContext)
                    } label: {
                        Label("Start", systemImage: "play.fill")
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(ThemeManager.shared.currentAccent)
                            .foregroundStyle(.white)
                            .clipShape(Capsule())
                    }
                }
            }

            ForEach(day.sortedExercises) { exercise in
                HStack {
                    Text(exercise.exerciseName)
                        .font(.subheadline)
                    Spacer()
                    Text("\(exercise.targetSets) × \(exercise.targetRepRange)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.leading, 4)
            }
        }
        .padding(16)
        .background {
            if #available(iOS 26.0, *) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(.clear)
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(ThemeManager.shared.cardBackground)
            }
        }
        .liquidGlassCard(
            tint: ThemeManager.shared.currentAccent.opacity(0.05),
            interactive: true,
            cornerRadius: 12
        )
        .padding(.horizontal)
    }

    private var scienceNoteSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                withAnimation { showScienceNote.toggle() }
            } label: {
                HStack {
                    Image(systemName: "brain.head.profile")
                    Text("Why This Works")
                        .font(.subheadline.weight(.medium))
                    Spacer()
                    Image(systemName: showScienceNote ? "chevron.up" : "chevron.down")
                }
                .foregroundStyle(.primary)
            }

            if showScienceNote {
                Text(plan.scienceNote)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(16)
        .background {
            RoundedRectangle(cornerRadius: 12)
                .fill(ThemeManager.shared.cardBackground)
        }
        .padding(.horizontal)
    }
}
