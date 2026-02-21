import SwiftUI

// MARK: - Language Step

struct LanguageStepView: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            ForEach(AppLanguage.allCases) { lang in
                SelectionCard(
                    title: lang.displayName,
                    subtitle: lang == .arabic ? "Arabic (RTL)" : "English",
                    icon: lang == .arabic ? "globe.central.south.asia.fill" : "globe.americas.fill",
                    isSelected: viewModel.selectedLanguage == lang
                ) {
                    viewModel.selectedLanguage = lang
                }
            }
            Spacer()
        }
        .padding(.horizontal)
    }
}

// MARK: - Experience Step

struct ExperienceStepView: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(ExperienceLevel.allCases) { level in
                    SelectionCard(
                        title: level.displayName,
                        subtitle: level.subtitle,
                        icon: level.iconName,
                        isSelected: viewModel.selectedExperience == level
                    ) {
                        viewModel.selectedExperience = level
                    }
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
        }
    }
}

// MARK: - Goal Step

struct GoalStepView: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(FitnessGoal.allCases) { goal in
                    SelectionCard(
                        title: goal.displayName,
                        subtitle: goal.subtitle,
                        icon: goal.iconName,
                        isSelected: viewModel.selectedGoal == goal
                    ) {
                        viewModel.selectedGoal = goal
                    }
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
        }
    }
}

// MARK: - Equipment Step

struct EquipmentStepView: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(EquipmentTier.allCases) { tier in
                    SelectionCard(
                        title: tier.displayName,
                        subtitle: tier.subtitle,
                        icon: tier.iconName,
                        isSelected: viewModel.selectedEquipment == tier
                    ) {
                        viewModel.selectedEquipment = tier
                    }
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
        }
    }
}

// MARK: - Schedule Step

struct ScheduleStepView: View {
    @Bindable var viewModel: OnboardingViewModel
    @Namespace private var glassNamespace

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // Days per week
            VStack(spacing: 12) {
                Text("Training Days Per Week")
                    .font(.headline)

                daysPerWeekView
            }

            // Session duration
            VStack(spacing: 12) {
                Text("Session Duration")
                    .font(.headline)

                sessionDurationView
            }

            Spacer()
        }
        .padding(.horizontal)
    }
    
    @ViewBuilder
    private var daysPerWeekView: some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: 8) {
                HStack(spacing: 8) {
                    ForEach(2...7, id: \.self) { day in
                        dayButton(day: day)
                    }
                }
            }
        } else {
            HStack(spacing: 8) {
                ForEach(2...7, id: \.self) { day in
                    dayButtonFallback(day: day)
                }
            }
        }
    }
    
    @ViewBuilder
    private var sessionDurationView: some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: 12) {
                HStack(spacing: 12) {
                    ForEach([30, 45, 60, 90], id: \.self) { mins in
                        durationButton(minutes: mins)
                    }
                }
            }
        } else {
            HStack(spacing: 12) {
                ForEach([30, 45, 60, 90], id: \.self) { mins in
                    durationButtonFallback(minutes: mins)
                }
            }
        }
    }
    
    @available(iOS 26.0, *)
    private func dayButton(day: Int) -> some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                viewModel.trainingDaysPerWeek = day
            }
        } label: {
            Text("\(day)")
                .font(.title3.bold())
                .frame(width: 48, height: 48)
                .background(
                    viewModel.trainingDaysPerWeek == day ?
                    ThemeManager.shared.currentAccent : Color.clear
                )
                .foregroundStyle(viewModel.trainingDaysPerWeek == day ? .white : .primary)
        }
        .clipShape(Circle())
        .glassEffect(
            viewModel.trainingDaysPerWeek == day ?
                .regular.tint(ThemeManager.shared.currentAccent.opacity(0.3)).interactive() :
                .regular.interactive(),
            in: .circle
        )
        .glassEffectID("day-\(day)", in: glassNamespace)
    }
    
    private func dayButtonFallback(day: Int) -> some View {
        Button {
            viewModel.trainingDaysPerWeek = day
        } label: {
            Text("\(day)")
                .font(.title3.bold())
                .frame(width: 48, height: 48)
                .background(
                    viewModel.trainingDaysPerWeek == day ?
                    ThemeManager.shared.currentAccent : ThemeManager.shared.tertiaryFill
                )
                .foregroundStyle(viewModel.trainingDaysPerWeek == day ? .white : .primary)
                .clipShape(Circle())
        }
    }
    
    @available(iOS 26.0, *)
    private func durationButton(minutes: Int) -> some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                viewModel.sessionDuration = minutes
            }
        } label: {
            Text("\(minutes) min")
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    viewModel.sessionDuration == minutes ?
                    ThemeManager.shared.currentAccent : Color.clear
                )
                .foregroundStyle(viewModel.sessionDuration == minutes ? .white : .primary)
        }
        .clipShape(Capsule())
        .glassEffect(
            viewModel.sessionDuration == minutes ?
                .regular.tint(ThemeManager.shared.currentAccent.opacity(0.3)).interactive() :
                .regular.interactive(),
            in: .capsule
        )
        .glassEffectID("duration-\(minutes)", in: glassNamespace)
    }
    
    private func durationButtonFallback(minutes: Int) -> some View {
        Button {
            viewModel.sessionDuration = minutes
        } label: {
            Text("\(minutes) min")
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    viewModel.sessionDuration == minutes ?
                    ThemeManager.shared.currentAccent : ThemeManager.shared.tertiaryFill
                )
                .foregroundStyle(viewModel.sessionDuration == minutes ? .white : .primary)
                .clipShape(Capsule())
        }
    }
}

