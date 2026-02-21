import SwiftUI
import SwiftData

struct MainTabView: View {
    let user: UserProfile
    @State private var selectedTab = 0
    @State private var workoutViewModel = WorkoutViewModel()

    var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                Tab("Home", systemImage: "house.fill", value: 0) {
                    HomeView(user: user, workoutViewModel: workoutViewModel)
                }

                Tab("Calendar", systemImage: "calendar", value: 1) {
                    CalendarView(user: user, workoutViewModel: workoutViewModel)
                }

                Tab("Progress", systemImage: "chart.line.uptrend.xyaxis", value: 2) {
                    ProgressDashboardView(user: user)
                }

                Tab("Settings", systemImage: "gearshape.fill", value: 3) {
                    SettingsView(user: user)
                }
            }
            .liquidGlassTabBar()
            .tint(ThemeManager.shared.currentAccent)

            // Active workout overlay
            if workoutViewModel.isWorkoutActive {
                if let plan = user.activePlan {
                    ActiveWorkoutView(
                        viewModel: workoutViewModel,
                        plan: plan,
                        user: user
                    )
                    .transition(.move(edge: .bottom))
                }
            }
        }
        .animation(.easeInOut(duration: 0.3), value: workoutViewModel.isWorkoutActive)
    }
}
