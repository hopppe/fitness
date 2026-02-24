import SwiftUI
import SwiftData

struct CalendarView: View {
    let user: UserProfile
    @Bindable var workoutViewModel: WorkoutViewModel
    @State private var viewModel = CalendarViewModel()
    @Environment(\.modelContext) private var modelContext

    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible()), count: 7)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    monthHeader
                    weekdayHeader
                    monthGrid
                    upcomingSection
                }
                .padding()
            }
            .scrollContentBackground(.hidden)
            .themeBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(L("calendar.title", defaultValue: "Calendar"))
                        .font(.system(.headline, design: .rounded, weight: .semibold))
                }
            }
            .liquidGlassToolbar()
            .sheet(isPresented: $viewModel.showDaySheet) {
                CalendarDaySheet(
                    date: viewModel.selectedDate,
                    user: user,
                    viewModel: viewModel,
                    workoutViewModel: workoutViewModel
                )
                .presentationDetents([.medium])
                .liquidGlassSheet()
            }
        }
    }

    // MARK: - Month Header

    private var monthHeader: some View {
        HStack {
            Button {
                withAnimation { viewModel.selectedMonth = calendar.date(byAdding: .month, value: -1, to: viewModel.selectedMonth)! }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.title3.weight(.semibold))
            }

            Spacer()

            Text(viewModel.selectedMonth.formatted(.dateTime.month(.wide).year()))
                .font(.title3.weight(.bold))

            Spacer()

            Button {
                withAnimation { viewModel.selectedMonth = calendar.date(byAdding: .month, value: 1, to: viewModel.selectedMonth)! }
            } label: {
                Image(systemName: "chevron.right")
                    .font(.title3.weight(.semibold))
            }
        }
        .padding(.horizontal, 4)
    }

    // MARK: - Weekday Header

    private var weekdayHeader: some View {
        LazyVGrid(columns: columns, spacing: 8) {
            ForEach(calendar.shortWeekdaySymbols, id: \.self) { symbol in
                Text(symbol)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Month Grid

    private var monthGrid: some View {
        let dates = datesInMonth()
        let scheduled = viewModel.scheduledWorkouts(in: viewModel.selectedMonth, user: user)
        let sessions = sessionsInMonth(viewModel.selectedMonth)

        return LazyVGrid(columns: columns, spacing: 8) {
            ForEach(dates, id: \.self) { date in
                if let date {
                    let startOfDay = calendar.startOfDay(for: date)
                    dayCell(
                        date: date,
                        scheduled: scheduled[startOfDay],
                        hasSession: sessions.contains(startOfDay)
                    )
                } else {
                    Color.clear
                        .frame(height: 44)
                }
            }
        }
        .liquidGlassCard(tint: ThemeManager.shared.currentAccent.opacity(0.05), cornerRadius: 12)
        .padding(.vertical, 4)
    }

    /// Returns the set of start-of-day dates that have a completed session in this month.
    private func sessionsInMonth(_ month: Date) -> Set<Date> {
        let cal = calendar
        let components = cal.dateComponents([.year, .month], from: month)
        var dates = Set<Date>()
        for session in user.sessions where session.isCompleted {
            let sc = cal.dateComponents([.year, .month], from: session.startedAt)
            if sc.year == components.year && sc.month == components.month {
                dates.insert(cal.startOfDay(for: session.startedAt))
            }
        }
        return dates
    }

    private func dayCell(date: Date, scheduled: ScheduledWorkout?, hasSession: Bool) -> some View {
        let isToday = calendar.isDateInToday(date)
        let hasScheduled = scheduled != nil
        let isCompleted = (scheduled?.isCompleted ?? false) || hasSession

        return Button {
            viewModel.selectedDate = date
            viewModel.showDaySheet = true
        } label: {
            VStack(spacing: 2) {
                Text("\(calendar.component(.day, from: date))")
                    .font(.system(.body, design: .rounded, weight: isToday ? .bold : .regular))
                    .foregroundStyle(isToday ? ThemeManager.shared.currentAccent : .primary)

                Circle()
                    .fill(isCompleted ? Color.green : (hasScheduled ? ThemeManager.shared.currentAccent : Color.clear))
                    .frame(width: 6, height: 6)
            }
            .frame(height: 44)
            .frame(maxWidth: .infinity)
            .background {
                if isToday {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(ThemeManager.shared.currentAccent.opacity(0.15))
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Upcoming

    private var upcomingSection: some View {
        let upcoming = user.scheduledWorkouts
            .filter { $0.date >= calendar.startOfDay(for: Date()) && !$0.isCompleted }
            .sorted { $0.date < $1.date }
            .prefix(5)

        return Group {
            if !upcoming.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text(L("calendar.upcoming", defaultValue: "UPCOMING"))
                        .sectionHeaderStyle()

                    ForEach(Array(upcoming), id: \.id) { workout in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(workout.dayLabel)
                                    .font(.subheadline.weight(.medium))
                                Text(workout.date.formatted(date: .abbreviated, time: .omitted))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if calendar.isDateInToday(workout.date) {
                                Text(L("calendar.today", defaultValue: "Today"))
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(ThemeManager.shared.currentAccent)
                            }
                        }
                        .padding(12)
                        .liquidGlassCard(tint: ThemeManager.shared.currentAccent.opacity(0.05), cornerRadius: 10)
                    }
                }
            }
        }
    }

    // MARK: - Date Helpers

    private func datesInMonth() -> [Date?] {
        let components = calendar.dateComponents([.year, .month], from: viewModel.selectedMonth)
        guard let firstDay = calendar.date(from: components),
              let range = calendar.range(of: .day, in: .month, for: firstDay) else { return [] }

        let weekday = calendar.component(.weekday, from: firstDay)
        let leadingBlanks = weekday - calendar.firstWeekday
        let adjustedBlanks = leadingBlanks < 0 ? leadingBlanks + 7 : leadingBlanks

        var dates: [Date?] = Array(repeating: nil, count: adjustedBlanks)
        for day in range {
            var dc = components
            dc.day = day
            dates.append(calendar.date(from: dc))
        }
        return dates
    }
}
