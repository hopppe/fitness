import SwiftUI

struct ExerciseInfoSheet: View {
    let exercise: ExerciseDefinition
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Media placeholder
                    mediaPlaceholder

                    // Muscles
                    musclesSection

                    // Instructions
                    if !exercise.instructions.isEmpty {
                        instructionsSection
                    }

                    // Common mistakes
                    if !exercise.commonMistakes.isEmpty {
                        mistakesSection
                    }
                }
                .padding()
            }
            .navigationTitle(exercise.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L("common.done", defaultValue: "Done")) { dismiss() }
                }
            }
        }
    }

    // MARK: - Media Placeholder

    private var mediaPlaceholder: some View {
        VStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.tertiarySystemBackground))
                .frame(height: 200)
                .overlay {
                    VStack(spacing: 8) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.largeTitle)
                            .foregroundStyle(.tertiary)
                        Text(L("exerciseInfo.mediaComingSoon", defaultValue: "Diagrams & Videos Coming Soon"))
                            .font(.subheadline)
                            .foregroundStyle(.tertiary)
                    }
                }
        }
    }

    // MARK: - Muscles

    private var musclesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(L("exerciseInfo.musclesWorked", defaultValue: "Muscles Worked"))
                .font(.headline)

            HStack(spacing: 8) {
                ForEach(exercise.primaryMuscles, id: \.rawValue) { muscle in
                    Text(muscle.rawValue.replacingOccurrences(of: "_", with: " ").capitalized)
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(ThemeManager.shared.currentAccent.opacity(0.15))
                        .foregroundStyle(ThemeManager.shared.currentAccent)
                        .clipShape(Capsule())
                }
            }

            if !exercise.secondaryMuscles.isEmpty {
                HStack(spacing: 8) {
                    ForEach(exercise.secondaryMuscles, id: \.rawValue) { muscle in
                        Text(muscle.rawValue.replacingOccurrences(of: "_", with: " ").capitalized)
                            .font(.caption)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(ThemeManager.shared.tertiaryFill)
                            .foregroundStyle(.secondary)
                            .clipShape(Capsule())
                    }
                }
            }
        }
    }

    // MARK: - Instructions

    private var instructionsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(L("library.howToPerform", defaultValue: "How to Perform"), systemImage: "figure.strengthtraining.traditional")
                .font(.headline)

            Text(exercise.instructions)
                .font(.body)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Common Mistakes

    private var mistakesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(L("library.commonMistakes", defaultValue: "Common Mistakes"), systemImage: "exclamationmark.triangle")
                .font(.headline)
                .foregroundStyle(.orange)

            Text(exercise.commonMistakes)
                .font(.body)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
