import Foundation
import SwiftData
import SwiftUI

@Observable
final class OnboardingViewModel {
    var currentStep: OnboardingStep = .language
    var selectedLanguage: AppLanguage = .english
    var selectedExperience: ExperienceLevel = .completeBeginner
    var selectedGoal: FitnessGoal = .buildMuscle
    var selectedEquipment: EquipmentTier = .fullGym
    var trainingDaysPerWeek: Int = 4
    var sessionDuration: Int = 60

    // Strength maxes (optional)
    var benchPressMax: String = ""
    var squatMax: String = ""
    var deadliftMax: String = ""
    var bodyweight: String = ""

    // Goal targets (optional)
    var goalBodyweight: String = ""
    var goalBenchPress: String = ""
    var goalSquat: String = ""
    var goalDeadlift: String = ""

    var generatedProfile: UserProfile?

    enum OnboardingStep: Int, CaseIterable {
        case language = 0
        case experience
        case goal
        case equipment
        case schedule
        case strengthProfile
        case goals
        case generating
        case welcome
        case complete

        var title: String {
            switch self {
            case .language: return String(localized: "onboarding.language", defaultValue: "Language")
            case .experience: return String(localized: "onboarding.experience", defaultValue: "Experience")
            case .goal: return String(localized: "onboarding.goal", defaultValue: "Your Goal")
            case .equipment: return String(localized: "onboarding.equipment", defaultValue: "Equipment")
            case .schedule: return String(localized: "onboarding.schedule", defaultValue: "Schedule")
            case .strengthProfile: return String(localized: "onboarding.strength", defaultValue: "Your Strength")
            case .goals: return String(localized: "onboarding.goals", defaultValue: "Your Goals")
            case .generating: return String(localized: "onboarding.generating", defaultValue: "Building Your Plan")
            case .welcome: return String(localized: "onboarding.welcome", defaultValue: "You're All Set")
            case .complete: return String(localized: "onboarding.complete", defaultValue: "Ready!")
            }
        }

        var progress: Double {
            Double(rawValue) / Double(OnboardingStep.allCases.count - 1)
        }
    }

    var canAdvance: Bool {
        true // all steps have defaults
    }

    var isLastInputStep: Bool {
        currentStep == .goals
    }

    func nextStep() {
        guard let next = OnboardingStep(rawValue: currentStep.rawValue + 1) else { return }
        withAnimation(.easeInOut(duration: 0.3)) {
            currentStep = next
        }
    }

    func previousStep() {
        guard let prev = OnboardingStep(rawValue: currentStep.rawValue - 1) else { return }
        withAnimation(.easeInOut(duration: 0.3)) {
            currentStep = prev
        }
    }

    var isFirstStep: Bool {
        currentStep == .language
    }

    func completeOnboarding(context: ModelContext) -> UserProfile {
        let profile = UserProfile(
            language: selectedLanguage,
            experienceLevel: selectedExperience,
            fitnessGoal: selectedGoal,
            equipmentTier: selectedEquipment,
            trainingDaysPerWeek: trainingDaysPerWeek,
            sessionDurationMinutes: sessionDuration
        )
        profile.hasCompletedOnboarding = true

        // Store maxes if provided
        if let bench = Double(benchPressMax), bench > 0 {
            profile.benchPress1RM = bench
        }
        if let squat = Double(squatMax), squat > 0 {
            profile.squat1RM = squat
        }
        if let deadlift = Double(deadliftMax), deadlift > 0 {
            profile.deadlift1RM = deadlift
        }
        if let bw = Double(bodyweight), bw > 0 {
            profile.bodyweightKg = bw
        }

        // Store goals if provided
        if let v = Double(goalBodyweight), v > 0 {
            profile.goalBodyweightKg = v
        }
        if let v = Double(goalBenchPress), v > 0 {
            profile.goalBenchPress1RM = v
        }
        if let v = Double(goalSquat), v > 0 {
            profile.goalSquat1RM = v
        }
        if let v = Double(goalDeadlift), v > 0 {
            profile.goalDeadlift1RM = v
        }

        context.insert(profile)

        // Generate plan
        let generator = PlanGenerator()
        let plan = generator.generatePlan(
            goal: selectedGoal,
            experience: selectedExperience,
            equipment: selectedEquipment,
            daysPerWeek: trainingDaysPerWeek,
            sessionMinutes: sessionDuration,
            context: context,
            knownMaxes: profile.hasAnyMaxes ? profile.knownMaxes : nil
        )
        plan.user = profile

        // Seed exercise templates
        ExerciseDatabase.shared.seedTemplates(into: context)

        try? context.save()
        generatedProfile = profile
        return profile
    }
}