// MARK: - Strength Profile Step

struct StrengthProfileStepView: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Enter your known or estimated maxes")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Text("Skip any you don't know — we'll estimate from your workouts")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)

                // Bodyweight
                maxInputField(
                    title: "Bodyweight",
                    icon: "scalemass.fill",
                    value: $viewModel.bodyweight,
                    unit: "kg"
                )

                Divider()

                // Big 3
                maxInputField(
                    title: "Bench Press",
                    icon: "figure.strengthtraining.traditional",
                    value: $viewModel.benchPressMax,
                    unit: "kg",
                    hint: "1RM or best estimate"
                )

                maxInputField(
                    title: "Squat",
                    icon: "figure.strengthtraining.functional",
                    value: $viewModel.squatMax,
                    unit: "kg",
                    hint: "1RM or best estimate"
                )

                maxInputField(
                    title: "Deadlift",
                    icon: "figure.strengthtraining.traditional",
                    value: $viewModel.deadliftMax,
                    unit: "kg",
                    hint: "1RM or best estimate"
                )

                // Show estimated other lifts if they entered bench
                if let bench = Double(viewModel.benchPressMax), bench > 0 {
                    estimatedLiftsPreview(bench: bench)
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
        }
    }

    private func maxInputField(title: String, icon: String, value: Binding<String>, unit: String, hint: String = "") -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: icon)
                .font(.subheadline.weight(.medium))

            HStack {
                TextField("—", text: value)
                    .keyboardType(.decimalPad)
                    .font(.system(.title2, design: .rounded, weight: .bold))
                    .frame(maxWidth: 120)
                    .multilineTextAlignment(.center)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 16)
                    .background(ThemeManager.shared.tertiaryFill)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                Text(unit)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Spacer()

                if !hint.isEmpty {
                    Text(hint)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
        }
    }

    private func estimatedLiftsPreview(bench: Double) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Estimated from your bench press:")
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)

            let maxes = StrengthEstimator.KnownMaxes(benchPress: bench, squat: nil, deadlift: nil)
            let estimates: [(String, Double?)] = [
                ("Overhead Press", StrengthEstimator.estimate1RM(for: "Overhead Press", from: maxes)),
                ("Barbell Row", StrengthEstimator.estimate1RM(for: "Barbell Row", from: maxes)),
                ("Dumbbell Bench Press", StrengthEstimator.estimate1RM(for: "Dumbbell Bench Press", from: maxes)),
            ]

            ForEach(estimates.compactMap { name, val -> (String, Double)? in
                guard let v = val else { return nil }
                return (name, v)
            }, id: \.0) { name, value in
                HStack {
                    Text(name)
                        .font(.caption)
                    Spacer()
                    Text("~\(String(format: "%.1f", value)) kg")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(ThemeManager.shared.currentAccent)
                }
            }
        }
        .padding(12)
        .background {
            RoundedRectangle(cornerRadius: 10)
                .fill(ThemeManager.shared.currentAccent.opacity(0.08))
        }
    }
}

// MARK: - Goals Step

struct GoalsStepView: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Set targets to track your progress toward")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Text("All fields are optional — you can set or change these later in Settings")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)

                goalInputField(
                    title: "Goal Bodyweight",
                    icon: "scalemass.fill",
                    value: $viewModel.goalBodyweight,
                    unit: "kg"
                )

                Divider()

                goalInputField(
                    title: "Goal Bench Press",
                    icon: "figure.strengthtraining.traditional",
                    value: $viewModel.goalBenchPress,
                    unit: "kg",
                    hint: "1RM target"
                )

                goalInputField(
                    title: "Goal Squat",
                    icon: "figure.strengthtraining.functional",
                    value: $viewModel.goalSquat,
                    unit: "kg",
                    hint: "1RM target"
                )

                goalInputField(
                    title: "Goal Deadlift",
                    icon: "figure.strengthtraining.traditional",
                    value: $viewModel.goalDeadlift,
                    unit: "kg",
                    hint: "1RM target"
                )
            }
            .padding(.horizontal)
            .padding(.top, 8)
        }
    }

    private func goalInputField(title: String, icon: String, value: Binding<String>, unit: String, hint: String = "") -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: icon)
                .font(.subheadline.weight(.medium))

            HStack {
                TextField("—", text: value)
                    .keyboardType(.decimalPad)
                    .font(.system(.title2, design: .rounded, weight: .bold))
                    .frame(maxWidth: 120)
                    .multilineTextAlignment(.center)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 16)
                    .background(ThemeManager.shared.tertiaryFill)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                Text(unit)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Spacer()

                if !hint.isEmpty {
                    Text(hint)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
        }
    }
}

