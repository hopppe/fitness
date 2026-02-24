import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    let user: UserProfile
    @Bindable var workoutViewModel: WorkoutViewModel
    @Namespace private var glassNamespace

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Greeting
                    greetingSection
                        .staggerIn(index: 0)

                    // Quick start workout with glass effect
                    if let plan = user.activePlan {
                        quickStartSection(plan: plan, scheduledToday: todaysScheduledWorkout)
                            .staggerIn(index: 1)
                    }

                    // Weekly overview with glass container
                    weeklyOverview
                        .staggerIn(index: 2)

                    // Active plan summary
                    if let plan = user.activePlan {
                        planSummaryCard(plan: plan)
                            .staggerIn(index: 3)
                    }
                }
                .padding(.vertical)
            }
            .scrollContentBackground(.hidden)
            .themeBackground()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: - Greeting

    private var greetingSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(greetingText)
                .font(.system(size: 22, weight: .bold, design: .rounded))
            Text(motivationText)
                .font(AppFont.cardLabel)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal)
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return L("home.greeting.morning", defaultValue: "Good Morning")
        case 12..<17: return L("home.greeting.afternoon", defaultValue: "Good Afternoon")
        default: return L("home.greeting.evening", defaultValue: "Good Evening")
        }
    }

    private var motivationText: String {
        if let plan = user.activePlan {
            if plan.isDeloadWeek {
                return L("home.deloadWeek", defaultValue: "Deload week — recover and come back stronger")
            }
            return "Week \(plan.currentWeek) of \(plan.mesocycleLengthWeeks) — let's go"
        }
        return L("home.readyToTrain", defaultValue: "Ready to train?")
    }

    private var todaysScheduledWorkout: ScheduledWorkout? {
        user.scheduledWorkouts.first { Calendar.current.isDateInToday($0.date) && !$0.isCompleted }
    }

    // MARK: - Quick Start

    private func quickStartSection(plan: WorkoutPlan, scheduledToday: ScheduledWorkout?) -> some View {
        VStack(spacing: 12) {
            if let today = scheduledToday?.trainingDay ?? plan.todaysTrainingDay {
                Button {
                    workoutViewModel.startWorkout(from: today, plan: plan, context: modelContext)
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(L("home.todaysWorkout", defaultValue: "Today's Workout"))
                                .font(AppFont.cardLabel)
                                .foregroundStyle(.white.opacity(0.8))
                            Text(today.label.displayName)
                                .font(.title2.bold())
                                .foregroundStyle(.white)
                            Text("\(today.exercises.count) \(L("home.exercises", defaultValue: "exercises"))")
                                .font(AppFont.unit)
                                .foregroundStyle(.white.opacity(0.7))
                        }
                        Spacer()
                        Image(systemName: "play.circle.fill")
                            .font(.system(size: 44))
                            .foregroundStyle(.white)
                            .symbolEffect(.pulse)
                    }
                    .padding(20)
                    .background {
                        if #available(iOS 26.0, *) {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(ThemeManager.shared.currentAccent.gradient)
                        } else {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(ThemeManager.shared.currentAccent.gradient)
                        }
                    }
                }
                .buttonStyle(.plain)
                .liquidGlassCard(
                    tint: ThemeManager.shared.currentAccent.opacity(0.3),
                    interactive: true,
                    cornerRadius: 16
                )

                Button {
                    workoutViewModel.showEquipmentPicker = true
                } label: {
                    Label(L("home.noGym", defaultValue: "No gym? Adapt workout"), systemImage: "arrow.triangle.swap")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(ThemeManager.shared.currentAccent)
                }
                .sheet(isPresented: $workoutViewModel.showEquipmentPicker) {
                    AdaptEquipmentSheet(
                        trainingDay: today,
                        plan: plan,
                        user: user,
                        workoutViewModel: workoutViewModel
                    )
                }
            }
        }
        .padding(.horizontal)
    }

    // MARK: - Weekly Overview

    private var weeklyOverview: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L("home.thisWeek", defaultValue: "THIS WEEK"))
                .sectionHeaderStyle()
                .padding(.horizontal)

            let startOfWeek = Calendar.current.dateInterval(of: .weekOfYear, for: Date())?.start ?? Date()
            let sessionsThisWeek = user.sessions.filter { $0.isCompleted && $0.startedAt >= startOfWeek }.count
            let target = user.trainingDaysPerWeek

            weekDayCirclesView(startOfWeek: startOfWeek)

            Text("\(sessionsThisWeek)/\(target) \(L("home.workouts", defaultValue: "workouts"))")
                .font(AppFont.unit)
                .foregroundStyle(.secondary)
                .padding(.horizontal)
        }
    }

    @ViewBuilder
    private func weekDayCirclesView(startOfWeek: Date) -> some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: 8) {
                HStack(spacing: 8) {
                    ForEach(0..<7, id: \.self) { dayOffset in
                        weekDayCircle(
                            startOfWeek: startOfWeek,
                            dayOffset: dayOffset,
                            id: "day-\(dayOffset)"
                        )
                    }
                }
                .padding(.horizontal)
            }
        } else {
            HStack(spacing: 8) {
                ForEach(0..<7, id: \.self) { dayOffset in
                    weekDayCircleFallback(
                        startOfWeek: startOfWeek,
                        dayOffset: dayOffset
                    )
                }
            }
            .padding(.horizontal)
        }
    }

    @available(iOS 26.0, *)
    private func weekDayCircle(startOfWeek: Date, dayOffset: Int, id: String) -> some View {
        let date = Calendar.current.date(byAdding: .day, value: dayOffset, to: startOfWeek)!
        let hasWorkout = user.sessions.contains { session in
            session.isCompleted && Calendar.current.isDate(session.startedAt, inSameDayAs: date)
        }
        let isToday = Calendar.current.isDateInToday(date)

        return VStack(spacing: 4) {
            Text(date.formatted(.dateTime.weekday(.narrow)))
                .font(.caption2)
                .foregroundStyle(.secondary)

            ZStack {
                Circle()
                    .fill(hasWorkout ? ThemeManager.shared.currentAccent :
                            (isToday ? ThemeManager.shared.tertiaryFill : Color.clear))
                    .frame(width: 32, height: 32)
                    .overlay {
                        if hasWorkout {
                            Image(systemName: "checkmark")
                                .font(.caption.bold())
                                .foregroundStyle(.white)
                                .symbolEffect(.bounce)
                        } else if isToday {
                            Circle()
                                .strokeBorder(ThemeManager.shared.currentAccent, lineWidth: 2)
                        }
                    }
            }
            .glassEffect(
                .regular.interactive(),
                in: .circle
            )
            .glassEffectID(id, in: glassNamespace)
        }
        .frame(maxWidth: .infinity)
    }

    private func weekDayCircleFallback(startOfWeek: Date, dayOffset: Int) -> some View {
        let date = Calendar.current.date(byAdding: .day, value: dayOffset, to: startOfWeek)!
        let hasWorkout = user.sessions.contains { session in
            session.isCompleted && Calendar.current.isDate(session.startedAt, inSameDayAs: date)
        }
        let isToday = Calendar.current.isDateInToday(date)

        return VStack(spacing: 4) {
            Text(date.formatted(.dateTime.weekday(.narrow)))
                .font(.caption2)
                .foregroundStyle(.secondary)

            Circle()
                .fill(hasWorkout ? ThemeManager.shared.currentAccent :
                        (isToday ? ThemeManager.shared.tertiaryFill : Color.clear))
                .frame(width: 32, height: 32)
                .overlay {
                    if hasWorkout {
                        Image(systemName: "checkmark")
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                    } else if isToday {
                        Circle()
                            .strokeBorder(ThemeManager.shared.currentAccent, lineWidth: 2)
                    }
                }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Plan Summary

    private func planSummaryCard(plan: WorkoutPlan) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(L("home.currentPlan", defaultValue: "CURRENT PLAN"))
                    .sectionHeaderStyle()
                Spacer()
                NavigationLink {
                    PlanDetailView(plan: plan, user: user, workoutViewModel: workoutViewModel)
                } label: {
                    Text(L("home.details", defaultValue: "Details"))
                        .font(.caption.weight(.medium))
                        .foregroundStyle(ThemeManager.shared.currentAccent)
                }
            }

            Text(plan.name)
                .font(AppFont.cardLabel)

            planInfoBadgesView(plan: plan)
        }
        .padding(16)
        .background {
            if #available(iOS 26.0, *) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(.clear)
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(ThemeManager.shared.cardBackground)
            }
        }
        .liquidGlassCard(tint: ThemeManager.shared.currentAccent.opacity(0.05), cornerRadius: 12)
        .padding(.horizontal)
    }

    @ViewBuilder
    private func planInfoBadgesView(plan: WorkoutPlan) -> some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: 16) {
                HStack(spacing: 16) {
                    planInfoBadge(
                        icon: "calendar",
                        text: "\(plan.daysPerWeek)x/week",
                        id: "badge-days"
                    )
                    planInfoBadge(
                        icon: "rectangle.split.3x1",
                        text: plan.splitType.displayName,
                        id: "badge-split"
                    )
                    planInfoBadge(
                        icon: "arrow.triangle.2.circlepath",
                        text: "Week \(plan.currentWeek)",
                        id: "badge-week"
                    )
                }
            }
        } else {
            HStack(spacing: 16) {
                Label("\(plan.daysPerWeek)x/week", systemImage: "calendar")
                Label(plan.splitType.displayName, systemImage: "rectangle.split.3x1")
                Label("Week \(plan.currentWeek)", systemImage: "arrow.triangle.2.circlepath")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }

    @available(iOS 26.0, *)
    private func planInfoBadge(icon: String, text: String, id: String) -> some View {
        Label(text, systemImage: icon)
            .font(.caption)
            .foregroundStyle(.secondary)
            .glassEffect(.regular, in: .capsule)
            .glassEffectID(id, in: glassNamespace)
    }
}
