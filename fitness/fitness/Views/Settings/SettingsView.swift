import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    let user: UserProfile
    @State private var showResetConfirmation = false

    var body: some View {
        NavigationStack {
            List {
                // Profile Section
                Section("Profile") {
                    HStack {
                        Text("Experience")
                        Spacer()
                        Picker("", selection: Binding(
                            get: { user.experienceLevel },
                            set: { user.experienceLevel = $0 }
                        )) {
                            ForEach(ExperienceLevel.allCases) { level in
                                Text(level.displayName).tag(level)
                            }
                        }
                    }

                    HStack {
                        Text("Goal")
                        Spacer()
                        Picker("", selection: Binding(
                            get: { user.fitnessGoal },
                            set: { user.fitnessGoal = $0 }
                        )) {
                            ForEach(FitnessGoal.allCases) { goal in
                                Text(goal.displayName).tag(goal)
                            }
                        }
                    }

                    HStack {
                        Text("Equipment")
                        Spacer()
                        Picker("", selection: Binding(
                            get: { user.equipmentTier },
                            set: { user.equipmentTier = $0 }
                        )) {
                            ForEach(EquipmentTier.allCases) { tier in
                                Text(tier.displayName).tag(tier)
                            }
                        }
                    }
                }

                // Theme
                Section("Theme") {
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                    ], spacing: 12) {
                        ForEach(AppTheme.allCases) { theme in
                            Button {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    ThemeManager.shared.apply(theme: theme)
                                }
                                user.themeRaw = theme.rawValue
                                user.accentColorRaw = ThemeManager.shared.accentColor.rawValue
                                user.prefersDarkMode = theme.isDark
                                try? modelContext.save()
                            } label: {
                                VStack(spacing: 6) {
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(theme.previewGradient)
                                        .frame(height: 52)
                                        .overlay(alignment: .bottomTrailing) {
                                            Circle()
                                                .fill(theme.accent)
                                                .frame(width: 14, height: 14)
                                                .padding(6)
                                        }
                                        .overlay {
                                            if ThemeManager.shared.currentTheme == theme {
                                                RoundedRectangle(cornerRadius: 10)
                                                    .strokeBorder(theme.accent, lineWidth: 2)
                                            }
                                        }
                                    Text(theme.displayName)
                                        .font(.caption2.weight(.medium))
                                        .foregroundStyle(ThemeManager.shared.currentTheme == theme ? ThemeManager.shared.currentAccent : .secondary)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }

                // Notifications
                Section {
                    Toggle("Workout Reminders", isOn: Binding(
                        get: { user.notificationsEnabled },
                        set: { newValue in
                            user.notificationsEnabled = newValue
                            try? modelContext.save()
                            if newValue {
                                Task {
                                    let granted = await NotificationManager.shared.requestPermission()
                                    if !granted {
                                        user.notificationsEnabled = false
                                        try? modelContext.save()
                                    } else {
                                        NotificationManager.shared.scheduleWorkoutReminders(
                                            for: user.scheduledWorkouts.filter { !$0.isCompleted },
                                            hour: user.notificationTimeHour,
                                            minute: user.notificationTimeMinute
                                        )
                                    }
                                }
                            } else {
                                NotificationManager.shared.cancelAll()
                            }
                        }
                    ))

                    if user.notificationsEnabled {
                        DatePicker("Reminder Time", selection: Binding(
                            get: {
                                var components = DateComponents()
                                components.hour = user.notificationTimeHour
                                components.minute = user.notificationTimeMinute
                                return Calendar.current.date(from: components) ?? Date()
                            },
                            set: { date in
                                user.notificationTimeHour = Calendar.current.component(.hour, from: date)
                                user.notificationTimeMinute = Calendar.current.component(.minute, from: date)
                                try? modelContext.save()
                                NotificationManager.shared.scheduleWorkoutReminders(
                                    for: user.scheduledWorkouts.filter { !$0.isCompleted },
                                    hour: user.notificationTimeHour,
                                    minute: user.notificationTimeMinute
                                )
                            }
                        ), displayedComponents: .hourAndMinute)
                    }
                } header: {
                    Text("Notifications")
                } footer: {
                    Text("Get reminded before scheduled workouts.")
                }

                Section("Preferences") {
                    HStack {
                        Text("Language")
                        Spacer()
                        Picker("", selection: Binding(
                            get: { user.appLanguage },
                            set: {
                                user.appLanguage = $0
                                try? modelContext.save()
                            }
                        )) {
                            ForEach(AppLanguage.allCases) { lang in
                                Text(lang.displayName).tag(lang)
                            }
                        }
                    }
                }

                // Strength Maxes
                Section {
                    maxField("Bench Press", value: benchBinding)
                    maxField("Squat", value: squatBinding)
                    maxField("Deadlift", value: deadliftBinding)
                    maxField("Bodyweight", value: bodyweightBinding)
                } header: {
                    Text("Strength Maxes")
                } footer: {
                    Text("Enter your 1RM in \(user.usesMetric ? "kg" : "lbs"). These are used to prescribe working weights.")
                }

                // Goals
                Section {
                    maxField("Goal Bodyweight", value: goalBodyweightBinding)
                    maxField("Goal Bench Press", value: goalBenchBinding)
                    maxField("Goal Squat", value: goalSquatBinding)
                    maxField("Goal Deadlift", value: goalDeadliftBinding)
                } header: {
                    Text("Goals")
                } footer: {
                    Text("Set target values to see goal lines on your progress charts. Clear a field to remove the goal.")
                }

                // Units
                Section {
                    Toggle("Use Metric (kg)", isOn: Binding(
                        get: { user.usesMetric },
                        set: { user.usesMetric = $0; try? modelContext.save() }
                    ))
                } header: {
                    Text("Units")
                }

                // Science
                Section("Science & Sources") {
                    NavigationLink {
                        SourcesListView()
                    } label: {
                        Label("Research Sources", systemImage: "book.fill")
                    }
                }

                // About
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                }

                // Danger zone
                Section {
                    Button("Generate New Plan", role: .destructive) {
                        regeneratePlan()
                    }
                } footer: {
                    Text("This will replace your current plan with a new one based on your updated settings.")
                }
            }
            .scrollContentBackground(.hidden)
            .themeBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Settings")
                        .font(.system(.headline, design: .rounded, weight: .semibold))
                }
            }
            .liquidGlassToolbar()
        }
    }

    private let kgToLbs: Double = 2.20462

    private func displayWeight(_ kg: Double?) -> String {
        guard let kg else { return "" }
        let value = user.usesMetric ? kg : kg * kgToLbs
        return String(format: "%.1f", value)
    }

    private func storeWeight(_ text: String) -> Double? {
        guard let value = Double(text) else { return nil }
        return user.usesMetric ? value : value / kgToLbs
    }

    private var benchBinding: Binding<String> {
        Binding(
            get: { displayWeight(user.benchPress1RM) },
            set: { user.benchPress1RM = storeWeight($0); try? modelContext.save() }
        )
    }
    private var squatBinding: Binding<String> {
        Binding(
            get: { displayWeight(user.squat1RM) },
            set: { user.squat1RM = storeWeight($0); try? modelContext.save() }
        )
    }
    private var deadliftBinding: Binding<String> {
        Binding(
            get: { displayWeight(user.deadlift1RM) },
            set: { user.deadlift1RM = storeWeight($0); try? modelContext.save() }
        )
    }
    private var bodyweightBinding: Binding<String> {
        Binding(
            get: { displayWeight(user.bodyweightKg) },
            set: { user.bodyweightKg = storeWeight($0); try? modelContext.save() }
        )
    }

    private var goalBodyweightBinding: Binding<String> {
        Binding(
            get: { displayWeight(user.goalBodyweightKg) },
            set: { user.goalBodyweightKg = storeWeight($0); try? modelContext.save() }
        )
    }
    private var goalBenchBinding: Binding<String> {
        Binding(
            get: { displayWeight(user.goalBenchPress1RM) },
            set: { user.goalBenchPress1RM = storeWeight($0); try? modelContext.save() }
        )
    }
    private var goalSquatBinding: Binding<String> {
        Binding(
            get: { displayWeight(user.goalSquat1RM) },
            set: { user.goalSquat1RM = storeWeight($0); try? modelContext.save() }
        )
    }
    private var goalDeadliftBinding: Binding<String> {
        Binding(
            get: { displayWeight(user.goalDeadlift1RM) },
            set: { user.goalDeadlift1RM = storeWeight($0); try? modelContext.save() }
        )
    }

    private func maxField(_ label: String, value: Binding<String>) -> some View {
        HStack {
            Text(label)
            Spacer()
            TextField("—", text: value)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 80)
            Text(user.usesMetric ? "kg" : "lbs")
                .foregroundStyle(.secondary)
        }
    }

    private func regeneratePlan() {
        // Deactivate current plan
        if let current = user.activePlan {
            current.isActive = false
        }

        let generator = PlanGenerator()
        let plan = generator.generatePlan(
            goal: user.fitnessGoal,
            experience: user.experienceLevel,
            equipment: user.equipmentTier,
            daysPerWeek: user.trainingDaysPerWeek,
            sessionMinutes: user.sessionDurationMinutes,
            context: modelContext,
            knownMaxes: user.hasAnyMaxes ? user.knownMaxes : nil
        )
        plan.user = user
        try? modelContext.save()

        // Auto-schedule first week
        let calendarVM = CalendarViewModel()
        calendarVM.generateWeekSchedule(from: plan, startDate: Date(), user: user, context: modelContext)
    }
}

