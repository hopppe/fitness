# Comprehensive Fitness Research: 1RM Formulas, Strength Ratios, Running Fitness, and RPE Tables

*Compiled: 2026-02-21*

---

## 1. One-Rep Max (1RM) Estimation Formulas

### 1.1 The Formulas

All formulas take **W** (weight lifted) and **R** (repetitions completed) as inputs. **e** = Euler's number (~2.71828).

| Formula | Equation | Year |
|---------|----------|------|
| **Epley** | `1RM = W × (1 + 0.0333 × R)` | 1985 |
| **Brzycki** | `1RM = W / (1.0278 - 0.0278 × R)` | 1993 |
| **Lander** | `1RM = (100 × W) / (101.3 - 2.67123 × R)` | 1985 |
| **Lombardi** | `1RM = W × R^0.10` | 1989 |
| **Mayhew et al.** | `1RM = (100 × W) / (52.2 + 41.9 × e^(-0.055 × R))` | 1992 |
| **O'Conner et al.** | `1RM = W × (1 + 0.025 × R)` | 1989 |
| **Wathen** | `1RM = (100 × W) / (48.8 + 53.8 × e^(-0.075 × R))` | 1994 |

### 1.2 Example Outputs (100kg x 5 reps)

| Formula | Estimated 1RM |
|---------|---------------|
| Epley | 116.7 kg |
| Brzycki | 116.4 kg |
| Lander | 116.0 kg |
| Lombardi | 117.5 kg |
| Mayhew | 117.5 kg |
| O'Conner | 112.5 kg |
| Wathen | 117.1 kg |

### 1.3 Accuracy by Rep Range

| Rep Range | Most Accurate Formulas | Notes |
|-----------|----------------------|-------|
| **1-5 reps** | Epley, Wathen | Best validated against powerlifting data; errors typically 2-4% |
| **6-10 reps** | Brzycki, Mayhew | Errors under 5%; this is the "sweet spot" for all formulas |
| **10-15 reps** | Mayhew, Wathen | Accuracy degrades; errors 5-10% |
| **15+ reps** | None reliable | All formulas lose accuracy significantly; errors >10% |

### 1.4 Research Consensus

- **Best overall**: Epley (simplest and most widely validated), Wathen, and Mayhew performed comparatively well across all exercises (error range 12-23% at extremes, but 2-5% in the 3-10 rep range).
- **For bench press specifically**: Mayhew et al. (1992) and Wathen (1994) were the most accurate.
- **Optimal testing range**: Use a weight you can lift for **3-10 reps** for the most accurate estimate. The 6-10 rep range shows the smallest divergence between different formulas.
- **Brzycki and Epley converge** at moderate rep ranges and diverge significantly above 10 reps (Brzycki predicts lower; Epley predicts higher).
- All formulas tend to **overestimate** 1RM when calculated from high-rep sets (>12).

### 1.5 Recommendation for Implementation

Use **Epley** as the primary formula (simplest, well-validated, widely used). Optionally average Epley + Brzycki for a conservative estimate. Restrict estimates to sets of **10 reps or fewer** for reliability.

