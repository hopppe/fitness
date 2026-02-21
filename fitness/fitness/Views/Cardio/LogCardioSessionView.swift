import SwiftUI
import SwiftData

struct LogCardioSessionView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let user: UserProfile

    @State private var activityType: CardioSession.ActivityType = .run
    @State private var distanceKm: String = ""
    @State private var durationMinutes: String = ""
    @State private var durationSeconds: String = ""
    @State private var averageHR: String = ""
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Activity") {
                    Picker("Type", selection: $activityType) {
                        ForEach(CardioSession.ActivityType.allCases) { type in
                            Text(type.displayName).tag(type)
                        }
                    }
                }

                Section("Distance & Duration") {
                    HStack {
                        Text("Distance")
                        Spacer()
                        TextField("0.0", text: $distanceKm)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        Text("km")
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        Text("Duration")
                        Spacer()
                        TextField("min", text: $durationMinutes)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 50)
                        Text(":")
                        TextField("sec", text: $durationSeconds)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 50)
                    }
                }

                Section("Heart Rate (optional)") {
                    HStack {
                        Text("Average HR")
                        Spacer()
                        TextField("—", text: $averageHR)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        Text("bpm")
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Notes") {
                    TextField("How did it feel?", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }

                if activityType == .cooperTest {
                    Section {
                        Text("Run as far as you can in exactly 12 minutes. Enter the total distance above. VO2max will be calculated automatically using the Cooper Test formula.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .themeBackground()
            .navigationTitle("Log Run")
            .liquidGlassToolbar()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(Double(distanceKm) == nil)
                }
            }
        }
    }

    private func save() {
        guard let dist = Double(distanceKm) else { return }
        let mins = Int(durationMinutes) ?? 0
        let secs = Int(durationSeconds) ?? 0
        let totalSeconds = mins * 60 + secs

        let session = CardioSession(
            activityType: activityType,
            distanceMeters: dist * 1000,
            durationSeconds: totalSeconds,
            averageHeartRate: Int(averageHR),
            notes: notes
        )
        session.user = user
        session.estimatedVO2Max = session.calculateVO2Max()

        modelContext.insert(session)
        try? modelContext.save()
        dismiss()
    }
}
