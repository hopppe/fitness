import SwiftUI

struct ExerciseSwapSheet: View {
    let exercise: PlannedExercise
    let equipment: Set<Equipment>
    let onSwap: (ExerciseDefinition) -> Void
    @Environment(\.dismiss) private var dismiss

    private var alternatives: [ExerciseDefinition] {
        guard let current = ExerciseDatabase.shared.exercises.first(where: { $0.name == exercise.exerciseName }) else {
            return ExerciseDatabase.shared.exercises(for: MovementPattern(rawValue: exercise.exerciseName) ?? .horizontalPush, equipment: equipment)
        }
        return ExerciseDatabase.shared.alternatives(for: current, equipment: equipment)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        Text(exercise.exerciseName)
                            .font(.subheadline.weight(.medium))
                        Spacer()
                        Text(L("plans.current", defaultValue: "Current"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Section(L("plans.alternatives", defaultValue: "Alternatives")) {
                    if alternatives.isEmpty {
                        ContentUnavailableView(
                            L("swap.noAlternatives", defaultValue: "No Alternatives"),
                            systemImage: "arrow.triangle.swap",
                            description: Text(L("plans.noAlternatives", defaultValue: "No other exercises match this movement pattern with your equipment"))
                        )
                    } else {
                        ForEach(alternatives) { alt in
                            Button {
                                onSwap(alt)
                                dismiss()
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(alt.name)
                                            .font(.subheadline.weight(.medium))
                                            .foregroundStyle(.primary)
                                        HStack(spacing: 6) {
                                            ForEach(alt.requiredEquipment.prefix(2)) { equip in
                                                Text(equip.displayName)
                                                    .font(.caption2)
                                                    .foregroundStyle(.secondary)
                                            }
                                            Text(L("swap.difficulty", defaultValue: "Difficulty") + " \(alt.difficultyLevel)/5")
                                                .font(.caption2)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    Spacer()
                                    Image(systemName: "arrow.right.circle")
                                        .foregroundStyle(ThemeManager.shared.currentAccent)
                                }
                            }
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .themeBackground()
            .navigationTitle(L("workout.swapExercise", defaultValue: "Swap Exercise"))
            .navigationBarTitleDisplayMode(.inline)
            .liquidGlassToolbar()
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L("common.cancel", defaultValue: "Cancel")) { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
