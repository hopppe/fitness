import SwiftUI
import SwiftData

struct ActiveExerciseCard: View {
    let exerciseLog: ExerciseLog
    @Bindable var viewModel: WorkoutViewModel
    let modelContext: ModelContext

    var body: some View {
        VStack(spacing: 0) {
            // Exercise header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(exerciseLog.exerciseName)
                        .font(.title2.bold())

                    if viewModel.isCurrentSetAMRAP {
                        Text("Set \(viewModel.activeSetIndex + 1) of \(exerciseLog.targetSets) · AMRAP (as many reps as possible)")
                            .font(.subheadline)
                            .foregroundStyle(ThemeManager.shared.currentAccent)
                    } else {
                        Text("Set \(viewModel.activeSetIndex + 1) of \(exerciseLog.targetSets) · \(exerciseLog.targetRepRange) reps")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                Button {
                    viewModel.showExerciseInfo = true
                } label: {
                    Image(systemName: "info.circle")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }

                Menu {
                    Button("Add Set") {
                        viewModel.addSet(context: modelContext)
                    }
                    Button("Skip Exercise", role: .destructive) {
                        viewModel.skipExercise(context: modelContext)
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 12)

            Divider()
                .padding(.horizontal)

            // Set log grid
            setLogGrid
                .padding(.horizontal, 20)
                .padding(.top, 12)

            Divider()
                .padding(.horizontal)
                .padding(.top, 12)

            // Input area
            inputArea
                .padding(20)
        }
        .background {
            if #available(iOS 26.0, *) {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.clear)
            } else {
                RoundedRectangle(cornerRadius: 16)
                    .fill(ThemeManager.shared.cardBackground)
            }
        }
        .liquidGlassCard(
            tint: ThemeManager.shared.currentAccent.opacity(0.08),
            interactive: true,
            cornerRadius: 16
        )
        .padding(.horizontal)
        .overlay {
            if viewModel.showSetComplete {
                StampSlamView {
                    viewModel.showSetComplete = false
                }
            }
        }
        .overlay {
            if viewModel.showExerciseComplete {
                GroundPoundView {
                    viewModel.showExerciseComplete = false
                }
            }
        }
    }

    // MARK: - Set Log Grid

    private var setLogGrid: some View {
        VStack(spacing: 4) {
            // Header
            HStack {
                Text("Set")
                    .frame(width: 36, alignment: .leading)
                Text("Weight")
                    .frame(maxWidth: .infinity, alignment: .center)
                Text("Reps")
                    .frame(width: 50, alignment: .center)
                Text("")
                    .frame(width: 28)
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(.secondary)

            ForEach(exerciseLog.sortedSetLogs) { setLog in
                HStack {
                    // Set number or AMRAP label
                    if setLog.setType == .amrap {
                        Text("MAX")
                            .font(.caption2.bold())
                            .frame(width: 36, alignment: .leading)
                            .foregroundStyle(.orange)
                    } else {
                        Text("\(setLog.setNumber)")
                            .frame(width: 36, alignment: .leading)
                            .fontWeight(setLog.setNumber == viewModel.activeSetIndex + 1 ? .bold : .regular)
                    }

                    if setLog.isCompleted {
                        Text(String(format: "%.1f", setLog.weight))
                            .frame(maxWidth: .infinity, alignment: .center)

                        Text("\(setLog.repsCompleted)")
                            .frame(width: 50, alignment: .center)

                        Image(systemName: setLog.hitTopOfRange ? "checkmark.circle.fill" : "checkmark.circle")
                            .frame(width: 28)
                            .foregroundStyle(setLog.hitTopOfRange ? ThemeManager.shared.currentAccent : .secondary)
                    } else {
                        // Show prescribed weight so user knows what to load
                        Text(viewModel.currentWeight > 0 ? String(format: "%.1f", viewModel.currentWeight) : "—")
                            .frame(maxWidth: .infinity, alignment: .center)
                            .foregroundStyle(.tertiary)

                        // Show prescribed reps for working sets, "AMRAP" for last set
                        if setLog.setType == .amrap {
                            Text("AMRAP")
                                .font(.caption2.bold())
                                .frame(width: 50, alignment: .center)
                                .foregroundStyle(.orange)
                        } else {
                            Text("\(exerciseLog.targetRepMin)")
                                .frame(width: 50, alignment: .center)
                                .foregroundStyle(.tertiary)
                        }

                        Circle()
                            .strokeBorder(.tertiary, lineWidth: 1)
                            .frame(width: 18, height: 18)
                            .frame(width: 28)
                    }
                }
                .font(.subheadline)
                .padding(.vertical, 4)
                .background(
                    setLog.setNumber == viewModel.activeSetIndex + 1 ?
                    ThemeManager.shared.currentAccent.opacity(0.08) : Color.clear
                )
                .clipShape(RoundedRectangle(cornerRadius: 6))
            }
        }
    }

    // MARK: - Input Area

    private var inputArea: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                // Weight input
                VStack(spacing: 4) {
                    Text("Weight (kg)")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 8) {
                        Button {
                            viewModel.currentWeight = max(0, viewModel.currentWeight - 2.5)
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .font(.title2)
                                .foregroundStyle(.secondary)
                        }

                        Text(String(format: "%.1f", viewModel.currentWeight))
                            .font(.system(.title, design: .rounded, weight: .bold))
                            .frame(minWidth: 60)
                            .monospacedDigit()

                        Button {
                            viewModel.currentWeight += 2.5
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundStyle(ThemeManager.shared.currentAccent)
                        }
                    }
                }
                .frame(maxWidth: .infinity)

                // Reps input
                VStack(spacing: 4) {
                    Text("Reps")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 8) {
                        Button {
                            viewModel.currentReps = max(0, viewModel.currentReps - 1)
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .font(.title2)
                                .foregroundStyle(.secondary)
                        }

                        Text("\(viewModel.currentReps)")
                            .font(.system(.title, design: .rounded, weight: .bold))
                            .frame(minWidth: 40)
                            .monospacedDigit()

                        Button {
                            viewModel.currentReps += 1
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundStyle(ThemeManager.shared.currentAccent)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
            }

            // AMRAP hint
            if viewModel.isCurrentSetAMRAP {
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(.orange)
                    Text("Last set — go all out! Enter how many reps you actually completed.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 4)
            }

            // Complete set button
            if #available(iOS 26.0, *) {
                Button {
                    viewModel.completeSet(context: modelContext)
                } label: {
                    Text(viewModel.isCurrentSetAMRAP ? "Log AMRAP Set" : "Done with Set")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.glassProminent)
                .disabled(viewModel.currentReps == 0)
            } else {
                Button {
                    viewModel.completeSet(context: modelContext)
                } label: {
                    Text(viewModel.isCurrentSetAMRAP ? "Log AMRAP Set" : "Done with Set")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(viewModel.isCurrentSetAMRAP ? Color.orange : ThemeManager.shared.currentAccent)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .disabled(viewModel.currentReps == 0)
            }
        }
    }
}

// MARK: - Collapsed Exercise Row

struct CollapsedExerciseRow: View {
    let exerciseLog: ExerciseLog
    var glassNamespace: Namespace.ID
    
    enum Style {
        case upcoming, completed
    }
    let style: Style

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: style == .completed ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(style == .completed ? ThemeManager.shared.currentAccent : Color.gray)

            VStack(alignment: .leading, spacing: 2) {
                Text(exerciseLog.exerciseName)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(style == .completed ? .secondary : .primary)

                Text("\(exerciseLog.targetSets) sets × \(exerciseLog.targetRepRange)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if style == .completed, let best = exerciseLog.bestSet {
                Text("\(String(format: "%.1f", best.weight))kg × \(best.repsCompleted)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background {
            if #available(iOS 26.0, *) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(.clear)
            } else {
                RoundedRectangle(cornerRadius: 10)
                    .fill(ThemeManager.shared.cardBackground)
            }
        }
        .liquidGlassCard(
            tint: style == .completed ?
                ThemeManager.shared.currentAccent.opacity(0.05) : nil,
            interactive: style == .upcoming,
            cornerRadius: 10
        )
        .padding(.horizontal)
    }
}
