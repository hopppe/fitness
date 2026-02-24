import SwiftUI

struct ExerciseLibraryView: View {
    @State private var searchText = ""
    @State private var selectedMuscle: MuscleGroup?
    @State private var selectedExercise: ExerciseDefinition?
    @State private var selectedEquipment: Equipment?
    @State private var selectedDifficulty: Int?
    @State private var showFilters = false
    private let db = ExerciseDatabase.shared

    var body: some View {
        NavigationStack {
            List {
                // Equipment filter chips
                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            FilterChip(title: L("library.allEquipment", defaultValue: "All"), isSelected: selectedEquipment == nil) {
                                selectedEquipment = nil
                            }
                            ForEach(Equipment.allCases) { equip in
                                FilterChip(title: equip.displayName, isSelected: selectedEquipment == equip) {
                                    selectedEquipment = (selectedEquipment == equip) ? nil : equip
                                }
                            }
                        }
                        .padding(.horizontal, 4)
                    }
                }
                .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))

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
            .navigationTitle(L("library.exercises", defaultValue: "Exercises"))
            .liquidGlassToolbar()
            .searchable(text: $searchText, prompt: L("library.searchExercises", defaultValue: "Search exercises"))
            .toolbar {
                if selectedMuscle != nil {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            selectedMuscle = nil
                        } label: {
                            HStack {
                                Image(systemName: "chevron.left")
                                Text(L("library.allMuscles", defaultValue: "All Muscles"))
                            }
                        }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        // Equipment filter
                        Menu(L("settings.equipment", defaultValue: "Equipment")) {
                            Button(L("library.allEquipment", defaultValue: "All Equipment")) { selectedEquipment = nil }
                            ForEach(Equipment.allCases) { equip in
                                Button {
                                    selectedEquipment = equip
                                } label: {
                                    if selectedEquipment == equip {
                                        Label(equip.displayName, systemImage: "checkmark")
                                    } else {
                                        Text(equip.displayName)
                                    }
                                }
                            }
                        }
                        // Difficulty filter
                        Menu(L("library.anyDifficulty", defaultValue: "Difficulty")) {
                            Button(L("library.anyDifficulty", defaultValue: "Any Difficulty")) { selectedDifficulty = nil }
                            ForEach(1...5, id: \.self) { level in
                                Button {
                                    selectedDifficulty = level
                                } label: {
                                    if selectedDifficulty == level {
                                        Label("\(level)/5", systemImage: "checkmark")
                                    } else {
                                        Text("\(level)/5")
                                    }
                                }
                            }
                        }
                        if selectedEquipment != nil || selectedDifficulty != nil {
                            Divider()
                            Button(L("library.clearFilters", defaultValue: "Clear Filters"), role: .destructive) {
                                selectedEquipment = nil
                                selectedDifficulty = nil
                            }
                        }
                    } label: {
                        Image(systemName: hasActiveFilters ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                    }
                }
            }
            .sheet(item: $selectedExercise) { exercise in
                ExerciseDetailSheet(exercise: exercise)
                    .liquidGlassSheet()
            }
        }
    }

    private var hasActiveFilters: Bool {
        selectedEquipment != nil || selectedDifficulty != nil
    }

    private var filteredExercises: [ExerciseDefinition] {
        var results: [ExerciseDefinition]
        if !searchText.isEmpty {
            results = db.search(query: searchText)
        } else if let muscle = selectedMuscle {
            results = exercisesForMuscle(muscle)
        } else {
            results = db.exercises
        }
        if let equip = selectedEquipment {
            results = results.filter { $0.requiredEquipment.contains(equip) }
        }
        if let diff = selectedDifficulty {
            results = results.filter { $0.difficultyLevel == diff }
        }
        return results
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
                        Text(L("library.musclesTargeted", defaultValue: "Muscles Targeted"))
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
                                Text(L("library.secondary", defaultValue: "Secondary:"))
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
                        Text(L("settings.equipment", defaultValue: "Equipment"))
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
                            Text(L("library.howToPerform", defaultValue: "How to Perform"))
                                .font(.headline)
                            Text(exercise.instructions)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }

                    // Common mistakes
                    if !exercise.commonMistakes.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(L("library.commonMistakes", defaultValue: "Common Mistakes"))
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
                                Text(L("library.videoComingSoon", defaultValue: "Video Coming Soon"))
                                    .font(.caption)
                            }
                            .foregroundStyle(.secondary)
                        }
                }
                .padding(20)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L("library.done", defaultValue: "Done")) { dismiss() }
                }
            }
        }
        .presentationDetents([.large])
    }
}
