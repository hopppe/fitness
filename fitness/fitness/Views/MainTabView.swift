import SwiftUI
import SwiftData

struct MainTabView: View {
    let user: UserProfile
    @State private var selectedTab = 0
    @State private var workoutViewModel = WorkoutViewModel()

    var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                HomeView(user: user, workoutViewModel: workoutViewModel)
                    .tabItem {
                        Label(L("tab.home", defaultValue: "Home"), systemImage: "house.fill")
                    }
                    .tag(0)

                CalendarView(user: user, workoutViewModel: workoutViewModel)
                    .tabItem {
                        Label(L("tab.calendar", defaultValue: "Calendar"), systemImage: "calendar")
                    }
                    .tag(1)

                ProgressDashboardView(user: user)
                    .tabItem {
                        Label(L("tab.progress", defaultValue: "Progress"), systemImage: "chart.line.uptrend.xyaxis")
                    }
                    .tag(2)

                SettingsView(user: user)
                    .tabItem {
                        Label(L("tab.settings", defaultValue: "Settings"), systemImage: "gearshape.fill")
                    }
                    .tag(3)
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
