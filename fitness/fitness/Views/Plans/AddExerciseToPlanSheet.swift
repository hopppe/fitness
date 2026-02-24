import SwiftUI
import SwiftData

struct AddExerciseToPlanSheet: View {
    let trainingDay: TrainingDay
    let equipment: Set<Equipment>
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var searchText = ""
    @State private var selectedMuscle: MuscleGroup?
    @State private var selectedExercise: ExerciseDefinition?
    @State private var sets: Int = 3
    @State private var repMin: Int = 8
    @State private var repMax: Int = 12

    private let db = ExerciseDatabase.shared

    private var filteredExercises: [ExerciseDefinition] {
        var results = db.exercises(forEquipment: equipment)
        if !searchText.isEmpty {
            let lowered = searchText.lowercased()
            results = results.filter {
                $0.name.lowercased().contains(lowered) ||
                $0.primaryMuscles.contains { $0.rawValue.contains(lowered) }
            }
        }
        if let muscle = selectedMuscle {
            results = results.filter { $0.primaryMuscles.contains(muscle) }
        }
        return results
    }

    var body: some View {
        NavigationStack {
            if let exercise = selectedExercise {
                configureExerciseView(exercise)
            } else {
                exercisePickerView
            }
        }
        .presentationDetents([.large])
    }

    private var exercisePickerView: some View {
        List {
            // Muscle filter chips
            Section {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(title: L("library.allMuscles", defaultValue: "All"), isSelected: selectedMuscle == nil) {
                            selectedMuscle = nil
                        }
                        ForEach(MuscleGroup.allCases) { muscle in
                            FilterChip(title: muscle.displayName, isSelected: selectedMuscle == muscle) {
                                selectedMuscle = (selectedMuscle == muscle) ? nil : muscle
                            }
                        }
                    }
                    .padding(.horizontal, 4)
                }
            }

            Section {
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
        .navigationTitle(L("plans.addExercise", defaultValue: "Add Exercise"))
        .navigationBarTitleDisplayMode(.inline)
        .liquidGlassToolbar()
        .searchable(text: $searchText, prompt: L("library.searchExercises", defaultValue: "Search exercises"))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(L("common.cancel", defaultValue: "Cancel")) { dismiss() }
            }
        }
    }

    private func configureExerciseView(_ exercise: ExerciseDefinition) -> some View {
        VStack(spacing: 24) {
            Text(exercise.name)
                .font(.title2.bold())

            VStack(spacing: 16) {
                Stepper("\(L("addExercise.sets", defaultValue: "Sets")): \(sets)", value: $sets, in: 1...10)
                Stepper("\(L("addExercise.minReps", defaultValue: "Min Reps")): \(repMin)", value: $repMin, in: 1...30)
                Stepper("\(L("addExercise.maxReps", defaultValue: "Max Reps")): \(repMax)", value: $repMax, in: repMin...50)
            }
            .padding()
            .background(ThemeManager.shared.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Button {
                addExercise(exercise)
                dismiss()
            } label: {
                Text(L("plans.addToDay", defaultValue: "Add to Training Day"))
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(ThemeManager.shared.currentAccent)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }

            Spacer()
        }
        .padding(20)
        .navigationTitle(L("addExercise.configure", defaultValue: "Configure"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(L("onboarding.back", defaultValue: "Back")) { selectedExercise = nil }
            }
        }
    }

    private func addExercise(_ exercise: ExerciseDefinition) {
        let nextIndex = trainingDay.exercises.count
        let planned = PlannedExercise(
            orderIndex: nextIndex,
            exerciseTemplateId: UUID(),
            exerciseName: exercise.name,
            targetSets: sets,
            targetRepMin: repMin,
            targetRepMax: repMax
        )
        planned.trainingDay = trainingDay
        modelContext.insert(planned)
        try? modelContext.save()
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(isSelected ? ThemeManager.shared.currentAccent : ThemeManager.shared.tertiaryFill)
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
    }
}
