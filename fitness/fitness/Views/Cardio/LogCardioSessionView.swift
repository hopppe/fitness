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
                Section(L("cardio.activity", defaultValue: "Activity")) {
                    Picker(L("cardio.type", defaultValue: "Type"), selection: $activityType) {
                        ForEach(CardioSession.ActivityType.allCases) { type in
                            Text(type.displayName).tag(type)
                        }
                    }
                }

                Section(L("cardio.distanceAndDuration", defaultValue: "Distance & Duration")) {
                    HStack {
                        Text(L("cardio.distance", defaultValue: "Distance"))
                        Spacer()
                        TextField("0.0", text: $distanceKm)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        Text(L("cardio.km", defaultValue: "km"))
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        Text(L("cardio.duration", defaultValue: "Duration"))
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

                Section(L("cardio.heartRate", defaultValue: "Heart Rate (optional)")) {
                    HStack {
                        Text(L("cardio.averageHR", defaultValue: "Average HR"))
                        Spacer()
                        TextField("—", text: $averageHR)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        Text(L("cardio.bpm", defaultValue: "bpm"))
                            .foregroundStyle(.secondary)
                    }
                }

                Section(L("cardio.notes", defaultValue: "Notes")) {
                    TextField(L("cardio.howDidItFeel", defaultValue: "How did it feel?"), text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }

                if activityType == .cooperTest {
                    Section {
                        Text(L("cardio.cooperTest", defaultValue: "Run as far as you can in exactly 12 minutes. Enter the total distance above. VO2max will be calculated automatically using the Cooper Test formula."))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .themeBackground()
            .navigationTitle(L("cardio.logRun", defaultValue: "Log Run"))
            .liquidGlassToolbar()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L("common.cancel", defaultValue: "Cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L("common.save", defaultValue: "Save")) { save() }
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
