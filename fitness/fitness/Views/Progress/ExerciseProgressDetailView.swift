import SwiftUI
import Charts

struct ExerciseProgressDetailView: View {
    let exerciseName: String
    let history: [ProgressViewModel.ExerciseProgress]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // 1RM chart
                    if history.count >= 2 {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(L("progress.estimated1RM", defaultValue: "ESTIMATED 1RM"))
                                .sectionHeaderStyle()

                            Chart(history) { point in
                                LineMark(
                                    x: .value("Date", point.date),
                                    y: .value("1RM", point.estimated1RM)
                                )
                                .foregroundStyle(ThemeManager.shared.currentAccent)
                                .interpolationMethod(.catmullRom)

                                AreaMark(
                                    x: .value("Date", point.date),
                                    y: .value("1RM", point.estimated1RM)
                                )
                                .foregroundStyle(ThemeManager.shared.currentAccent.opacity(0.1))
                                .interpolationMethod(.catmullRom)
                            }
                            .frame(height: 200)
                        }
                        .padding(.horizontal)
                    }

                    // Best sets table
                    VStack(alignment: .leading, spacing: 12) {
                        Text(L("exerciseProgress.bestSets", defaultValue: "BEST SETS"))
                            .sectionHeaderStyle()
                            .padding(.horizontal)

                        ForEach(history.suffix(10).reversed()) { entry in
                            HStack {
                                Text(entry.date, style: .date)
                                    .font(.subheadline)
                                Spacer()
                                Text("\(String(format: "%.0f", entry.estimated1RM)) kg e1RM")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(ThemeManager.shared.currentAccent)
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 4)
                        }
                    }

                    if history.isEmpty {
                        ContentUnavailableView(
                            L("exerciseProgress.noData", defaultValue: "No Data Yet"),
                            systemImage: "chart.line.uptrend.xyaxis",
                            description: Text(L("exerciseProgress.completeToSee", defaultValue: "Complete workouts with") + " \(exerciseName) " + L("exerciseProgress.toSeeProgress", defaultValue: "to see progress"))
                        )
                        .frame(height: 200)
                    }
                }
                .padding(.vertical)
            }
            .scrollContentBackground(.hidden)
            .themeBackground()
            .navigationTitle(exerciseName)
            .navigationBarTitleDisplayMode(.inline)
            .liquidGlassToolbar()
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L("common.done", defaultValue: "Done")) { dismiss() }
                }
            }
        }
    }
}
