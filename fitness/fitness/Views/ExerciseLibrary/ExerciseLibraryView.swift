import SwiftUI

struct ExerciseLibraryView: View {
    @State private var searchText = ""
    @State private var selectedMuscle: MuscleGroup?
    @State private var selectedExercise: ExerciseDefinition?
    private let db = ExerciseDatabase.shared

    var body: some View {
        NavigationStack {
            List {
                if searchText.isEmpty && selectedMuscle == nil {
                    // Browse by muscle group
                    ForEach(MuscleGroup.allCases) { muscle in
                        Button {
                            selectedMuscle = muscle
                        } label: {
                            HStack {
                                Text(muscle.displayName)
                                    .foregroundStyle(.primary)
                                Spacer()
                                Text("\(exercisesForMuscle(muscle).count)")
                                    .foregroundStyle(.secondary)
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                    }
                } else {
                    ForEach(filteredExercises) { exercise in
                        Button {
                            selectedExercise = exercise
                        } label: {
                            ExerciseListRow(exercise: exercise)
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .themeBackground()
            .navigationTitle("Exercises")
            .liquidGlassToolbar()
            .searchable(text: $searchText, prompt: "Search exercises")
            .toolbar {
                if selectedMuscle != nil {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            selectedMuscle = nil
                        } label: {
                            HStack {
                                Image(systemName: "chevron.left")
                                Text("All Muscles")
                            }
                        }
                    }
                }
            }
            .sheet(item: $selectedExercise) { exercise in
                ExerciseDetailSheet(exercise: exercise)
                    .liquidGlassSheet()
            }
        }
    }

    private var filteredExercises: [ExerciseDefinition] {
        if !searchText.isEmpty {
            return db.search(query: searchText)
        }
        if let muscle = selectedMuscle {
            return exercisesForMuscle(muscle)
        }
        return db.exercises
    }

    private func exercisesForMuscle(_ muscle: MuscleGroup) -> [ExerciseDefinition] {
        db.exercises.filter { $0.primaryMuscles.contains(muscle) }
    }
}

// MARK: - Exercise List Row

struct ExerciseListRow: View {
    let exercise: ExerciseDefinition

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(exercise.name)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.primary)

            HStack(spacing: 8) {
                ForEach(exercise.primaryMuscles.prefix(3)) { muscle in
                    Text(muscle.displayName)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(ThemeManager.shared.currentAccent.opacity(0.12))
                        .clipShape(Capsule())
                }

                ForEach(exercise.requiredEquipment.prefix(2)) { equip in
                    Text(equip.displayName)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Exercise Detail Sheet

struct ExerciseDetailSheet: View {
    let exercise: ExerciseDefinition
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text(exercise.name)
                            .font(.title.bold())

                        if !exercise.nameArabic.isEmpty {
                            Text(exercise.nameArabic)
                                .font(.title3)
                                .foregroundStyle(.secondary)
                        }

                        HStack(spacing: 8) {
                            Label(exercise.movementPattern.displayName, systemImage: "figure.strengthtraining.traditional")
                            Text("·")
                            Text("Difficulty \(exercise.difficultyLevel)/5")
                        }
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    }

                    // Muscles
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Muscles Targeted")
                            .font(.headline)

                        HStack(spacing: 8) {
                            ForEach(exercise.primaryMuscles) { muscle in
                                Text(muscle.displayName)
                                    .font(.caption)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(ThemeManager.shared.currentAccent.opacity(0.15))
                                    .clipShape(Capsule())
                            }
                        }

                        if !exercise.secondaryMuscles.isEmpty {
                            HStack(spacing: 8) {
                                Text("Secondary:")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                ForEach(exercise.secondaryMuscles) { muscle in
                                    Text(muscle.displayName)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }

                    // Equipment
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Equipment")
                            .font(.headline)

                        HStack(spacing: 8) {
                            ForEach(exercise.requiredEquipment) { equip in
                                Label(equip.displayName, systemImage: "wrench.and.screwdriver")
                                    .font(.caption)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(ThemeManager.shared.tertiaryFill)
                                    .clipShape(Capsule())
                            }
                        }
                    }

                    // Instructions
                    if !exercise.instructions.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("How to Perform")
                                .font(.headline)
                            Text(exercise.instructions)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }

                    // Common mistakes
                    if !exercise.commonMistakes.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Common Mistakes")
                                .font(.headline)
                            Text(exercise.commonMistakes)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }

                    // Video placeholder
                    RoundedRectangle(cornerRadius: 12)
                        .fill(ThemeManager.shared.tertiaryFill)
                        .frame(height: 200)
                        .overlay {
                            VStack(spacing: 8) {
                                Image(systemName: "play.circle.fill")
                                    .font(.largeTitle)
                                Text("Video Coming Soon")
                                    .font(.caption)
                            }
                            .foregroundStyle(.secondary)
                        }
                }
                .padding(20)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.large])
    }
}