**Sources:**
- [Wikipedia: One-repetition maximum](https://en.wikipedia.org/wiki/One-repetition_maximum)
- [1RM Formulas Explained - MaxCalculator](https://maxcalculator.com/guides/1rm-formulas)
- [Accuracy of Seven Equations (LeSuer et al., 1997)](https://www.tandfonline.com/doi/abs/10.1207/S15327841MPEE0602_1)
- [UNM Prediction Accuracy Study](https://www.unm.edu/~rrobergs/478PredictionAccuracy.pdf)
- [ICSS Comprehensive Guide to 1RM Calculators](https://theicss.org/2023/09/04/the-comprehensive-guide-to-1rm-calculators/)

---

## 2. Exercise Strength Ratio Tables

### 2.1 The 4:3:2:1 Ratio (Compound Barbell Lifts)

A widely referenced proportion system for the four main barbell lifts:

| Exercise | Ratio | % of Back Squat | Example (200kg squat) |
|----------|-------|-----------------|----------------------|
| **Deadlift** | ~4.5 | ~112% | 225 kg |
| **Back Squat** | 4 | 100% | 200 kg |
| **Bench Press** | 3 | 75% | 150 kg |
| **Barbell Row** | ~2.5 | ~62% | 125 kg |
| **Overhead Press** | 2 | 50% | 100 kg |

*Note: The classic 4:3:2:1 sets Deadlift:Squat:Bench:OHP. Row falls between bench and OHP.*

### 2.2 Common Ratios Relative to Bench Press

| Exercise | Ratio to Bench Press | Source/Basis |
|----------|---------------------|--------------|
| **Overhead Press (OHP)** | 0.60-0.67x bench | Widely reported; intermediate lifters |
| **Incline Bench** | 0.80-0.85x bench | General strength coaching |
| **Barbell Row** | 0.80-0.85x bench | Balanced upper body standard |
| **Weighted Dip** | ~1.0x bench (bodyweight + load) | Approximate equivalence |
| **Close-Grip Bench** | 0.85-0.90x bench | Reduced leverage |

### 2.3 Squat-to-Deadlift Ratios

| Population | Squat:Deadlift Ratio | Notes |
|------------|---------------------|-------|
| Average trained male | 0.80-0.85 | Squat is ~80-85% of deadlift |
| Elite powerlifters | 0.85-0.95 | Ratio narrows with training advancement |
| Long-limbed lifters | 0.70-0.80 | Deadlift advantage |
| Short-limbed lifters | 0.90-1.00 | May squat close to or above deadlift |

### 2.4 Dumbbell-to-Barbell Conversions

| Exercise Pair | Conversion | Example |
|--------------|------------|---------|
| **DB Bench Press → Barbell Bench** | Each DB ≈ 0.36x barbell 1RM; or Barbell = DB weight × 2 × 1.2 | 2×40kg DBs → ~96kg barbell |
| **DB Shoulder Press → Barbell OHP** | Barbell = DB weight × 2 × 1.15 | 2×25kg DBs → ~57.5kg barbell |
| **General rule** | Barbell total is ~20-35% more than combined DB weight | Due to bilateral stability |

The average lifter can barbell bench press approximately **36% more** than their combined dumbbell weight. Individual variation is significant (24-45% range).

### 2.5 Bodyweight-Relative Strength Standards

| Level | OHP | Bench | Squat | Deadlift |
|-------|-----|-------|-------|----------|
| **Beginner** (6 mo) | 0.40x BW | 0.65x BW | 0.85x BW | 1.0x BW |
| **Intermediate** (1-2 yr) | 0.65x BW | 1.0x BW | 1.25x BW | 1.5x BW |
| **Advanced** (3-5 yr) | 0.80x BW | 1.25x BW | 1.75x BW | 2.25x BW |
| **Elite** (5+ yr) | 1.0x BW | 1.5x BW | 2.25x BW | 2.75x BW |

### 2.6 Competitive Powerlifting Norms (from 809,986 competition entries)

Males 18-35, 90th percentile:
- **Squat**: 2.83x bodyweight
- **Bench**: 1.95x bodyweight
- **Deadlift**: 3.25x bodyweight

Females 18-35, 90th percentile:
- **Squat**: 2.26x bodyweight
- **Bench**: 1.35x bodyweight
- **Deadlift**: 2.66x bodyweight

**Sources:**
- [T-Nation: 4:3:2:1 Ratio for Standard Lifts](https://t-nation.com/t/42-1-ratio-for-standard-lifts/277200)
- [Stronger By Science: Objective Strength Standards](https://www.strongerbyscience.com/objective-strength-standards/)
- [Normative data for SBD (PubMed)](https://pubmed.ncbi.nlm.nih.gov/39060209/)
- [Strength Level](https://strengthlevel.com/)
- [Dumbbell to Barbell Conversion (FitDominium)](https://fitdominium.com/dumbbell-bench-to-barbell-calculator/)
- [DB vs BB Bench Press Ratio (SCORE)](https://data.scorenetwork.org/training_and_fitness/dumbbell_vs_barbell_weightlifting.html)
- [Legion Athletics Strength Standards](https://legionathletics.com/strength-standards/)
- [Jeff Nippard: How Strong Should You Be](https://jeffnippard.com/blogs/news/how-strong-should-you-be-noob-to-freak-1)

---

## 3. Running Fitness Tracking

### 3.1 VO2max Estimation Methods

#### Cooper Test (12-Minute Run)
The gold standard field test, developed by Dr. Kenneth Cooper (1968). Correlation to lab VO2max testing: **r = 0.90**.

**Formulas:**
- `VO2max = (distance_meters - 504.9) / 44.73`
- `VO2max = (22.351 × distance_km) - 11.288`
- `VO2max = (35.97 × distance_miles) - 11.29`

#### 1.5-Mile Run Test
- `VO2max = (483 / time_minutes) + 3.5`

#### Garmin/Firstbeat Algorithm
Garmin devices use Firstbeat Analytics' algorithm that:
1. Analyzes the **relationship between heart rate and running speed** during activity
2. Samples 20-30 second segments of pace + HR data
3. Determines oxygen cost from running speed
4. Determines %VO2max from heart rate
5. Derives absolute VO2max from the ratio

**Requirements**: GPS-based outdoor run, heart rate monitor, moderate intensity for several minutes, HR >70% of max for 20+ minutes.

**Accuracy**: Within 3.5 ml/kg/min of lab values (~95% accuracy). One study found error of only 0.3 ml/kg/min.

### 3.2 VO2max Classification (ml/kg/min)

| Rating | Male 20-29 | Male 30-39 | Male 40-49 | Female 20-29 | Female 30-39 | Female 40-49 |
|--------|-----------|-----------|-----------|--------------|--------------|--------------|
| **Superior** | >55 | >54 | >52 | >49 | >47 | >45 |
| **Excellent** | 49-55 | 47-54 | 44-52 | 44-49 | 42-47 | 40-45 |
| **Good** | 43-48 | 41-46 | 39-43 | 38-43 | 36-41 | 34-39 |
| **Average** | 37-42 | 35-40 | 34-38 | 33-37 | 31-35 | 29-33 |
| **Poor** | <37 | <35 | <34 | <33 | <31 | <29 |

### 3.3 Key Running Metrics to Track

| Metric | What It Measures | Why It Matters |
|--------|-----------------|----------------|
| **VO2max estimate** | Aerobic fitness ceiling | Overall cardio fitness indicator |
| **Pace at threshold** | Lactate threshold speed | Best predictor of race performance |
| **Resting heart rate** | Cardiac efficiency | Tracks recovery and aerobic adaptation |
| **Heart rate zones** | Training intensity distribution | Ensures proper polarized training |
| **Running economy** | Oxygen cost at given pace | Efficiency metric; improves with training |
| **Weekly mileage** | Training volume | Primary driver of adaptation |
| **Pace progression** | Speed at same HR over time | Most practical fitness improvement signal |

### 3.4 How Apps Track Running Fitness

| App | Method | Key Metric |
|-----|--------|-----------|
| **Garmin** | Firstbeat algorithm (pace + HR) | VO2max, Training Status, Training Load |
| **Strava** | Relative effort from HR; Fitness/Freshness graph | "Fitness" (cumulative training load) |
| **Apple Watch** | Pace + HR regression | Estimated VO2max (called "Cardio Fitness") |
| **Polar** | Own algorithm (pace + HR) | Running Index |
| **COROS** | Pace + HR analysis | Base Fitness, Running Fitness |

### 3.5 Practical Fitness Tracking Approach

1. **Perform a Cooper Test** periodically (every 4-8 weeks) for a ground-truth VO2max estimate
2. **Track pace at fixed heart rate** (e.g., what is your pace at 150bpm?) — this is the simplest, most reliable metric for improvement
3. **Monitor resting heart rate** trends (lower = fitter, spikes = overtraining/illness)
4. **Log weekly volume** (distance and time)
5. **Use device VO2max** as a trend indicator, not an absolute number

**Sources:**
- [Cooper Test Calculator (TopEndSports)](https://www.topendsports.com/testing/tests/cooper.htm)
- [Cooper Test VO2max (BrianMac)](https://www.brianmac.co.uk/gentest.htm)
- [Validity of Cooper's Test (PMC)](https://pmc.ncbi.nlm.nih.gov/articles/PMC4314605/)
- [Firstbeat VO2max White Paper](https://assets.firstbeat.com/firstbeat/uploads/2017/06/white_paper_VO2max_30.6.2017.pdf)
- [Garmin VO2max Support](https://support.garmin.com/en-US/?faq=lWqSVlq3w76z5WoihLy5f8)
- [Marco Altini: Everything about VO2max estimates](https://marcoaltini.substack.com/p/everything-you-need-to-know-about)
- [Garmin VO2max Accuracy (BonkWerx)](https://bonkwerx.com/garminvo2max/)
- [Garmin VO2max Accuracy (SportCoaching)](https://sportcoaching.com.au/how-garmin-calculates-vo2-max/)

---

## 4. RPE-to-Percentage-of-1RM Tables

### 4.1 The RPE/RIR Scale

| RPE | RIR (Reps in Reserve) | Description |
|-----|----------------------|-------------|
| 10 | 0 | Maximum effort, no reps left |
| 9.5 | 0-1 | Could maybe do 1 more |
| 9 | 1 | Definitely 1 rep left |
| 8.5 | 1-2 | Could maybe do 2 more |
| 8 | 2 | Definitely 2 reps left |
| 7.5 | 2-3 | Could maybe do 3 more |
| 7 | 3 | Definitely 3 reps left |
| 6.5 | 3-4 | Could maybe do 4 more |
| 6 | 4 | Definitely 4 reps left |

*Developed by Mike Tuchscherer (Reactive Training Systems), adapted from Borg's RPE scale. Validated in Helms et al. (2016).*

### 4.2 RPE-to-%1RM Table (Tuchscherer/RTS)

This is the standard RPE chart used across powerlifting and evidence-based coaching:

| Reps | RPE 10 | RPE 9.5 | RPE 9 | RPE 8.5 | RPE 8 | RPE 7.5 | RPE 7 | RPE 6.5 | RPE 6 |
|------|--------|---------|-------|---------|-------|---------|-------|---------|-------|
| **1** | 100% | 97.8% | 95.5% | 93.9% | 92.2% | 90.7% | 89.2% | 87.8% | 86.3% |
| **2** | 95.5% | 93.9% | 92.2% | 90.7% | 89.2% | 87.8% | 86.3% | 85.0% | 83.7% |
| **3** | 92.2% | 90.7% | 89.2% | 87.8% | 86.3% | 85.0% | 83.7% | 82.4% | 81.1% |
| **4** | 89.2% | 87.8% | 86.3% | 85.0% | 83.7% | 82.4% | 81.1% | 79.9% | 78.6% |
| **5** | 86.3% | 85.0% | 83.7% | 82.4% | 81.1% | 79.9% | 78.6% | 77.4% | 76.2% |
| **6** | 83.7% | 82.4% | 81.1% | 79.9% | 78.6% | 77.4% | 76.2% | 75.1% | 73.9% |
| **7** | 81.1% | 79.9% | 78.6% | 77.4% | 76.2% | 75.1% | 73.9% | 72.3% | 70.7% |
| **8** | 78.6% | 77.4% | 76.2% | 75.1% | 73.9% | 72.3% | 70.7% | 69.4% | 68.0% |
| **9** | 76.2% | 75.1% | 73.9% | 72.3% | 70.7% | 69.4% | 68.0% | 66.7% | 65.3% |
| **10** | 73.9% | 72.3% | 70.7% | 69.4% | 68.0% | 66.7% | 65.3% | 64.0% | 62.6% |
| **11** | 70.7% | 69.4% | 68.0% | 66.7% | 65.3% | 64.0% | 62.6% | — | — |
| **12** | 68.0% | 66.7% | 65.3% | 64.0% | 62.6% | — | — | — | — |

### 4.3 NSCA Load-Repetition Table (for comparison)

The NSCA publishes a simpler percentage-to-reps table (no RPE dimension, assumes max effort):

| % of 1RM | Expected Reps (to failure) |
|----------|---------------------------|
| 100% | 1 |
| 95% | 2 |
| 93% | 3 |
| 90% | 4 |
| 87% | 5 |
| 85% | 6 |
| 83% | 7 |
| 80% | 8 |
| 77% | 9 |
| 75% | 10 |
| 70% | 12 |
| 67% | 15 |
| 65% | 18-20 |

*This corresponds to RPE 10 (all-out sets) in the Tuchscherer table.*

### 4.4 Practical Usage

**Example**: A lifter with a 140kg bench press 1RM wants to do 5 reps at RPE 8 (2 reps in reserve).
- From the table: 5 reps @ RPE 8 = 81.1% of 1RM
- Weight = 140 × 0.811 = **113.5 kg** (round to 112.5 or 115)

**Example**: A lifter hits 120kg for 3 reps at RPE 9. What is their estimated 1RM?
- 3 reps @ RPE 9 = 89.2% of 1RM
- e1RM = 120 / 0.892 = **134.5 kg**

### 4.5 Research Findings

- **Helms et al. (2016)** validated the RIR-based RPE scale, finding strong correlation between predicted and actual RIR in trained lifters (PMC4961270).
- **Helms et al. (2018)** compared RPE-based vs percentage-based programming over 8 weeks: RPE group trained at higher effective intensity and gained slightly more strength on squat and bench press.
- **Zourdos et al. (2016)** found that RPE accuracy improves with training experience; novices tend to underestimate their RIR (think they have fewer reps left than they do).
- The RPE chart is a **starting point** — individual variation means lifters should calibrate their own chart over time (Tuchscherer, 2016).

**Sources:**
- [Helms et al. (2016) - RIR-Based RPE Scale (PMC)](https://pmc.ncbi.nlm.nih.gov/articles/PMC4961270/)
- [Helms et al. (2018) - RPE vs %1RM Loading (PMC)](https://pmc.ncbi.nlm.nih.gov/articles/PMC5877330/)
- [Reactive Training Systems - Customizing Your RPE Chart](https://articles.reactivetrainingsystems.com/2016/01/06/customizing-your-rpe-chart/)
- [RippeBody: Guide to RPE and RIR](https://rippedbody.com/rpe/)
- [Bonvec Strength: Choosing the Weight on the Bar](https://bonvecstrength.com/2020/06/24/choosing-the-weight-on-the-bar-percentage-rpe-and-rir-part-1/)
- [NSCA Training Load Chart (PDF)](https://www.nsca.com/contentassets/61d813865e264c6e852cadfe247eae52/nsca_training_load_chart.pdf)
- [RPE Calculator](https://www.rpecalculator.com/)
- [MASS Research Review: RPE and RIR Complete Guide](https://massresearchreview.com/2023/05/22/rpe-and-rir-the-complete-guide/)

---

## 5. Summary of Key Numbers for Implementation

### Quick Reference

| Need | Formula/Value |
|------|--------------|
| **Estimate 1RM** | `weight × (1 + 0.0333 × reps)` (Epley) |
| **OHP from Bench** | `bench × 0.63` |
| **Squat from Deadlift** | `deadlift × 0.82` |
| **Row from Bench** | `bench × 0.83` |
| **DB from Barbell** | `barbell / 2 / 1.2` (per hand) |
| **Weight for RPE 8 @ 5 reps** | `1RM × 0.811` |
| **e1RM from RPE set** | `weight / (table_percentage)` |
| **VO2max (Cooper)** | `(meters - 504.9) / 44.73` |
| **Pace fitness tracking** | Track pace at constant HR (e.g., 150bpm) over time |
