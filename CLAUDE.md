# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

iOS fitness app built with SwiftUI + SwiftData. Research-backed workout programming for young men (16-35). Bilingual (English/Arabic), iOS 26 liquid glass design with iOS 17 fallback. Local-only for V1.

## Build & Test

```bash
# Build
xcodebuild -project fitness/fitness.xcodeproj -scheme fitness -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build

# Run tests
xcodebuild -project fitness/fitness.xcodeproj -scheme fitness -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test
```

## Architecture

- **MVVM** with SwiftUI + SwiftData
- **Entry point**: `fitness/fitness/fitnessApp.swift` — ModelContainer with all models, onboarding state management
- **@Observable ViewModels** (not ObservableObject) — OnboardingViewModel, WorkoutViewModel, ProgressViewModel

### File Structure

```
fitness/fitness/
├── fitnessApp.swift              # App entry, ModelContainer, RootView
├── Models/
│   ├── Enums/                    # FitnessGoal, ExperienceLevel, EquipmentTier, MuscleGroup, MovementPattern, TrainingEnums
│   ├── UserProfile.swift         # User settings and relationships
│   ├── ExerciseTemplate.swift    # Exercise definitions (from JSON)
│   ├── WorkoutPlan.swift         # Generated plan with mesocycle tracking
│   ├── TrainingDay.swift         # Day within a plan (e.g., Upper A)
│   ├── PlannedExercise.swift     # Prescribed exercise with sets/reps/RPE
│   ├── WorkoutSession.swift      # Active/completed workout log
│   ├── ExerciseLog.swift         # Per-exercise log within a session
│   ├── SetLog.swift              # Individual set data (weight, reps, RPE)
│   └── WeighIn.swift             # Body weight tracking
├── Views/
│   ├── HomeView.swift            # Dashboard with quick-start workout
│   ├── MainTabView.swift         # Tab navigation (Home, Exercises, Progress, Settings)
│   ├── Onboarding/               # Step-by-step onboarding flow
│   ├── Workout/                  # Active workout tracker, exercise cards
│   ├── Progress/                 # Charts, stats, weigh-in tracking
│   ├── Plans/                    # Plan detail and training day views
│   ├── ExerciseLibrary/          # Searchable exercise browser
│   ├── Settings/                 # Profile, theme, sources
│   └── Components/               # Reusable cards (SelectionCard, StatCard)
├── ViewModels/                   # OnboardingVM, WorkoutVM, ProgressVM
├── Theme/
│   ├── ThemeManager.swift        # Accent colors (green/blue/orange), dark mode
│   └── LiquidGlass.swift         # iOS 26 glass effects with fallback
├── Services/
│   ├── ExerciseDatabase.swift    # JSON exercise loader + queries
│   ├── PlanGenerator.swift       # Algorithmic plan generation (ACSM/NSCA tables)
│   └── ProgressionEngine.swift   # Double progression, deload detection, 1RM, RPE adjustment
└── Resources/
    └── ExerciseData.json         # Exercise library (name, muscles, equipment, instructions, Arabic)
```

### Key Patterns

- **Enums store raw strings in SwiftData** — models use `fooRaw: String` with computed `foo: EnumType` properties since SwiftData doesn't natively support enums
- **Volume landmarks** are on `MuscleGroup` enum (MEV/MAV/MRV from RP research)
- **Plan generation** uses a decision tree: goal + experience → split type → periodization → volume → exercises → rest/RPE
- **Exercise selection** follows NSCA ordering: compounds before isolation, large muscles before small
- **Theme** uses `@Observable ThemeManager.shared` singleton — not environment-based
- **Liquid glass** checks `#available(iOS 26.0, *)` and falls back to `.ultraThinMaterial`

## Docs

- `docs/APP_SPEC.md` — Full product specification
- `docs/DECISIONS_LOG.md` — Architecture decisions
- `docs/research/` — 6 research documents with peer-reviewed citations (hypertrophy, strength, fat loss, endurance, programming matrices, branding)
