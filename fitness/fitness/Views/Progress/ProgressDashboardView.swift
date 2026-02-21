import SwiftUI
import SwiftData
import Charts

struct ProgressDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    let user: UserProfile
    @State private var viewModel = ProgressViewModel()
    @State private var showWeighInSheet = false
    @State private var showLogRunSheet = false
    @State private var newWeight: String = ""
    @State private var selectedExercise: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Quick stats
                    quickStatsSection
                        .staggerIn(index: 0)

                    // Estimated 1RM
                    estimated1RMSection
                        .staggerIn(index: 1)

                    // 1RM Progress Chart
                    estimated1RMChartSection
                        .staggerIn(index: 2)

                    // VO2max
                    vo2MaxSection
                        .staggerIn(index: 3)

                    // Weight chart
                    weightChartSection
                        .staggerIn(index: 4)

                    // Volume chart
                    volumeChartSection
                        .staggerIn(index: 5)

                    // Recent workouts
                    recentWorkoutsSection
                        .staggerIn(index: 6)
                }
                .padding(.vertical)
            }
            .scrollContentBackground(.hidden)
            .themeBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Progress")
                        .font(.system(.headline, design: .rounded, weight: .semibold))
                }
            }
            .liquidGlassToolbar()
            .sheet(isPresented: $showWeighInSheet) {
                weighInSheet
                    .liquidGlassSheet()
            }
            .sheet(isPresented: $showLogRunSheet) {
                LogCardioSessionView(user: user)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showWeighInSheet = true
                    } label: {
                        Image(systemName: "scalemass.fill")
                    }
                }
            }
        }
    }

    // MARK: - Quick Stats

    private var quickStatsSection: some View {
        statsGrid
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatCard(
                title: "Workouts",
                value: "\(viewModel.totalWorkouts(user: user))",
                icon: "figure.strengthtraining.traditional"
            )
            StatCard(
                title: "This Week",
                value: "\(viewModel.sessionsThisWeek(user: user))",
                icon: "calendar"
            )
            StatCard(
                title: "Streak",
                value: "\(viewModel.currentStreak(user: user)) days",
                icon: "flame.fill",
                color: .orange
            )
            StatCard(
                title: "Latest Weight",
                value: latestWeightText,
                icon: "scalemass.fill"
            )
        }
        .padding(.horizontal)
    }

    private var latestWeightText: String {
        guard let latest = viewModel.recentWeighIns(user: user).first else { return "—" }
        return String(format: "%.1f kg", latest.weightKg)
    }

    // MARK: - Weight Chart

    private var weightChartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("BODY WEIGHT")
                    .sectionHeaderStyle()
                Spacer()
                timeRangePicker
            }
            .padding(.horizontal)

            let data = viewModel.weighInsForRange(user: user, range: viewModel.selectedTimeRange)
            if data.count >= 2 {
                Chart(data) { weighIn in
                    LineMark(
                        x: .value("Date", weighIn.date),
                        y: .value("Weight", weighIn.weightKg)
                    )
                    .foregroundStyle(ThemeManager.shared.currentAccent)
                    .interpolationMethod(.catmullRom)

                    AreaMark(
                        x: .value("Date", weighIn.date),
                        y: .value("Weight", weighIn.weightKg)
                    )
                    .foregroundStyle(
                        ThemeManager.shared.currentAccent.opacity(0.1)
                    )
                    .interpolationMethod(.catmullRom)

                    if let goalWeight = user.goalBodyweightKg {
                        RuleMark(y: .value("Goal", goalWeight))
                            .foregroundStyle(.green)
                            .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                            .annotation(position: .top, alignment: .trailing) {
                                Text("Goal")
                                    .font(.caption2)
                                    .foregroundStyle(.green)
                            }
                    }
                }
                .frame(height: 200)
                .padding(.horizontal)
            } else {
                ContentUnavailableView(
                    "Not Enough Data",
                    systemImage: "chart.line.uptrend.xyaxis",
                    description: Text("Log at least 2 weigh-ins to see your trend")
                )
                .frame(height: 200)
            }
        }
    }

    // MARK: - Volume Chart

    private var volumeChartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("WORKOUT VOLUME")
                .sectionHeaderStyle()
                .padding(.horizontal)

            let data = viewModel.volumeOverTime(user: user, range: viewModel.selectedTimeRange)
            if data.count >= 2 {
                Chart(data) { point in
                    BarMark(
                        x: .value("Date", point.date, unit: .day),
                        y: .value("Volume", point.volume)
                    )
                    .foregroundStyle(ThemeManager.shared.currentAccent.gradient)
                }
                .frame(height: 180)
                .padding(.horizontal)
            } else {
                ContentUnavailableView(
                    "No Workout Data",
                    systemImage: "chart.bar.fill",
                    description: Text("Complete workouts to see your volume trend")
                )
                .frame(height: 180)
            }
        }
    }

    // MARK: - Recent Workouts

    private var recentWorkoutsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("RECENT WORKOUTS")
                .sectionHeaderStyle()
                .padding(.horizontal)

            let sessions = viewModel.completedSessions(user: user).prefix(5)
            if sessions.isEmpty {
                ContentUnavailableView(
                    "No Workouts Yet",
                    systemImage: "figure.strengthtraining.traditional",
                    description: Text("Start your first workout to track progress")
                )
            } else {
                ForEach(Array(sessions)) { session in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(session.trainingDayLabel)
                                .font(AppFont.cardLabel)
                            Text(session.formattedDate)
                                .font(AppFont.unit)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(session.formattedDuration)
                                .font(AppFont.metric)
                                .contentTransition(.numericText())
                            Text("\(session.exerciseLogs.filter(\.isCompleted).count) exercises")
                                .font(AppFont.unit)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(12)
                    .background {
                        if #available(iOS 26.0, *) {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(.clear)
                        } else {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(ThemeManager.shared.cardBackground)
                        }
                    }
                    .liquidGlassCard(cornerRadius: 10)
                    .padding(.horizontal)
                }
            }
        }
    }

    // MARK: - Estimated 1RM

    private var estimated1RMSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("ESTIMATED 1RM")
                .sectionHeaderStyle()
                .padding(.horizontal)

            let maxes = viewModel.big3Maxes(user: user)
            if maxes.isEmpty {
                ContentUnavailableView(
                    "No Strength Data",
                    systemImage: "dumbbell.fill",
                    description: Text("Complete workouts to see estimated maxes")
                )
                .frame(height: 120)
            } else {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(maxes) { lift in
                        VStack(spacing: 4) {
                            Text(shortLiftName(lift.name))
                                .font(AppFont.unit)
                                .foregroundStyle(.secondary)
                            HStack(spacing: 2) {
                                Text("\(lift.estimated1RM, specifier: "%.0f")")
                                    .font(AppFont.hero(48))
                                    .contentTransition(.numericText())
                                Image(systemName: lift.trend == .up ? "arrow.up" : (lift.trend == .down ? "arrow.down" : "minus"))
                                    .font(.caption2)
                                    .foregroundStyle(lift.trend == .up ? .green : (lift.trend == .down ? .red : .secondary))
                            }
                            Text("kg")
                                .font(AppFont.unit)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    private func shortLiftName(_ name: String) -> String {
        switch name {
        case "Barbell Bench Press": return "Bench"
        case "Barbell Squat": return "Squat"
        case "Barbell Deadlift": return "Deadlift"
        default: return name
        }
    }

    // MARK: - 1RM Chart

    private var estimated1RMChartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("1RM PROGRESS")
                .sectionHeaderStyle()
                .padding(.horizontal)

            let lifts = ["Barbell Bench Press", "Barbell Squat", "Barbell Deadlift"]
            let allData = lifts.flatMap { name in
                viewModel.estimated1RMHistory(user: user, exerciseName: name)
            }

            if allData.count >= 2 {
                Chart {
                    ForEach(lifts, id: \.self) { name in
                        let history = viewModel.estimated1RMHistory(user: user, exerciseName: name)
                        ForEach(history) { point in
                            LineMark(
                                x: .value("Date", point.date),
                                y: .value("1RM", point.estimated1RM)
                            )
                            .foregroundStyle(by: .value("Lift", shortLiftName(name)))
                            .interpolationMethod(.catmullRom)
                        }
                    }

                    // Goal lines for each lift
                    if let goal = user.goalBenchPress1RM {
                        RuleMark(y: .value("Goal", goal))
                            .foregroundStyle(.blue)
                            .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                            .annotation(position: .top, alignment: .leading) {
                                Text("Bench Goal")
                                    .font(.caption2)
                                    .foregroundStyle(.blue)
                            }
                    }
                    if let goal = user.goalSquat1RM {
                        RuleMark(y: .value("Goal", goal))
                            .foregroundStyle(.green)
                            .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                            .annotation(position: .top, alignment: .center) {
                                Text("Squat Goal")
                                    .font(.caption2)
                                    .foregroundStyle(.green)
                            }
                    }
                    if let goal = user.goalDeadlift1RM {
                        RuleMark(y: .value("Goal", goal))
                            .foregroundStyle(.orange)
                            .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                            .annotation(position: .top, alignment: .trailing) {
                                Text("Deadlift Goal")
                                    .font(.caption2)
                                    .foregroundStyle(.orange)
                            }
                    }
                }
                .chartLegend(position: .bottom)
                .frame(height: 200)
                .padding(.horizontal)
            } else {
                ContentUnavailableView(
                    "Not Enough Data",
                    systemImage: "chart.line.uptrend.xyaxis",
                    description: Text("Log more workouts to see strength trends")
                )
                .frame(height: 150)
            }
        }
    }

    // MARK: - VO2max

    private var vo2MaxSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("CARDIO FITNESS")
                    .sectionHeaderStyle()
                Spacer()
                Button {
                    showLogRunSheet = true
                } label: {
                    Label("Log Run", systemImage: "figure.run")
                        .font(.subheadline)
                }
            }
            .padding(.horizontal)

            if let vo2 = viewModel.latestVO2Max(user: user) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(vo2, specifier: "%.1f")")
                        .font(AppFont.hero(56))
                        .foregroundStyle(ThemeManager.shared.currentAccent)
                        .contentTransition(.numericText())
                    Text("VO₂max")
                        .font(AppFont.unit)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(CardioSession.vo2MaxRating(vo2Max: vo2))
                        .font(AppFont.cardLabel)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(vo2RatingColor(vo2).opacity(0.15))
                        .foregroundStyle(vo2RatingColor(vo2))
                        .clipShape(Capsule())
                }
                .padding(.horizontal)

                // VO2max chart
                let vo2History = viewModel.vo2MaxHistory(user: user)
                if vo2History.count >= 2 {
                    Chart(vo2History) { point in
                        LineMark(
                            x: .value("Date", point.date),
                            y: .value("VO2max", point.vo2Max)
                        )
                        .foregroundStyle(.cyan)
                        .interpolationMethod(.catmullRom)

                        AreaMark(
                            x: .value("Date", point.date),
                            y: .value("VO2max", point.vo2Max)
                        )
                        .foregroundStyle(.cyan.opacity(0.1))
                        .interpolationMethod(.catmullRom)
                    }
                    .frame(height: 150)
                    .padding(.horizontal)
                }
            } else {
                ContentUnavailableView(
                    "No Cardio Data",
                    systemImage: "figure.run",
                    description: Text("Log a run to estimate your VO2max")
                )
                .frame(height: 120)
            }
        }
    }

    private func vo2RatingColor(_ vo2: Double) -> Color {
        switch vo2 {
        case 55...: return .green
        case 49..<55: return .blue
        case 43..<49: return .cyan
        case 37..<43: return .orange
        default: return .red
        }
    }

    // MARK: - Helpers

    private var timeRangePicker: some View {
        Picker("Range", selection: $viewModel.selectedTimeRange) {
            ForEach(ProgressViewModel.TimeRange.allCases, id: \.self) { range in
                Text(range.rawValue).tag(range)
            }
        }
        .pickerStyle(.segmented)
        .frame(width: 200)
        .sensoryFeedback(.selection, trigger: viewModel.selectedTimeRange)
    }

    // MARK: - Weigh-In Sheet

    private var weighInSheet: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("Log Weight")
                    .font(.title2.bold())

                TextField("Weight in kg", text: $newWeight)
                    .keyboardType(.decimalPad)
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    .multilineTextAlignment(.center)
                    .padding()
                    .background(ThemeManager.shared.tertiaryFill)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                Button {
                    if let weight = Double(newWeight), weight > 0 {
                        viewModel.addWeighIn(weightKg: weight, user: user, context: modelContext)
                        newWeight = ""
                        showWeighInSheet = false
                    }
                } label: {
                    Text("Save")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(ThemeManager.shared.currentAccent)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                Spacer()
            }
            .padding(24)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { showWeighInSheet = false }
                }
            }
        }
        .presentationDetents([.medium])
    }
}
