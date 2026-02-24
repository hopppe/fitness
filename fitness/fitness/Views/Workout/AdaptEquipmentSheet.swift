import SwiftUI
import SwiftData

struct AdaptEquipmentSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    let trainingDay: TrainingDay
    let plan: WorkoutPlan
    let user: UserProfile
    @Bindable var workoutViewModel: WorkoutViewModel

    @State private var selectedTier: EquipmentTier

    init(trainingDay: TrainingDay, plan: WorkoutPlan, user: UserProfile, workoutViewModel: WorkoutViewModel) {
        self.trainingDay = trainingDay
        self.plan = plan
        self.user = user
        self.workoutViewModel = workoutViewModel
        self._selectedTier = State(initialValue: EquipmentTier(rawValue: user.equipmentTierRaw) ?? .fullGym)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text(L("adapt.subtitle", defaultValue: "Exercises will be swapped to match your available equipment"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                VStack(spacing: 12) {
                    ForEach(EquipmentTier.allCases) { tier in
                        SelectionCard(
                            title: tier.displayName,
                            subtitle: tier.subtitle,
                            icon: tier.iconName,
                            isSelected: selectedTier == tier
                        ) {
                            selectedTier = tier
                        }
                    }
                }
                .padding(.horizontal)

                Spacer()

                Button {
                    workoutViewModel.startAdaptedWorkout(
                        from: trainingDay,
                        plan: plan,
                        equipment: selectedTier,
                        context: modelContext
                    )
                    dismiss()
                } label: {
                    Text(L("adapt.startAdapted", defaultValue: "Start Adapted Workout"))
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(ThemeManager.shared.currentAccent)
                .padding(.horizontal)
                .padding(.bottom)
            }
            .padding(.top)
            .navigationTitle(L("adapt.title", defaultValue: "Adapt Equipment"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L("common.cancel", defaultValue: "Cancel")) { dismiss() }
                }
            }
        }
    }
}