// MARK: - Generating Step

struct GeneratingStepView: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            ProgressView()
                .scaleEffect(1.5)

            Text("Building your personalized plan...")
                .font(.title3)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 8) {
                Label("Analyzing your goal", systemImage: "checkmark.circle.fill")
                Label("Selecting exercises for your equipment", systemImage: "checkmark.circle.fill")
                Label("Optimizing sets & reps from research", systemImage: "checkmark.circle.fill")
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .padding(.top, 16)

            Spacer()
        }
        .padding(.horizontal)
    }
}

// MARK: - Welcome Step

struct WelcomeStepView: View {
    @Bindable var viewModel: OnboardingViewModel
    @Binding var hasCompletedOnboarding: Bool

    private var plan: WorkoutPlan? {
        viewModel.generatedProfile?.activePlan
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                // Hero
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(ThemeManager.shared.currentAccent)

                    Text("Your Plan is Ready")
                        .font(.system(size: 26, weight: .bold, design: .rounded))

                    Text("Built from peer-reviewed research to match your goals")
                        .font(AppFont.cardLabel)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 16)

                // Plan summary card
                if let plan {
                    VStack(spacing: 12) {
                        Text(plan.name)
                            .font(.system(.title3, design: .rounded, weight: .semibold))

                        HStack(spacing: 20) {
                            planBadge(icon: "calendar", text: "\(plan.daysPerWeek)x/week")
                            planBadge(icon: "rectangle.split.3x1", text: plan.splitType.displayName)
                            planBadge(icon: "clock", text: "\(plan.mesocycleLengthWeeks) weeks")
                        }

                        if !plan.trainingDays.isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                ForEach(plan.trainingDays.sorted(by: { $0.dayIndex < $1.dayIndex })) { day in
                                    HStack {
                                        Text(day.label.displayName)
                                            .font(AppFont.cardLabel)
                                        Spacer()
                                        Text("\(day.exercises.count) exercises")
                                            .font(AppFont.unit)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .padding(.top, 4)
                        }
                    }
                    .padding(16)
                    .background {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(ThemeManager.shared.cardBackground)
                    }
                }

                // Weekly schedule preview
                if let profile = viewModel.generatedProfile {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("YOUR WEEK")
                            .sectionHeaderStyle()

                        let cal = Calendar.current
                        let today = cal.startOfDay(for: Date())

                        HStack(spacing: 6) {
                            ForEach(0..<7, id: \.self) { offset in
                                let date = cal.date(byAdding: .day, value: offset, to: today)!
                                let scheduled = profile.scheduledWorkouts.first {
                                    cal.isDate($0.date, inSameDayAs: date)
                                }
                                VStack(spacing: 6) {
                                    Text(date.formatted(.dateTime.weekday(.narrow)))
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)

                                    Text(date.formatted(.dateTime.day()))
                                        .font(AppFont.cardLabel)

                                    if let scheduled {
                                        Circle()
                                            .fill(ThemeManager.shared.currentAccent)
                                            .frame(width: 6, height: 6)
                                        Text(scheduled.dayLabel)
                                            .font(.system(size: 8, weight: .medium, design: .rounded))
                                            .foregroundStyle(ThemeManager.shared.currentAccent)
                                            .lineLimit(1)
                                    } else {
                                        Circle()
                                            .fill(Color.clear)
                                            .frame(width: 6, height: 6)
                                        Text("Rest")
                                            .font(.system(size: 8, weight: .medium, design: .rounded))
                                            .foregroundStyle(.tertiary)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                        .padding(12)
                        .background {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(ThemeManager.shared.cardBackground)
                        }
                    }
                }

                // How to use tips
                VStack(alignment: .leading, spacing: 16) {
                    Text("HOW IT WORKS")
                        .sectionHeaderStyle()

                    tipRow(icon: "play.circle.fill", color: .green,
                           title: "Start a Workout",
                           detail: "Tap the quick-start card on the Home tab to begin today's session")

                    tipRow(icon: "chart.line.uptrend.xyaxis", color: .blue,
                           title: "Track Progress",
                           detail: "Your estimated 1RM, volume, and body weight are tracked automatically")

                    tipRow(icon: "arrow.up.right.circle.fill", color: .orange,
                           title: "Auto Progression",
                           detail: "Hit your reps and RPE targets, and the app increases weight for you next session")

                    tipRow(icon: "arrow.triangle.2.circlepath.circle.fill", color: .purple,
                           title: "Deload Weeks",
                           detail: "Every few weeks, volume drops automatically so you recover and grow")
                }

                Spacer(minLength: 20)
            }
            .padding(.horizontal, 24)
        }
        .safeAreaInset(edge: .bottom) {
            Button {
                withAnimation {
                    hasCompletedOnboarding = true
                }
            } label: {
                Text("Let's Go")
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(ThemeManager.shared.currentAccent)
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
    }

    private func planBadge(icon: String, text: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(ThemeManager.shared.currentAccent)
            Text(text)
                .font(AppFont.unit)
                .foregroundStyle(.secondary)
        }
    }

    private func tipRow(icon: String, color: Color, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AppFont.cardLabel)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
