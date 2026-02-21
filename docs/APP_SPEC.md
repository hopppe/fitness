# Fitness App - Product Specification

## Overview

A clean, minimalistic iOS fitness app built for young men getting into weightlifting and experienced lifters who want structured, research-backed programming without the guesswork. Local-first, bilingual (English/Arabic), designed for iOS 26 with liquid glass aesthetics.

---

## Target Audience

- **Primary:** Young men (18-30) new to weightlifting who don't know what to do
- **Secondary:** Experienced lifters who want to follow a plan that tracks and adjusts automatically
- Both groups want minimal friction during workouts

---

## Tech Stack

- **Framework:** SwiftUI (iOS 26 liquid glass, backwards compatible)
- **Persistence:** SwiftData (local-only for V1)
- **Architecture:** MVVM
- **Localization:** English + Arabic (RTL support)
- **Min Target:** TBD (iOS 17? iOS 18?) — built for iOS 26

---

## Design System

### Liquid Glass
- Full iOS 26 liquid glass treatment on cards, navigation, sheets
- Translucent materials, vibrancy, depth effects
- Graceful fallback on older iOS versions

### Themes
- Light / Dark mode
- Accent color options: Green, Blue, Orange
- Architected for easy theme additions (theme protocol/config)

### Principles
- Professional, minimalistic
- Information density without clutter
- Large, glanceable text during active workout
- One-hand friendly interaction

---

## Core Features (V1)

### 1. Onboarding Flow

**Step-by-step guided setup:**

1. **Language Selection** — English / Arabic
2. **Experience Level** — Research-based tiers (TBD from research, likely: Complete Beginner / Some Experience / Intermediate / Advanced)
3. **Goal Selection** — With visual body type examples:
   - Build Muscle (hypertrophy)
   - Get Lean / Toned (recomposition)
   - Build Strength (powerlifting focus)
   - Lose Weight (fat loss)
   - General Fitness / Endurance
4. **Training Preferences:**
   - Equipment access (multi-select, affects exercise selection):
     - Full Gym (barbells, dumbbells, cables, machines)
     - Home Gym (dumbbells, bench, pull-up bar)
     - Minimal Equipment (resistance bands, bodyweight)
     - Bodyweight Only
     - Custom (user picks specific equipment they have)
   - Available training days per week (user picks 2-7)
   - Session duration preference (30/45/60/90 min)
5. **Body Type Goal Visuals** — Silhouette/physique examples showing realistic outcomes for each goal
6. **Plan Generation** — Algorithm selects best-fit template based on inputs

### 2. Workout Tracker (Core UX)

The main screen during a workout. This is the most critical UX in the app.

**Layout:**
- Scrollable list of exercises for today's session
- **Active exercise** is expanded/highlighted — large exercise name, large weight/rep inputs
- **Upcoming exercises** are collapsed — just name + target sets/reps visible
- **Completed exercises** are collapsed with checkmark — show logged data

**Active Exercise Card (Expanded):**
- Exercise name (large, bold)
- Current set number / total sets
- Target reps (large)
- Weight input field (large, easy tap)
- Reps completed input field (large)
- "Done with set" button → logs set, advances to next set or next exercise
- Info button → opens exercise explanation sheet (video/diagram placeholder + written description)
- Rest timer starts automatically between sets (configurable)

**Set Logging:**
- Mini spreadsheet-style grid showing all sets:
  | Set | Target | Weight | Reps | Status |
  |-----|--------|--------|------|--------|
  | 1   | 8-12   | 135    | 10   | Done   |
  | 2   | 8-12   | 135    | —    | Active |
  | 3   | 8-12   | —      | —    | —      |
- User can tap any set to edit/re-enter
- "Add Set" button for extra sets
- Swipe to remove a set

**Flexibility:**
- Can skip exercises (with confirmation)
- Can reorder exercises
- Can add exercises mid-workout
- Supersets displayed as grouped exercises with visual connection

**Exercise Info Sheet:**
- Exercise name + muscle groups targeted
- Written form cues / instructions
- Video/diagram placeholder (to be filled later)
- Common mistakes to avoid

### 3. Plan Management

**Free Tier:**
- Curated, research-backed program templates
- Algorithm selects best template from onboarding inputs
- Templates cover all goal/experience/frequency combinations
- Progressive overload rules built in (algorithmic, not AI)
- Auto-deload detection

**Premium Tier (Future):**
- AI-customized plan modifications
- Natural language goal input
- Injury/limitation workarounds
- Advanced plateau detection

**Plan Structure:**
- Program (e.g., "Beginner Hypertrophy 4-Day")
  - Week cycle (e.g., 4-week mesocycle)
    - Training days (e.g., Upper A, Lower A, Upper B, Lower B)
      - Exercises with prescribed sets/reps/RPE

### 4. Progress Tracking

- **Workout History** — log of all completed workouts
- **Weigh-in Tracking** — manual weight entries with graph
- **Estimated 1RM** — calculated from workout data (Epley/Brzycki formula)
- **Progress Graphs:**
  - Weight over time (body weight)
  - Estimated 1RM over time per lift
  - Volume over time (sets x reps x weight)
  - Workout frequency/consistency

### 5. Rest Timer

- Configurable default rest period per exercise type
- Auto-starts after completing a set
- Visual countdown (large, glanceable)
- Haptic feedback when timer ends
- Skip timer option
- Research-based defaults (e.g., 2-3 min for compounds, 1-2 min for isolation)

