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

                    if viewModel.isCurrentSetWarmup {
                        let warmupIndex = exerciseLog.sortedSetLogs.filter { $0.setType == .warmup }.firstIndex(where: { $0.id == viewModel.activeSetLog?.id }).map { $0 + 1 } ?? 1
                        Text("Warm-up \(warmupIndex) of \(exerciseLog.warmupSetCount)")
                            .font(.subheadline)
                            .foregroundStyle(.orange)
                    } else if viewModel.isCurrentSetAMRAP {
                        Text("\(L("workout.set", defaultValue: "Set")) \(viewModel.activeSetIndex + 1 - exerciseLog.warmupSetCount) \(L("workout.of", defaultValue: "of")) \(exerciseLog.workingSetCount) · \(L("workout.amrap", defaultValue: "AMRAP")) (\(L("workout.amrapFull", defaultValue: "as many reps as possible")))")
                            .font(.subheadline)
                            .foregroundStyle(ThemeManager.shared.currentAccent)
                    } else {
                        Text("\(L("workout.set", defaultValue: "Set")) \(viewModel.activeSetIndex + 1 - exerciseLog.warmupSetCount) \(L("workout.of", defaultValue: "of")) \(exerciseLog.workingSetCount) · \(exerciseLog.targetRepRange) \(L("workout.reps", defaultValue: "reps"))")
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
                    Button(L("workout.addSet", defaultValue: "Add Set")) {
                        viewModel.addSet(context: modelContext)
                    }
                    Button {
                        viewModel.swapExerciseLog = exerciseLog
                    } label: {
                        Label(L("workout.swapExercise", defaultValue: "Swap Exercise"), systemImage: "arrow.triangle.swap")
                    }
                    Button(L("workout.skipExercise", defaultValue: "Skip Exercise"), role: .destructive) {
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

            // Previous performance reference
            if let prev = viewModel.previousPerformance {
                HStack(spacing: 4) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.caption2)
                    Text("\(L("workout.lastTime", defaultValue: "Last time:")) \(String(format: "%.1f", prev.weight))kg\(viewModel.isCurrentExerciseDumbbell ? " ea" : "") × \(prev.reps)")
                        .font(.caption)
                }
                .foregroundStyle(.secondary)
                .padding(.horizontal, 20)
                .padding(.top, 4)
            }

            Spacer().frame(height: 12)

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
                Text(L("workout.set", defaultValue: "Set"))
                    .frame(width: 36, alignment: .leading)
                Text(L("workout.weight", defaultValue: "Weight"))
                    .frame(maxWidth: .infinity, alignment: .center)
                Text(L("workout.reps", defaultValue: "Reps"))
                    .frame(width: 50, alignment: .center)
                Text("")
                    .frame(width: 28)
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(.secondary)

            ForEach(exerciseLog.sortedSetLogs) { setLog in
                setLogRow(setLog: setLog)
            }
        }
    }

    // MARK: - Set Log Row

    @ViewBuilder
    private func setLogRow(setLog: SetLog) -> some View {
        let allSets = exerciseLog.sortedSetLogs
        let rowIndex = allSets.firstIndex(where: { $0.id == setLog.id }) ?? 0
        let isActive = rowIndex == viewModel.activeSetIndex
        let isWarmup = setLog.setType == .warmup
        let isAMRAP = setLog.setType == .amrap
        let isDumbbell = viewModel.isCurrentExerciseDumbbell
        let eaSuffix: String = isDumbbell ? " ea" : ""

        HStack {
            // Label column
            if isWarmup {
                let warmupSets = allSets.filter { $0.setType == .warmup }
                let idx = (warmupSets.firstIndex(where: { $0.id == setLog.id }) ?? 0) + 1
                Text("W\(idx)")
                    .font(.caption2.bold())
                    .frame(width: 36, alignment: .leading)
                    .foregroundStyle(.orange)
            } else if isAMRAP {
                Text(L("workout.max", defaultValue: "MAX"))
                    .font(.caption2.bold())
                    .frame(width: 36, alignment: .leading)
                    .foregroundStyle(.orange)
            } else {
                let workingSets = allSets.filter { $0.setType == .working || $0.setType == .amrap }
                let idx = (workingSets.firstIndex(where: { $0.id == setLog.id }) ?? 0) + 1
                Text("\(idx)")
                    .frame(width: 36, alignment: .leading)
                    .fontWeight(isActive ? .bold : .regular)
            }

            if setLog.isCompleted {
                let weightText = String(format: "%.1f", setLog.weight) + eaSuffix
                Text(weightText)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .foregroundStyle(isWarmup ? Color.orange : Color.primary)

                Text("\(setLog.repsCompleted)")
                    .frame(width: 50, alignment: .center)
                    .foregroundStyle(isWarmup ? Color.orange : Color.primary)

                let checkIcon = isWarmup ? "checkmark.circle" : (setLog.hitTopOfRange ? "checkmark.circle.fill" : "checkmark.circle")
                let checkColor: Color = isWarmup ? .orange : (setLog.hitTopOfRange ? ThemeManager.shared.currentAccent : .secondary)
                Image(systemName: checkIcon)
                    .frame(width: 28)
                    .foregroundStyle(checkColor)
            } else {
                let displayWeight: Double = isWarmup ? setLog.weight : viewModel.currentWeight
                let weightStr = displayWeight > 0 ? String(format: "%.1f", displayWeight) : "—"
                Text(weightStr)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .foregroundStyle(isWarmup ? Color.orange.opacity(0.7) : Color(UIColor.tertiaryLabel))

                if isAMRAP {
                    Text(L("workout.amrap", defaultValue: "AMRAP"))
                        .font(.caption2.bold())
                        .frame(width: 50, alignment: .center)
                        .foregroundStyle(.orange)
                } else if isWarmup {
                    Text("\(setLog.targetRepMin)")
                        .frame(width: 50, alignment: .center)
                        .foregroundStyle(Color.orange.opacity(0.7))
                } else {
                    Text("\(exerciseLog.targetRepMin)")
                        .frame(width: 50, alignment: .center)
                        .foregroundStyle(Color(UIColor.tertiaryLabel))
                }

                let borderColor: Color = isWarmup ? .orange.opacity(0.5) : Color(UIColor.tertiaryLabel)
                Circle()
                    .strokeBorder(borderColor, lineWidth: 1)
                    .frame(width: 18, height: 18)
                    .frame(width: 28)
            }
        }
        .font(.subheadline)
        .padding(.vertical, 4)
        .background(rowBackground(isActive: isActive, isWarmup: isWarmup))
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }

    private func rowBackground(isActive: Bool, isWarmup: Bool) -> Color {
        guard isActive else { return .clear }
        return isWarmup ? Color.orange.opacity(0.08) : ThemeManager.shared.currentAccent.opacity(0.08)
    }

    // MARK: - Input Area

    private var inputArea: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                // Weight input
                VStack(spacing: 4) {
                    Text(viewModel.isCurrentExerciseDumbbell ? L("workout.perDumbbell", defaultValue: "Per Dumbbell (kg)") : "\(L("workout.weight", defaultValue: "Weight")) (kg)")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 8) {
                        Button {
                            viewModel.currentWeight = max(0, viewModel.currentWeight - 2.5)
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .font(.title)
                                .foregroundStyle(.secondary)
                                .frame(minWidth: 56, minHeight: 56)
                        }

                        Text(String(format: "%.1f", viewModel.currentWeight))
                            .font(.system(.title, design: .rounded, weight: .bold))
                            .frame(minWidth: 60)
                            .monospacedDigit()

                        Button {
                            viewModel.currentWeight += 2.5
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title)
                                .foregroundStyle(ThemeManager.shared.currentAccent)
                                .frame(minWidth: 56, minHeight: 56)
                        }
                    }

                    // Quick-adjust chips
                    HStack(spacing: 6) {
                        ForEach([-2.5, 2.5, 5.0], id: \.self) { delta in
                            Button {
                                viewModel.currentWeight = max(0, viewModel.currentWeight + delta)
                            } label: {
                                Text(delta > 0 ? "+\(String(format: "%.1f", delta))" : "\(String(format: "%.1f", delta))")
                                    .font(.caption2.weight(.medium))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(ThemeManager.shared.tertiaryFill)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity)

                // Reps input
                VStack(spacing: 4) {
                    Text(L("workout.reps", defaultValue: "Reps"))
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 8) {
                        Button {
                            viewModel.currentReps = max(0, viewModel.currentReps - 1)
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .font(.title)
                                .foregroundStyle(.secondary)
                                .frame(minWidth: 56, minHeight: 56)
                        }

                        Text("\(viewModel.currentReps)")
                            .font(.system(.title, design: .rounded, weight: .bold))
                            .frame(minWidth: 40)
                            .monospacedDigit()

                        Button {
                            viewModel.currentReps += 1
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title)
                                .foregroundStyle(ThemeManager.shared.currentAccent)
                                .frame(minWidth: 56, minHeight: 56)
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
                    Text(L("workout.amrapHint", defaultValue: "Last set — go all out! Enter how many reps you actually completed."))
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
                    Text(viewModel.isCurrentSetWarmup ? L("workout.doneWithWarmup", defaultValue: "Done with Warm-up") : (viewModel.isCurrentSetAMRAP ? L("workout.logAmrapSet", defaultValue: "Log AMRAP Set") : L("workout.doneWithSet", defaultValue: "Done with Set")))
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.glassProminent)
                .disabled(viewModel.currentReps == 0)
            } else {
                Button {
                    viewModel.completeSet(context: modelContext)
                } label: {
                    Text(viewModel.isCurrentSetWarmup ? L("workout.doneWithWarmup", defaultValue: "Done with Warm-up") : (viewModel.isCurrentSetAMRAP ? L("workout.logAmrapSet", defaultValue: "Log AMRAP Set") : L("workout.doneWithSet", defaultValue: "Done with Set")))
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(viewModel.isCurrentSetWarmup ? Color.orange : (viewModel.isCurrentSetAMRAP ? Color.orange : ThemeManager.shared.currentAccent))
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

                Text("\(exerciseLog.workingSetCount) \(L("common.sets", defaultValue: "sets")) × \(exerciseLog.targetRepRange)")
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
