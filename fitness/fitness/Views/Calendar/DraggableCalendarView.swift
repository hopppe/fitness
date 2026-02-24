import SwiftUI
import SwiftData

struct DraggableCalendarView: View {
    let user: UserProfile
    @Bindable var viewModel: CalendarViewModel
    @Environment(\.modelContext) private var modelContext

    private let calendar = Calendar.current

    private var weekDates: [Date] {
        let start = calendar.dateInterval(of: .weekOfYear, for: viewModel.selectedDate)?.start ?? viewModel.selectedDate
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L("calendar.weekView", defaultValue: "WEEK VIEW"))
                .sectionHeaderStyle()

            HStack(spacing: 6) {
                ForEach(weekDates, id: \.self) { date in
                    weekDayColumn(date: date)
                }
            }
        }
        .padding(.horizontal)
    }

    private func weekDayColumn(date: Date) -> some View {
        let workout = viewModel.scheduledWorkout(on: date, user: user)
        let isToday = calendar.isDateInToday(date)

        return VStack(spacing: 6) {
            Text(date.formatted(.dateTime.weekday(.narrow)))
                .font(.caption2.weight(.medium))
                .foregroundStyle(isToday ? ThemeManager.shared.currentAccent : .secondary)

            Text("\(calendar.component(.day, from: date))")
                .font(.caption.weight(isToday ? .bold : .regular))

            if let workout {
                workoutChip(workout)
                    .draggable(workout.id.uuidString)
            } else {
                Color.clear
                    .frame(height: 40)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background {
            RoundedRectangle(cornerRadius: 8)
                .fill(isToday ? ThemeManager.shared.currentAccent.opacity(0.08) : Color.clear)
        }
        .dropDestination(for: String.self) { items, _ in
            guard let idString = items.first,
                  let droppedId = UUID(uuidString: idString),
                  let workout = user.scheduledWorkouts.first(where: { $0.id == droppedId }) else { return false }
            viewModel.reschedule(workout, to: date, context: modelContext)
            return true
        }
    }

    private func workoutChip(_ workout: ScheduledWorkout) -> some View {
        Text(workout.trainingDay?.label.shortName ?? "?")
            .font(.system(size: 10, weight: .semibold, design: .rounded))
            .foregroundStyle(.white)
            .padding(.horizontal, 6)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity)
            .background {
                RoundedRectangle(cornerRadius: 6)
                    .fill(workout.isCompleted ? Color.green : ThemeManager.shared.currentAccent)
            }
    }
}
