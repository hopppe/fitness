# Decisions Log

Running log of design and architecture decisions as they're made.

---

## 2026-02-20

### Platform & Tech
- **iOS only** (SwiftUI + SwiftData)
- **Min iOS 17**, built for iOS 26 liquid glass
- **Local-only** for V1 (no backend)
- **MVVM architecture**

### Design
- **Liquid glass** (iOS 26 native, fallback on older versions)
- **Themes:** Light/Dark + accent colors (Green, Blue, Orange)
- **Theme system:** Architected for easy additions (protocol-based)
- **Bilingual:** English + Arabic (RTL support)
- **Aesthetic:** Professional, minimalistic, premium feel
- **Target demographic:** Young Saudi men 16-35, middle-to-upper class (branding research in progress)

### Goals (User-Facing)
1. Build Muscle (hypertrophy)
2. Get Lean / Toned (internally maps to body recomposition - hypertrophy + fat loss)
3. Build Strength (heavy compounds, low reps)
4. Lose Weight (fat loss focus with muscle preservation)
5. General Fitness (hybrid: strength + conditioning + power)

### Equipment Tiers
- Full Gym (barbells, dumbbells, cables, machines)
- Home Gym (dumbbells, bench, pull-up bar)
- Minimal Equipment (resistance bands, bodyweight)
- Bodyweight Only
- Custom (user selects specific equipment)
- Exercise selection swaps by movement pattern, not by goal — all equipment tiers can serve all goals (Haugen et al. 2023)

### Plan Generation
- **Algorithmic** (not AI) — decision tree from research parameters
- Inputs: goal + experience level + equipment + available days + session duration
- Output: complete periodized program with progression rules
- **Free tier:** Research-backed templates generated algorithmically
- **Premium tier (future):** AI-customized modifications

### Experience Classification
- User self-rates: Complete Beginner / Some Experience / Intermediate / Advanced
- No strength tests in onboarding (keep it simple)
- App can refine classification over time based on logged performance

### Progressive Overload
- Double progression (reps → then weight) as primary method
- Auto-deload suggestion after 2-3 sessions of missed reps
- Deload: reduce volume 40-60%, maintain intensity, 1 week

### "Toning" Decision
- Present "Get Lean / Toned" as a real goal option (users expect it)
- Internally: program for moderate hypertrophy + caloric awareness + recomp-style training
- Research backing: "toning" is just hypertrophy + low body fat (Schoenfeld 2010)

### General Fitness Goal
- Hybrid program: compound strength (6-12 reps) + conditioning (HIIT/circuits) + some power/plyometric work
- Backed by Suchomel et al. (2016), Cormie et al. (2011)
- Should feel like "well-rounded training" not just random

### Sources / Credibility
- All programming decisions backed by peer-reviewed research
- In-app "Why this works" sections cite studies
- Full reference list accessible in app
- Key differentiator: science-backed, not bro-science

### Social Features (Future)
- Friends can share workouts, join same program
- See if friends have worked out
- Send workouts to friends

### Future Features
- Nutrition tracking
- Apple Watch companion
- Apple Health integration
- AI plan customization (premium)
- More languages