// MARK: - Sources List

struct SourcesListView: View {
    var body: some View {
        List {
            Section("Position Stands") {
                sourceRow("ACSM 2009", "Progression Models in Resistance Training", "Ratamess et al.")
                sourceRow("NSCA Essentials", "Strength Training & Conditioning, 4th Ed.", "Haff & Triplett")
            }

            Section("Hypertrophy") {
                sourceRow("Schoenfeld 2017", "Dose-Response: Volume & Muscle Mass", "J Sports Sci")
                sourceRow("Baz-Valle 2022", "RT Volume Effects on Hypertrophy", "J Hum Kinet")
                sourceRow("Bernárdez-Vázquez 2022", "Umbrella Review: Hypertrophy Variables", "Front Sports Act Living")
            }

            Section("Strength & Periodization") {
                sourceRow("Harries 2015", "Linear vs Undulating Periodization", "J Strength Cond Res")
                sourceRow("Grgic 2017", "Periodization & Hypertrophy", "PeerJ")
                sourceRow("Moesgaard 2022", "Periodization Meta-Analysis", "Sports Med")
            }

            Section("Autoregulation") {
                sourceRow("Zourdos 2016", "Novel RIR-RPE Scale", "J Strength Cond Res")
                sourceRow("Helms 2016", "RIR-Based RPE Application", "Strength Cond J")
                sourceRow("Li 2025", "Autoregulation Network Meta-Analysis", "J Exercise Sci Fitness")
            }

            Section("Volume Landmarks") {
                sourceRow("Israetel 2021", "Scientific Principles of Hypertrophy Training", "Renaissance Periodization")
            }
        }
        .navigationTitle("Research Sources")
    }

    private func sourceRow(_ title: String, _ detail: String, _ journal: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.subheadline.weight(.medium))
            Text(detail)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(journal)
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 2)
    }
}
