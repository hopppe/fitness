# Programming Decision Matrices & Parameter Tables

Comprehensive research synthesis of programming parameters from major sports science organizations and peer-reviewed meta-analyses. These tables translate directly into app algorithm logic.

---

## 1. ACSM Position Stand — The Foundation Parameter Matrix

**Citation:** Ratamess NA, Alvar BA, Evetoch TK, Housh TJ, Kibler WB, Kraemer WJ, Triplett NT. American College of Sports Medicine position stand: Progression models in resistance training for healthy adults. *Medicine & Science in Sports & Exercise*. 2009;41(3):687-708. doi:10.1249/MSS.0b013e3181915670

### STRENGTH Goal:

| Parameter | Novice | Intermediate | Advanced |
|---|---|---|---|
| Load (% 1RM) | 60-70% | 70-80% | 80-100% |
| Reps | 8-12 | 6-8 | 1-6 |
| Sets/exercise | 1-3 | 3-5 | 3-6 |
| Rest (min) | 1-2 | 2-3 | 3-5 |
| Frequency (days/wk) | 2-3 | 3-4 | 4-6 |
| Tempo (CON:ECC sec) | 2:4 | 1:2 | varies |

### HYPERTROPHY Goal:

| Parameter | Novice | Intermediate | Advanced |
|---|---|---|---|
| Load (% 1RM) | 60-70% | 67-85% | 67-85% |
| Reps | 8-12 | 6-12 | 6-12 (with 1-6 periodically) |
| Sets/exercise | 1-3 | 3-6 | 3-6+ |
| Rest (min) | 1-2 | 1-2 | 1-2 |
| Frequency (days/wk) | 2-3 | 3-4 | 4-6 |

### ENDURANCE Goal:

| Parameter | All Levels |
|---|---|
| Load (% 1RM) | <67% |
| Reps | 12-25+ |
| Sets/exercise | 2-3 |
| Rest (min) | 0.5-1 |
| Frequency (days/wk) | 2-3 |

---

## 2. NSCA Essentials — Goal-Based Programming Table

**Citation:** Haff GG, Triplett NT (eds). *Essentials of Strength Training and Conditioning*, 4th ed. Human Kinetics; 2016. Chapter 17, Table 17.7.

| Parameter | Strength | Power | Hypertrophy | Endurance |
|---|---|---|---|---|
| Load (% 1RM) | >=85% | 75-90% / 30-60% (speed) | 67-85% | <=67% |
| Reps | <=6 | 1-5 / 3-6 (speed) | 6-12 | >=12 |
| Sets | >=3 | 3-5 | 3-6 | 2-3 |
| Rest (min) | 2-5 | 2-5 | 0.5-1.5 | <=0.5 (circuit) |

### Exercise Order Rules (translatable to sort algorithm):
1. Power/Olympic lifts first
2. Multi-joint (compound) before single-joint (isolation)
3. Large muscle groups before small
4. Higher intensity before lower intensity
5. Alternate upper/lower or agonist/antagonist for supersets

---

## 3. RIR-Based RPE Scale & Autoregulation

**Citations:**
- Zourdos MC et al. Novel resistance training-specific RPE scale measuring repetitions in reserve. *J Strength Cond Res*. 2016;30(1):267-275.
- Helms ER et al. Application of the RIR-based RPE scale for resistance training. *Strength Cond J*. 2016;38(4):42-49.
- Helms ER et al. RPE as a method of volume autoregulation within a periodized program. *J Strength Cond Res*. 2018;32(6):1627-1636.

### The RIR-RPE Scale:

| RPE | RIR | Description |
|---|---|---|
| 10 | 0 | Maximum effort, no reps left |
| 9.5 | 0-1 | Could maybe do 1 more |
| 9 | 1 | Could definitely do 1 more |
| 8.5 | 1-2 | Could do 1-2 more |
| 8 | 2 | Could do 2 more |
| 7.5 | 2-3 | Could do 2-3 more |
| 7 | 3 | Could do 3 more |
| 5-6 | 4-6 | Light to moderate effort |
| 1-4 | 7+ | Very light (warm-up range) |

### Autoregulation Logic:
- **Beginners:** Use percentage-based loading (RPE perception inaccurate early on)
- **Intermediate+:** RPE/RIR targets allow daily autoregulation
- Load adjustment: if actual RPE > target, reduce 2.5-5%; if < target, increase 2.5-5%
- Volume autoregulation: stop adding sets when RPE ceiling reached

