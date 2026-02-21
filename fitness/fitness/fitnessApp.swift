import SwiftUI
import SwiftData

@main
struct FitnessApp: App {
    @State private var hasCompletedOnboarding = false
    @State private var currentUser: UserProfile?

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            UserProfile.self,
            ExerciseTemplate.self,
            WorkoutPlan.self,
            TrainingDay.self,
            PlannedExercise.self,
            WorkoutSession.self,
            ExerciseLog.self,
            SetLog.self,
            WeighIn.self,
            CardioSession.self,
            ScheduledWorkout.self,
        ])
        let modelConfiguration = ModelConfiguration(isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView(hasCompletedOnboarding: $hasCompletedOnboarding, currentUser: $currentUser)
                .preferredColorScheme(ThemeManager.shared.isDarkMode ? .dark : .light)
                .tint(ThemeManager.shared.currentAccent)
                .onAppear {
                    loadUser()
                }
        }
        .modelContainer(sharedModelContainer)
    }

    private func loadUser() {
        let context = sharedModelContainer.mainContext
        let descriptor = FetchDescriptor<UserProfile>()
        if let user = try? context.fetch(descriptor).first {
            currentUser = user
            hasCompletedOnboarding = user.hasCompletedOnboarding

            // Restore theme
            if let theme = AppTheme(rawValue: user.themeRaw) {
                ThemeManager.shared.apply(theme: theme)
            } else if let accent = AccentColorOption(rawValue: user.accentColorRaw) {
                ThemeManager.shared.accentColor = accent
            }
        }
    }
}

// MARK: - Root View

struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @Binding var hasCompletedOnboarding: Bool
    @Binding var currentUser: UserProfile?

    var body: some View {
        Group {
            if hasCompletedOnboarding, let user = currentUser {
                MainTabView(user: user)
            } else {
                OnboardingContainerView(hasCompletedOnboarding: $hasCompletedOnboarding)
                    .onChange(of: hasCompletedOnboarding) { _, newValue in
                        if newValue {
                            // Fetch the newly created user
                            let descriptor = FetchDescriptor<UserProfile>()
                            currentUser = try? modelContext.fetch(descriptor).first
                        }
                    }
            }
        }
        .animation(.easeInOut(duration: 0.5), value: hasCompletedOnboarding)
    }
}