### 6. Exercise Library

- Full exercise database with:
  - Name (English + Arabic)
  - Primary/secondary muscle groups
  - Equipment required
  - Difficulty level
  - Form instructions
  - Video/diagram placeholder
  - Common mistakes
- Searchable and filterable

---

## Equipment-Aware Exercise Selection

The plan generator swaps exercises based on available equipment while maintaining the same movement patterns and muscle group targeting. Research shows equivalent hypertrophy across modalities (Haugen et al. 2023), so no goal is compromised by equipment limitations.

### Movement Pattern → Equipment Mapping

| Movement Pattern | Full Gym | Home Gym | Minimal/Bodyweight |
|---|---|---|---|
| Horizontal Push | Barbell Bench Press | DB Bench Press | Push-up progressions |
| Vertical Push | Barbell OHP | DB Shoulder Press | Pike push-ups, handstand progressions |
| Horizontal Pull | Cable Row, Barbell Row | DB Row | Band rows, inverted rows |
| Vertical Pull | Lat Pulldown, Pull-ups | Pull-ups, DB Pullover | Pull-ups, band pulldowns |
| Quad Dominant | Barbell Squat, Leg Press | DB Goblet Squat, DB Lunges | Pistol squats, Bulgarian split squats |
| Hip Hinge | Barbell Deadlift, RDL | DB RDL, DB Deadlift | Single-leg RDL, Nordic curls |
| Isolation (arms) | Cable curls, tricep pushdowns | DB curls, DB extensions | Band curls, diamond push-ups |
| Isolation (shoulders) | Cable lateral raises | DB lateral raises | Band lateral raises |

### Bodyweight Progression System
When equipment is limited, the app uses exercise progressions to maintain overload:
- Standard → Feet elevated → Weighted → Single-arm/leg → Tempo variations
- Auto-advance when user exceeds 30 reps consistently (per research threshold from Lasevicius et al. 2018)

---

## Progressive Overload Logic (Algorithmic)

Based on research findings. Core rules:

- **Hit top of rep range on all sets?** → Increase weight next session (smallest increment available)
- **Hit bottom of rep range on all sets?** → Keep weight, aim for more reps
- **Miss bottom of rep range on 2+ sets?** → Flag for potential deload
- **Miss reps 2-3 sessions in a row?** → Auto-suggest deload week
- **Deload protocol:** Reduce volume ~40-50% for 1 week, then resume

---

## Advanced Techniques (with explanations)

Each technique has an info card explaining what it is and when to use it:

- **Supersets** — two exercises back-to-back, no rest
- **Drop Sets** — reduce weight, continue reps to failure
- **Rest-Pause** — short rest (10-15s) then continue set
- **Myo-Reps** — activation set + short rest + mini sets
- **AMRAP** — as many reps as possible (last set)
- **RPE/RIR** — rate of perceived exertion / reps in reserve

---

## Localization

- All UI strings externalized for localization
- English (primary) + Arabic (RTL layout support)
- Exercise names, descriptions, and form cues localized
- Number formatting locale-aware
- Architecture supports adding languages easily

---

## Future Features (Post-V1)

- **Social:** Share workouts, follow friends, see friend activity, join same program
- **Nutrition tracking**
- **AI plan customization** (premium)
- **Apple Watch companion**
- **Apple Health integration**
- **Workout sharing / export**
- **More languages**

---

## File Structure (Planned)

```
fitness/
├── App/
│   └── fitnessApp.swift
├── Models/
│   ├── User.swift
│   ├── WorkoutPlan.swift
│   ├── Workout.swift
│   ├── Exercise.swift
│   ├── ExerciseSet.swift
│   └── WeighIn.swift
├── Views/
│   ├── Onboarding/
│   ├── Workout/
│   ├── Plans/
│   ├── Progress/
│   ├── ExerciseLibrary/
│   └── Settings/
├── ViewModels/
├── Theme/
│   ├── ThemeManager.swift
│   ├── LiquidGlass.swift
│   └── ColorThemes.swift
├── Localization/
│   ├── en.lproj/
│   └── ar.lproj/
├── Services/
│   ├── ProgressionEngine.swift
│   └── PlanGenerator.swift
└── Resources/
    └── ExerciseData.json
```

---

## Science-Backed Credibility (In-App Sources)

A key differentiator: every programming decision is backed by peer-reviewed research, and users can see why.

- **Exercise info sheets** include "Why this works" section citing relevant studies
- **Plan explanations** cite the research behind volume/frequency/intensity choices
- **Settings/About** page links to full reference list
- **Sources stored in:** `docs/research/` (4 research docs with full citations)
- All citations to be verified on PubMed before shipping

---

## Resolved Decisions

- **Min iOS version:** iOS 17 (built for iOS 26 liquid glass)
- **Goals:** Build Muscle, Get Lean/Toned (maps to recomp internally), Build Strength, Lose Weight, General Fitness
- **"Toning":** Present as user-facing goal, internally program as hypertrophy + fat loss recomp
- **Templates:** Algorithmically generated from research parameters (not hand-crafted)
- **Experience classification:** User self-rates (Complete Beginner / Some Experience / Intermediate / Advanced)
- **App name:** TBD

## Open Questions

- [ ] App name / branding (researching for Saudi male 16-35 demographic)
- [ ] Monetization model details (one-time purchase vs subscription)?
- [ ] Body type visuals — illustrations or photos?
