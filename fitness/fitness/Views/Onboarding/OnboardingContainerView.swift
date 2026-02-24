import SwiftUI
import SwiftData

struct OnboardingContainerView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var viewModel: OnboardingViewModel
    @Binding var hasCompletedOnboarding: Bool

    var body: some View {
        VStack(spacing: 0) {
            if viewModel.currentStep != .welcome {
                // Progress bar
                ProgressView(value: viewModel.currentStep.progress)
                    .tint(ThemeManager.shared.currentAccent)
                    .padding(.horizontal)
                    .padding(.top, 8)

                // Step title
                Text(viewModel.currentStep.title)
                    .font(.title2.bold())
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.top, 16)
            }

            // Step content
            TabView(selection: $viewModel.currentStep) {
                LanguageStepView(viewModel: viewModel)
                    .tag(OnboardingViewModel.OnboardingStep.language)

                ExperienceStepView(viewModel: viewModel)
                    .tag(OnboardingViewModel.OnboardingStep.experience)

                GoalStepView(viewModel: viewModel)
                    .tag(OnboardingViewModel.OnboardingStep.goal)

                EquipmentStepView(viewModel: viewModel)
                    .tag(OnboardingViewModel.OnboardingStep.equipment)

                ScheduleStepView(viewModel: viewModel)
                    .tag(OnboardingViewModel.OnboardingStep.schedule)

                StrengthProfileStepView(viewModel: viewModel)
                    .tag(OnboardingViewModel.OnboardingStep.strengthProfile)

                GoalsStepView(viewModel: viewModel)
                    .tag(OnboardingViewModel.OnboardingStep.goals)

                GeneratingStepView(viewModel: viewModel)
                    .tag(OnboardingViewModel.OnboardingStep.generating)

                WelcomeStepView(viewModel: viewModel, hasCompletedOnboarding: $hasCompletedOnboarding)
                    .tag(OnboardingViewModel.OnboardingStep.welcome)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.3), value: viewModel.currentStep)

            // Navigation buttons
            if viewModel.currentStep != .generating && viewModel.currentStep != .welcome && viewModel.currentStep != .complete {
                HStack {
                    if !viewModel.isFirstStep {
                        Button {
                            viewModel.previousStep()
                        } label: {
                            HStack {
                                Image(systemName: "chevron.left")
                                Text(L("onboarding.back", defaultValue: "Back"))
                            }
                            .font(.body.weight(.medium))
                        }
                        .tint(.secondary)
                    }

                    Spacer()

                    Button {
                        if viewModel.isLastInputStep {
                            // Dismiss keyboard, generate plan, then show welcome
                            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                            viewModel.nextStep()
                            Task {
                                try? await Task.sleep(for: .seconds(1.5))
                                let _ = viewModel.completeOnboarding(context: modelContext)
                                // Auto-schedule first week
                                if let profile = viewModel.generatedProfile, let plan = profile.activePlan {
                                    let calendarVM = CalendarViewModel()
                                    calendarVM.generateWeekSchedule(from: plan, startDate: Date(), user: profile, context: modelContext)
                                }
                                viewModel.nextStep()
                            }
                        } else {
                            viewModel.nextStep()
                        }
                    } label: {
                        HStack {
                            Text(viewModel.isLastInputStep ? L("onboarding.generatePlan", defaultValue: "Generate Plan") : L("onboarding.next", defaultValue: "Next"))
                            Image(systemName: "chevron.right")
                        }
                        .font(.body.weight(.semibold))
                        .frame(minWidth: 120)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 24)
                        .background(ThemeManager.shared.currentAccent)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
        .themeBackground()
    }
}
