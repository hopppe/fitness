import Foundation
import SwiftData

@Observable
final class CalendarViewModel {
    var selectedDate = Date()
    var selectedMonth = Date()
    var showDaySheet = false

    // MARK: - Schedule Management

    func scheduleWorkout(_ trainingDay: TrainingDay, on date: Date, user: UserProfile, context: ModelContext) {
        // Remove existing schedule for that date
        removeSchedule(on: date, user: user, context: context)

        let scheduled = ScheduledWorkout(date: date, trainingDay: trainingDay)
        scheduled.user = user
        context.insert(scheduled)
        try? context.save()
        refreshNotifications(user: user)
    }

    func reschedule(_ workout: ScheduledWorkout, to newDate: Date, context: ModelContext) {
        workout.date = Calendar.current.startOfDay(for: newDate)
        try? context.save()
        if let user = workout.user {
            refreshNotifications(user: user)
        }
    }

    func removeSchedule(on date: Date, user: UserProfile, context: ModelContext) {
        let startOfDay = Calendar.current.startOfDay(for: date)
        if let existing = user.scheduledWorkouts.first(where: { Calendar.current.isDate($0.date, inSameDayAs: startOfDay) }) {
            context.delete(existing)
            try? context.save()
        }
    }

    func removeScheduledWorkout(_ workout: ScheduledWorkout, context: ModelContext) {
        let user = workout.user
        context.delete(workout)
        try? context.save()
        if let user {
            refreshNotifications(user: user)
        }
    }

    func generateWeekSchedule(from plan: WorkoutPlan, startDate: Date, user: UserProfile, context: ModelContext) {
        let sortedDays = plan.sortedTrainingDays
        var dayOffset = 0
        var assigned = 0

        // Spread training days across the week (skip rest days evenly)
        let totalDays = 7
        let trainingCount = sortedDays.count
        let gap = trainingCount > 0 ? max(1, totalDays / trainingCount) : 1

        for trainingDay in sortedDays {
            let date = Calendar.current.date(byAdding: .day, value: dayOffset, to: startDate)!
            scheduleWorkout(trainingDay, on: date, user: user, context: context)
            assigned += 1
            dayOffset += gap
        }
    }

    // MARK: - Queries

    func scheduledWorkout(on date: Date, user: UserProfile) -> ScheduledWorkout? {
        user.scheduledWorkouts.first { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }

    func scheduledWorkouts(in month: Date, user: UserProfile) -> [Date: ScheduledWorkout] {
        let cal = Calendar.current
        guard let range = cal.range(of: .day, in: .month, for: month) else { return [:] }
        let components = cal.dateComponents([.year, .month], from: month)

        var result: [Date: ScheduledWorkout] = [:]
        for workout in user.scheduledWorkouts {
            let wc = cal.dateComponents([.year, .month], from: workout.date)
            if wc.year == components.year && wc.month == components.month {
                let startOfDay = cal.startOfDay(for: workout.date)
                result[startOfDay] = workout
            }
        }
        return result
    }

    // MARK: - Notifications

    private func refreshNotifications(user: UserProfile) {
        guard user.notificationsEnabled else { return }
        NotificationManager.shared.scheduleWorkoutReminders(
            for: user.scheduledWorkouts.filter { !$0.isCompleted },
            hour: user.notificationTimeHour,
            minute: user.notificationTimeMinute
        )
    }
}