---

## 4. Autoregulation Methods Ranked — Network Meta-Analysis (2025)

**Citation:** Li Z et al. Autoregulated resistance training for maximal strength enhancement: A systematic review and network meta-analysis. *J Exercise Science & Fitness*. 2025.

### Rankings (SUCRA):
- **Squat 1RM:** APRE (93.0%) > RPE (66.8%) > VBRT (27.0%) > Percentage-based (13.2%)
- **Bench 1RM:** APRE (97.1%) > VBRT (57.1%) > RPE (29.9%) > Percentage-based (15.9%)

### APRE Protocol (Set-to-Set Adjustment):

| Reps in Set 3 | Load Adjustment for Set 4 |
|---|---|
| 0-2 | Decrease 5-10 lbs |
| 3-4 | Decrease 0-5 lbs |
| 5-7 | Keep same |
| 8-12 | Increase 5-10 lbs |
| 13+ | Increase 10-15 lbs |

---

## 5. Volume Dose-Response for Hypertrophy

**Citations:**
- Schoenfeld BJ et al. Dose-response relationship between weekly RT volume and muscle mass. *J Sports Sci*. 2017;35(11):1073-1082.
- Baz-Valle E et al. Effects of different RT volumes on muscle hypertrophy. *J Hum Kinet*. 2022;81:199-210.
- Androulakis-Korakakis P et al. RT dose-response: Meta-regressions. *Sports Med*. 2025.

| Weekly Sets per Muscle | Effect | Classification |
|---|---|---|
| <5 sets | Minimal/maintenance | Low volume |
| 5-9 sets | Moderate growth | Moderate volume |
| 10-20 sets | Near-optimal growth | High volume (recommended) |
| 20+ sets | Diminishing returns | Very high volume |

Each additional weekly set ≈ +0.37% muscle size (diminishing returns above ~15-20 sets).

---

## 6. RP Volume Landmarks by Muscle Group

**Source:** Israetel M, Hoffmann J, Davis M, Feather J. *Scientific Principles of Hypertrophy Training*. Renaissance Periodization, 2021.

| Muscle Group | MV (Maintenance) | MEV (Min Effective) | MAV (Max Adaptive) | MRV (Max Recoverable) |
|---|---|---|---|---|
| Quads | 6 | 8 | 12-18 | 20+ |
| Hamstrings | 4 | 6 | 10-16 | 18+ |
| Chest | 4 | 6 | 12-20 | 22+ |
| Back | 6 | 8 | 14-22 | 25+ |
| Side Delts | 4 | 8 | 16-22 | 26+ |
| Front Delts | 0 | 0 | 6-8 | 12 |
| Rear Delts | 0 | 6 | 12-18 | 22+ |
| Biceps | 4 | 6 | 14-20 | 24+ |
| Triceps | 2 | 4 | 10-14 | 18+ |
| Glutes | 0 | 4 | 8-12 | 16+ |
| Abs | 0 | 4 | 12-16 | 20+ |
| Calves | 4 | 6 | 12-16 | 20+ |

### Mesocycle Progression:
- Week 1: Start at MEV
- Week 2-3: Ramp toward MAV
- Week 4-5: Approach MRV
- Deload: Drop to MV or below

---

## 7. Umbrella Review — Hypertrophy Variable Optimization

**Citation:** Bernárdez-Vázquez R et al. Resistance training variables for optimization of muscle hypertrophy: An umbrella review. *Front Sports Act Living*. 2022;4:949021.

| Variable | Recommendation | Evidence |
|---|---|---|
| Volume | >=10 sets/week per muscle | Strong |
| Load | 60-80% 1RM (6-12 reps) | Strong |
| Eccentric phase | Include eccentric contractions | Moderate |
| Tempo | Avoid very slow reps (>=10s/rep) | Moderate |
| Exercise order | Does NOT significantly matter | Moderate |
| Time of day | Does NOT significantly matter | Moderate |
| Periodization type | Linear vs undulating similar results | Strong |

---

## 8. Periodization Models

**Citations:**
- Harries SK et al. Linear and undulating periodized RT on muscular strength. *J Strength Cond Res*. 2015;29(4):1113-1125.
- Grgic J et al. Effects of linear and DUP on hypertrophy. *PeerJ*. 2017;5:e3695.
- Moesgaard L et al. Effects of periodization on strength and hypertrophy. *Sports Med*. 2022;52(7):1647-1666.

### Linear Periodization (4-week mesocycle):

| Week | Load (% 1RM) | Reps | Sets | RPE |
|---|---|---|---|---|
| 1 | 65-70% | 10-12 | 3 | 7 |
| 2 | 70-75% | 8-10 | 3-4 | 7.5-8 |
| 3 | 75-80% | 6-8 | 4 | 8-8.5 |
| 4 | 80-85% | 4-6 | 4-5 | 9 |
| Deload | 50-60% | 8-10 | 2 | 5-6 |

### Daily Undulating Periodization (within-week):

| Day | Focus | Load | Reps | Sets | Rest |
|---|---|---|---|---|---|
| Day 1 | Strength | 80-90% | 3-5 | 4-5 | 3-5 min |
| Day 2 | Hypertrophy | 65-75% | 8-12 | 3-4 | 1-2 min |
| Day 3 | Power/Endurance | 50-65% | 12-15 | 2-3 | 1 min |

**Key finding:** DUP better for strength in trained individuals; for hypertrophy, models produce similar results when volume is equated.

### Model Selection:
- **Beginner:** Linear (simpler, equally effective)
- **Intermediate + strength goal:** DUP
- **Advanced:** DUP or block periodization
- **Default:** Linear

---

## 9. Complete Decision Matrix for App Algorithm

```
INPUT: goal, experienceLevel, daysPerWeek, timePerSession, equipment

1. SET FREQUENCY → ACSM table by experience level
2. SELECT PERIODIZATION → Beginner: Linear, Intermediate+: DUP/Block
3. SET VOLUME (weekly sets/muscle) → RP landmarks (MEV → MRV ramp)
4. SET INTENSITY & REPS → NSCA/ACSM tables by goal
5. SET REST PERIODS → NSCA table by goal
6. SELECT EXERCISES → Compounds first, add isolations for intermediate+
7. AUTOREGULATE → Beginners: %-based, Intermediate+: RPE/RIR
8. PROGRESS ACROSS MESOCYCLE → Linear ramp MEV → MRV, deload every 4-6 weeks
```

---

## Full Source List

- [ACSM 2009 Position Stand](https://pubmed.ncbi.nlm.nih.gov/19204579/)
- [NSCA Foundations of Fitness Programming](https://www.nsca.com/contentassets/8323553f698a466a98220b21d9eb9a65/foundationsoffitnessprogramming_201508.pdf)
- [Zourdos et al. 2016 - RIR-RPE Scale](https://pubmed.ncbi.nlm.nih.gov/26049792/)
- [Helms et al. 2016 - RIR Application](https://pmc.ncbi.nlm.nih.gov/articles/PMC4961270/)
- [Helms et al. 2018 - RPE Autoregulation](https://pubmed.ncbi.nlm.nih.gov/29786623/)
- [Zourdos et al. 2018 - RPE vs % 1RM](https://pmc.ncbi.nlm.nih.gov/articles/PMC5877330/)
- [Li et al. 2025 - Autoregulation Meta-Analysis](https://pmc.ncbi.nlm.nih.gov/articles/PMC12336695/)
- [Schoenfeld et al. 2017 - Volume Dose-Response](https://pubmed.ncbi.nlm.nih.gov/27433992/)
- [Baz-Valle et al. 2022 - Volume Review](https://pmc.ncbi.nlm.nih.gov/articles/PMC8884877/)
- [Androulakis-Korakakis et al. 2025 - Dose-Response Meta-Regressions](https://pubmed.ncbi.nlm.nih.gov/41343037/)
- [Bernárdez-Vázquez et al. 2022 - Umbrella Review](https://pmc.ncbi.nlm.nih.gov/articles/PMC9302196/)
- [Harries et al. 2015 - Periodization Meta-Analysis](https://pubmed.ncbi.nlm.nih.gov/25268290/)
- [Grgic et al. 2017 - Periodization & Hypertrophy](https://pubmed.ncbi.nlm.nih.gov/28848690/)
- [Moesgaard et al. 2022 - Periodization Meta-Analysis](https://pubmed.ncbi.nlm.nih.gov/35044672/)
- [Barbalho et al. 2017 - Compound vs Isolation](https://pmc.ncbi.nlm.nih.gov/articles/PMC5744434/)
- [RP Volume Landmarks](https://rpstrength.com/blogs/articles/training-volume-landmarks-muscle-growth)
