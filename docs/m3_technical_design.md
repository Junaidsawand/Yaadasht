# Yaadasht — Milestone 3 Technical & Research Design (Revision 3)
## Executive Function and Visuospatial Ability Domains

**Project:** Yaadasht — AI-Assisted, Multilingual, Offline-First Cognitive Screening Research Prototype  
**Baseline Git Checkpoint:** `ebe9829`  
**Document Version:** `v3.0` (Design Revision 3 — Awaiting Review Before Implementation)  
**Research Boundary:** All proposed activities are experimental, non-diagnostic research-prototype exercises. Yaadasht does **not** diagnose dementia, Alzheimer's disease, Mild Cognitive Impairment (MCI), or any neurological condition. No clinical cutoffs, proprietary test reproductions, cloud services, or LLM-generated scores are used.

---

## 1. Executive Summary

Milestone 3 extends Yaadasht's offline cognitive screening prototype with **Executive Function** (`executive`) and **Visuospatial Ability** (`visuospatial`) modules built directly atop the Milestone 2 shared session engine, SQLite/Drift repository, and English/Urdu/Sindhi localization framework:

1. **Executive Function (`executive`):**
   - `executive_cue_switch` (`v1`, 12 trials): Alternating Cue-Rule Classification (`Shape` vs. `Size`), with a mathematically verified counterbalanced schedule (`6 shape / 6 size`, Trial 1 `baseline_first` excluded from transitions, `5 repeat / 6 switch`, 4 stimulus types × 3 each, and `3/3` expected-response balance per cue across both Templates A & B).
   - `executive_step_sequencing` (`v1`, 6 trials): Rule-Constrained Sequential Planning using paired numeral + dot tiles (`ascending`, `descending`, `filtered_ascending`), strict duplicate-tap ignore, `maxUniqueSelections = 4`, unassisted Tier 3 distractor capture, exact positional `positionalMatchCount` / `positionalMatchRatio` scoring, and `firstResponseLatencyMs`.
2. **Visuospatial Ability (`visuospatial`):**
   - `visuospatial_pattern_matrix` (`v1`, 8 trials): Grid Pattern Matrix Recall (`3×3`, `3×4`, `4×4`), inspired by the pattern-span paradigm (Della Sala et al., 1999) without claiming VPT equivalence, using **controlled constant `4,000 ms` study exposure** and `1,000 ms` retention across all tiers, bounded deterministic generation (`maxGenerationAttempts = 200` + pre-validated fallback/failure policy), and partial/Jaccard scoring.
   - `visuospatial_mental_rotation` (`v1`, 9 trials): 2D Asymmetric Polyomino Mental Rotation & Mirror Discrimination (a 2D planar adaptation, not equivalent to Shepard & Metzler's 3D paradigm) with constant `3` choices across all 9 trials, counterbalanced `{90°, 180°, 270°}` rotations per block, balanced `3/3/3` screen positions, canonical rotation-invariant chirality/uniqueness verification, and `>= 2` valid-correct-observation guards per disparity bin.

No structural database table changes are required; only a `v2 -> v3` data/activation migration (`UPDATE assessment_types SET is_active = 1 WHERE id IN ('executive', 'visuospatial')`) is proposed for M3 implementation.

---

## 2. Research Rationale and Credible References

### 2.1 Theoretical Grounding
1. **Executive Function (Miyake et al., 2000; Diamond, 2013; Monsell, 2003; Shallice, 1982):**
   - Miyake et al. (2000) established both the unity and diversity of **Shifting**, **Inhibition**, and **Updating** as separable executive constructs.
   - Monsell (2003) characterized **task-switching** costs between rule-repeat and rule-switch trials.
   - Shallice (1982) modeled non-routine **planning** demands involving look-ahead and rule constraints.
   - Diamond (2013) reviewed the interplay of working memory, inhibitory control, and cognitive flexibility across aging.
2. **Visuospatial Ability (Shepard & Metzler, 1971; Vandenberg & Kuse, 1978; Della Sala et al., 1999):**
   - Della Sala et al. (1999) introduced the pattern-span paradigm to assess static visual-spatial matrix memory separately from sequential spatial span.
   - Shepard & Metzler (1971) and Vandenberg & Kuse (1978) established mental rotation tasks distinguishing rigid spatial transformations from chiral mirror reflections.

### 2.2 Construct Boundaries, Population Fit & Validation Requirements
- **V1 Overlap with Memory Domain:** `visuospatial_pattern_matrix` inherently engages visual short-term memory. It is classified under **Visuospatial Ability** rather than **Memory** because it eliminates semantic objects and verbal labels (used in M2's `memory_object_recall` and `memory_pair_match`), probing abstract 2D `(row, col)` matrix configuration; nevertheless, **functional overlap with visual short-term memory is explicitly acknowledged**.
- **Non-Equivalence Statements:**
  - `visuospatial_pattern_matrix` is *inspired by* Della Sala et al. (1999) and is **not** equivalent to the standardized Visual Patterns Test (VPT).
  - `visuospatial_mental_rotation` is a **2D planar polyomino adaptation** and is **not** equivalent to Shepard & Metzler's (1971) 3D perspective-cube paradigm.
- **Evidence Required Before Claiming Clinical Validity/Reliability:** Test-retest reliability ($r$ / ICC), internal consistency, convergent/discriminant comparison against IRB-approved Urdu/Sindhi-adapted standardized instruments, and local Pakistani older-adult norms stratified by age and schooling. Until then, **all M3 scores and derived indices are strictly experimental and descriptive**.

### 2.3 Academic References
- Della Sala, S., Gray, C., Baddeley, A., Allamano, N., & Wilson, L. (1999). Pattern span: A tool for unwelding visuo-spatial memory. *Neuropsychologia*, 37(10), 1189–1199. https://doi.org/10.1016/S0028-3932(98)00159-6
- Diamond, A. (2013). Executive functions. *Annual Review of Psychology*, 64(1), 135–168. https://doi.org/10.1146/annurev-psych-113011-143750
- Miyake, A., Friedman, N. P., Emerson, M. J., Witzki, A. H., Howerter, A., & Wager, T. D. (2000). The unity and diversity of executive functions and their contributions to complex "frontal lobe" tasks: A latent variable analysis. *Cognitive Psychology*, 41(1), 49–100. https://doi.org/10.1006/cogp.1999.0734
- Monsell, S. (2003). Task switching. *Trends in Cognitive Sciences*, 7(3), 134–140. https://doi.org/10.1016/S1364-6613(03)00028-7
- Shallice, T. (1982). Specific impairments of planning. *Philosophical Transactions of the Royal Society of London. Series B, Biological Sciences*, 298(1089), 199–209. https://doi.org/10.1098/rstb.1982.0082
- Shepard, R. N., & Metzler, J. (1971). Mental rotation of three-dimensional objects. *Science*, 171(3972), 701–703. https://doi.org/10.1126/science.171.3972.701
- Vandenberg, S. G., & Kuse, A. R. (1978). Mental rotations, a group test of three-dimensional spatial visualization. *Perceptual and Motor Skills*, 47(2), 599–604. https://doi.org/10.2466/pms.1978.47.2.599

---

## 3. Proposed Activities and Full Specifications

### 3.1 Executive Function — Activity E1: Alternating Cue-Rule Classification (`executive_cue_switch`, `v1`)

1. **Cognitive Construct:** Exploratory rule-set shifting under alternating visual classification cues (`Shape` vs. `Size`).
2. **Research Rationale & References:** Adapted from task-switching paradigms (Miyake et al., 2000; Monsell, 2003) contrasting rule-repeat vs. rule-switch transitions within the same session.
3. **Participant Instructions:** *"Look at the rule badge at the top: **Shape** (Circle or Square) or **Size** (Large or Small). Tap the matching choice below. The rule may change between steps."*
4. **Practice Trials & Retry Policy:**
   - 2 ungraded comprehension trials before Trial 1: Practice 1 (`shape`: `large_circle` → expects `circle`), Practice 2 (`size`: `small_square` → expects `small`).
   - Incorrect practice tap displays gentle corrective feedback (*"Check the rule badge at the top and try again"*). After 2 failed attempts on the same practice item, the matching button highlights with an explanatory hint for a 3rd guided confirmation; exiting during practice creates no `AssessmentSessions` row.
5. **Exact Verified 12-Trial Cue & Stimulus Schedule:**
   - **Trial 1 (`t1`) is explicitly excluded from switch/repeat classification** (`transitionType = 'baseline_first'`, `isSwitchTrial = null`).
   - Only `t2..t12` (`11` transitions) are classified as `repeat` or `switch`.
   - **Template A (`seed.isEven`):** `[shape, shape, size, size, shape, shape, size, size, shape, size, size, shape]`
   - **Template B (`seed.isOdd` — cues reversed):** `[size, size, shape, shape, size, size, shape, shape, size, shape, shape, size]`

   | Trial | Tier | Stimulus | Template A Cue | Expected (Template A) | Template B Cue | Expected (Template B) | Transition (`t2..t12`) |
   |---|---|---|---|---|---|---|---|
   | `t1` | 1 | `large_circle` | `shape` | `circle` | `size` | `large` | `baseline_first` (excluded) |
   | `t2` | 1 | `small_circle` | `shape` | `circle` | `size` | `small` | `repeat` (#1) |
   | `t3` | 1 | `large_circle` | `size` | `large` | `shape` | `circle` | `switch` (#1) |
   | `t4` | 1 | `small_circle` | `size` | `small` | `shape` | `circle` | `repeat` (#2) |
   | `t5` | 2 | `large_square` | `shape` | `square` | `size` | `large` | `switch` (#2) |
   | `t6` | 2 | `small_square` | `shape` | `square` | `size` | `small` | `repeat` (#3) |
   | `t7` | 2 | `small_circle` | `size` | `small` | `shape` | `circle` | `switch` (#3) |
   | `t8` | 2 | `large_square` | `size` | `large` | `shape` | `square` | `repeat` (#4) |
   | `t9` | 3 | `large_circle` | `shape` | `circle` | `size` | `large` | `switch` (#4) |
   | `t10` | 3 | `large_square` | `size` | `large` | `shape` | `square` | `switch` (#5) |
   | `t11` | 3 | `small_square` | `size` | `small` | `shape` | `square` | `repeat` (#5) |
   | `t12` | 3 | `small_square` | `shape` | `square` | `size` | `small` | `switch` (#6) |

   - **Programmatically Verified Balance Table (Both Templates):**

   | Check Dimension | Template A Actual | Template B Actual | Target |
   |---|---|---|---|
   | Total trials | `12` (`4` per tier) | `12` (`4` per tier) | `12` (`4/4/4`) |
   | Stimulus counts | `large_circle: 3`, `small_circle: 3`, `large_square: 3`, `small_square: 3` | `large_circle: 3`, `small_circle: 3`, `large_square: 3`, `small_square: 3` | `3` each |
   | Cue counts | `shape: 6`, `size: 6` (`2+2` per tier) | `shape: 6`, `size: 6` (`2+2` per tier) | `6 shape / 6 size` |
   | `shape` cue expected | `circle: 3` (`t1,t2,t9`), `square: 3` (`t5,t6,t12`) | `circle: 3` (`t3,t4,t7`), `square: 3` (`t8,t10,t11`) | `3 circle / 3 square` |
   | `size` cue expected | `large: 3` (`t3,t8,t10`), `small: 3` (`t4,t7,t11`) | `large: 3` (`t1,t5,t9`), `small: 3` (`t2,t6,t12`) | `3 large / 3 small` |
   | Transitions (`t2..t12`) | `1 baseline_first`, `5 repeat`, `6 switch` | `1 baseline_first`, `5 repeat`, `6 switch` | `1 + 5 + 6 = 12` |
   | Consecutive identical `(cue, stimulus)` | `0` (`[]`) | `0` (`[]`) | `0` |

   *(Note: `t11` and `t12` share `small_square` under opposite cues—switch #6—so no `(cue, shape, size)` trial repeats consecutively.)*
6. **Difficulty Progression:** Tier 1 (`t1..t4`: 1 switch), Tier 2 (`t5..t8`: 2 switches), Tier 3 (`t9..t12`: 3 switches).
7. **Trial Count & Duration:** `12` scored trials (~`1.5–2.5 min`).
8. **Response Types & Timeout Behavior:** Forced 2-choice tap; `12,000 ms` window; timeout records `isCorrect = false`, `isMissed = true`, `responseTimeMs = 12000`, `timeoutReason = 'timeout_no_input'`.
9. **Raw Response Data (`responsePayloadJson`):** `tier`, `activeCue`, `previousCue`, `transitionType` (`'baseline_first'` | `'repeat'` | `'switch'`), `isSwitchTrial` (`bool?`), `stimulusShape`, `stimulusSize`, `expectedChoice`, `selectedChoice`, `timeoutReason`. *(No `isPerseverativeError` field is stored.)*
10. **Accuracy & Partial Scoring:** Exact binary accuracy (`isCorrect = (selectedChoice == expectedChoice)`).
11. **Exploratory Response-Time & Error Features (`explanationJson`):**
    - `repeatTrialCount` (`5`), `switchTrialCount` (`6`), `repeatValidCorrectRtCount`, `switchValidCorrectRtCount`, `repeatAccuracyPct`, `switchAccuracyPct`, `repeatMeanRtMs`, `switchMeanRtMs`, `exploratorySwitchCostRtMs` (`switchMeanRtMs - repeatMeanRtMs`, computed **only when** both `repeatValidCorrectRtCount >= 2` and `switchValidCorrectRtCount >= 2`, else `null`), `switchErrorCount`.
    - **Exploratory Scope Notice:** `exploratorySwitchCostRtMs` is strictly an exploratory prototype feature, **not** a validated clinical measurement.
12. **Confounders:** Visual acuity (`small` vs. `large`), cue-word reading speed, motor latency, fatigue.
13. **Localization (`en`, `ur`, `sd`):** Localized cue badges and button labels; center stimulus inside `Directionality.ltr`.

---

### 3.2 Executive Function — Activity E2: Rule-Constrained Sequential Planning (`executive_step_sequencing`, `v1`)

1. **Cognitive Construct:** Exploratory sequential ordering, working-memory tracking, and rule-constrained inhibition of prepotent ascending habits (Shallice, 1982; Diamond, 2013). *(Explicitly stated: `6` trials provide **exploratory prototype observations only**.)*
2. **Research Rationale & References:** Informed by planning and rule-inhibition models (Shallice, 1982; Miyake et al., 2000; Diamond, 2013) without reproducing proprietary trail-making or tower tasks.
3. **Participant Instructions:** *"Tap the tiles in the exact order asked at the top. Each tile shows both dots and a number. Think through your order before tapping."*
4. **Practice Trials:** 1 ungraded 3-tile ascending trial (`[1, 2, 3]`) with gentle retry prompt if tapped out of order.
5. **Exact Tile Semantics, Mechanics & All 6 Trial Specifications:**
   - **Tile Identifiers & Display:** Each tile has a stable integer **`tileId`** equal to its displayed numeral (`1..6`) paired with matching dot count (`1..6` dots), placed at a shuffled `slotIndex` (`0..3` or `0..5`) persisted in `tilePositions: Map<String, int>` (`slotIndex -> tileId`).
   - **Sequence Representation:** `expectedSequence` (`List<int>`) and `selectedSequence` (`List<int>`) both store chronological **`tileId`** values (e.g., `[1, 2, 3, 4]`, `[6, 5, 4, 2]`).
   - **Duplicate-Tap Handling:** Tapping a `tileId` already present in `selectedSequence` is **ignored** (no-op; tile displays its tap-order badge `#1..#4`).
   - **Distractor Behavior (Tier 3):** Dashed-outline distractor tiles (`isDistractor: true`) **are accepted** into `selectedSequence` with a neutral selection ring. **No immediate correctness/error feedback is shown mid-trial** so unassisted rule inhibition and planning errors are captured cleanly.
   - **Maximum Unique Selections & Completion Condition:** `maxUniqueSelections = 4` (`expectedSequence.length`) across all 6 trials. The trial automatically submits and locks (`_trialLocked = true`) as soon as `selectedSequence.length == 4`.

   | Trial | Tier | Grid | All Rendered `tileId`s | `distractorIds` | `ruleType` | `expectedSequence` (`tileId`s) | `maxUniqueSelections` | Window |
   |---|---|---|---|---|---|---|---|---|
   | `t1` | 1 | `2×2` | `[1, 2, 3, 4]` | `[]` | `ascending` | `[1, 2, 3, 4]` | `4` | `25,000 ms` |
   | `t2` | 1 | `2×2` | `[2, 3, 5, 6]` | `[]` | `ascending` | `[2, 3, 5, 6]` | `4` | `25,000 ms` |
   | `t3` | 2 | `2×2` | `[1, 2, 3, 4]` | `[]` | `descending` | `[4, 3, 2, 1]` | `4` | `30,000 ms` |
   | `t4` | 2 | `2×2` | `[2, 4, 5, 6]` | `[]` | `descending` | `[6, 5, 4, 2]` | `4` | `30,000 ms` |
   | `t5` | 3 | `2×3` | `[1, 2, 3, 4, 5, 6]` | `[2, 5]` | `filtered_ascending` | `[1, 3, 4, 6]` | `4` | `35,000 ms` |
   | `t6` | 3 | `2×3` | `[1, 2, 3, 4, 5, 6]` | `[3, 6]` | `filtered_ascending` | `[1, 2, 4, 5]` | `4` | `35,000 ms` |

6. **Difficulty Progression:** Tier 1 (ascending), Tier 2 (descending — inhibits ascending habit), Tier 3 (filtered ascending ignoring 2 dashed distractors).
7. **Trial Count & Duration:** `6` scored trials (~`2.0–3.0 min`), explicitly exploratory.
8. **Response Types & Timeout with Partial Selections:** If `responseWindowMs` expires when `selectedSequence.length < 4`, logs `isMissed = true`, `isCorrect = false`, `responseTimeMs = trialTimeoutMs`, saves the partial `selectedSequence`, computes `positionalMatchCount` & `positionalMatchRatio` over the partial taps, and records `timeoutReason = selectedSequence.isEmpty ? 'timeout_no_input' : 'timeout_partial_sequence'`.
9. **Raw Response Data (`responsePayloadJson`):**
   - `tier`, `ruleType`, `tilePositions`, `distractorIds`, `expectedSequence`, `selectedSequence`, `firstResponseLatencyMs` (ms from grid render to 1st tap; `null` if empty), `interStepLatenciesMs`, `positionalMatchCount`, `positionalMatchRatio`, `distractorIntrusionCount`, `timeoutReason`.
   - *Naming Note:* `firstResponseLatencyMs` replaces `firstMoveLatencyMs` because initial tap latency combines visual search, ordering, and motor initiation rather than isolating pure cognitive planning.
10. **Chosen Scoring Approach — Option A (`positionalMatchCount` & `positionalMatchRatio`):**
    - **Decision & Rationale:** Preserves exact index-aligned positional agreement rather than strict prefix length so a single early transposition (e.g. `[2, 1, 3, 4]`) still credits aligned later steps (`2/4 = 0.50`) and handles partial timeout sequences symmetrically. Explicitly defined as **exact positional agreement**, **not** longest unbroken prefix or general ordering similarity.
    - **Formulas:** Given `expectedSequence` $E = [e_0, \dots, e_{L-1}]$ ($L = 4$) and `selectedSequence` $S = [s_0, \dots, s_{m-1}]$ ($0 \le m \le L$):
      $$\text{positionalMatchCount} = \sum_{j=0}^{\min(m, L)-1} \mathbb{I}(s_j = e_j), \qquad \text{positionalMatchRatio} = \frac{\text{positionalMatchCount}}{L}$$
    - **Worked Examples:**
      - Exact: $E=[1,2,3,4], S=[1,2,3,4] \implies \text{positionalMatchCount}=4,\; \text{positionalMatchRatio}=1.0,\; \text{isCorrect}=\text{true}$.
      - Partial transposition: $E=[1,2,3,4], S=[1,2,4,3] \implies \text{positionalMatchCount}=2,\; \text{positionalMatchRatio}=0.50,\; \text{isCorrect}=\text{false}$.
      - Partial timeout: $E=[4,3,2,1], S=[4,3] \implies \text{positionalMatchCount}=2,\; \text{positionalMatchRatio}=0.50,\; \text{isCorrect}=\text{false},\; \text{isMissed}=\text{true}$.
      - Shifted scramble: $E=[1,2,3,4], S=[2,3,4,1] \implies \text{positionalMatchCount}=0,\; \text{positionalMatchRatio}=0.0,\; \text{isCorrect}=\text{false}$.
11. **Response-Time & Error Features (`explanationJson`):** `meanFirstResponseLatencyMs`, `meanPositionalMatchPct`, `totalDistractorIntrusions`, `descendingErrorTrials`, `exploratoryPrototypeNotice: true`.
12. **Confounders:** Numeracy limits (mitigated by dot patterns), tremor, visual search span on `2×3`.
13. **Localization (`en`, `ur`, `sd`):** Localized rule headers; `2×2` and `2×3` tile grids wrapped in `Directionality(textDirection: TextDirection.ltr)`.

---

### 3.3 Visuospatial Ability — Activity V1: Grid Pattern Matrix Recall (`visuospatial_pattern_matrix`, `v1`)

1. **Cognitive Construct & Domain Justification:** Static visuospatial working-memory configuration recall (`(row, col)` matrix binding). Classified under Visuospatial Ability (distinct from M2's object-based Memory tasks) while explicitly acknowledging functional overlap with visual short-term memory.
2. **Research Rationale & References:** *Inspired by* Della Sala et al. (1999) pattern-span paradigm; **not** equivalent to the standardized Visual Patterns Test (VPT).
3. **Participant Instructions:** *"Watch which squares light up in the grid. After they disappear, tap the exact same squares and press Confirm."*
4. **Practice Trials:** 1 ungraded `2×2` grid with `2` active cells (`4.0s` study) before Trial 1.
5. **Controlled Exposure & Bounded Deterministic Pattern Generation:**
   - **Controlled Exposure:** Constant **`4,000 ms` (`4.0s`) study exposure** and **`1,000 ms` (`1.0s`) retention** across all 8 trials/tiers (eliminating exposure-duration confounding).
   - **Mandatory Pattern Constraints (every trial):**
     1. Occupies `>= 2` distinct rows AND `>= 2` distinct columns.
     2. Upper-half & lower-half coverage (`>= 1` cell in `row < rows ~/ 2` and `>= 1` cell in `row >= rows / 2`).
     3. Not a straight horizontal, vertical, or main-diagonal line; bounded adjacency (max orthogonal neighbors per cell `<= 2` for $K \le 4$, `<= 3` for $K = 5$).
     4. Non-duplicate `targetCells` set across all trials in the session.
   - **Bounded Attempt Limit & Explicit Fallback / Failure Policy:**
     - `maxGenerationAttempts = 200` per trial using `Random(sessionSeed)` (deterministic for identical `seed`).
     - If `200` attempts are exhausted without a valid non-duplicate pattern, the generator checks a pre-verified tier fallback list (`kFallbackPatterns[tier]`, tested at unit-test time against all 4 constraints above), selects the first entry not in `usedLayouts`, and **validates it with the exact same `isValidPattern(...)` function**.
     - If even all fallback patterns are exhausted or fail validation, the generator throws `StateError('V1 pattern generation failed after $maxGenerationAttempts attempts')` — **never looping infinitely or silently relaxing constraints**.
6. **Difficulty Progression (8 trials):** Tier 1 (`t1..t3`: `3×3`, $K=3$, `20s`), Tier 2 (`t4..t6`: `3×4`, $K=4$, `25s`), Tier 3 (`t7..t8`: `4×4`, $K=5$, `25s`). Unequal `3/3/2` split is a fatigue-limiting prototype limitation.
7. **Trial Count & Duration:** `8` scored trials (~`2.5–3.5 min`).
8. **Response Types & Timeout Behavior:** Multi-cell toggle + Confirm (`_trialLocked` guard). Timeout preserves `selectedCells`, sets `isMissed = true`, `isCorrect = false`, `responseTimeMs = trialTimeoutMs`, `timeoutReason = selectedCells.isEmpty ? 'timeout_no_input' : 'timeout_before_confirm'`.
9. **Raw Response Data (`responsePayloadJson`):** `tier`, `rows`, `cols`, `targetCount`, `selectedCount`, `targetCells`, `selectedCells`, `hits`, `omissions`, `falseAlarms`, `partialPatternRatio`, `jaccardOverlap`, `usedFallbackPattern` (`bool`), `timeoutReason`.
10. **Accuracy & Partial-Response / Timeout Scoring:**
    - Exact match: `isCorrect = (hits == K && omissions == 0 && falseAlarms == 0)`.
    - Partial/timeout metrics: $\text{partialPatternRatio} = \frac{\text{hits}}{K}$, $\text{jaccardOverlap} = \frac{|T \cap S|}{|T \cup S|}$.
11. **Response-Time & Error Features (`explanationJson`):** `meanPartialPatternPct`, `meanJaccardPct`, `totalHits`, `totalOmissions`, `totalFalseAlarms`, `tierBreakdown`.
12. **Confounders:** Finger occlusion on `4×4`, visual contrast sensitivity, device aspect ratio (mitigated via `AspectRatio` + `>= 64dp` cells).
13. **Localization (`en`, `ur`, `sd`):** Localized instructions and Confirm label; matrix inside `Directionality(textDirection: TextDirection.ltr)`.

---

### 3.4 Visuospatial Ability — Activity V2: 2D Mental Rotation & Mirror Discrimination (`visuospatial_mental_rotation`, `v1`)

1. **Cognitive Construct:** 2D planar mental rotation and chiral mirror discrimination.
2. **Research Rationale & References:** Adapted from Shepard & Metzler (1971) and Vandenberg & Kuse (1978); **explicitly a 2D planar polyomino adaptation, NOT equivalent to the 3D cube paradigm**.
3. **Participant Instructions:** *"Look at the reference shape at the top. Tap the one shape below that matches it after turning—do not pick flipped mirror shapes."*
4. **Practice Trials:** 1 ungraded `4`-block trial (`0°` reference vs. 3 choices: `90°` match, mirror, structural distractor) before Trial 1.
5. **Balanced Design & Mathematical Rotational-Equivalence Verification:**
   - **Constant 3 Choices Across All 9 Trials (`33.3%` chance baseline):** 1 rotated target + 1 chiral mirror distractor + 1 structural variant distractor.
   - **Angle Counterbalancing Within Comparable Complexity Blocks:**
     - Block 1 (`t1..t3`, 4-block shapes): `{90°, 180°, 270°}` (shuffled).
     - Block 2 (`t4..t6`, 4-block shapes): `{90°, 180°, 270°}` (shuffled).
     - Block 3 (`t7..t9`, 5-block shapes): `{90°, 180°, 270°}` (shuffled).
   - **Shortest Angular Disparity:** $\Delta\theta = \min(\theta, 360^\circ - \theta) \in \{90^\circ, 180^\circ\}$ (`90°` and `270°` both map to **`90°` shortest disparity**; `180°` maps to **`180°`**).
   - **Balanced Correct-Option Screen Positions:** `expectedOptionIndex` (`0, 1, 2`) appears **3 times each** across the 9 trials (`[0, 0, 0, 1, 1, 1, 2, 2, 2]` shuffled via `Random(sessionSeed)`).
   - **Canonical Rotation-Invariant Signature & Equality Rules:**
     Let `normalize(coords, anchor)` translate `(coords, anchor)` so $\min(x)=0, \min(y)=0$, sort `coords` lexicographically, and serialize `'coords|anchor'`. Define:
     $$\text{rotationInvariantKey}(C, A) = \min_{k \in \{0,1,2,3\}} \text{normalize}\!\left(R_{90^\circ}^k(C),\; R_{90^\circ}^k(A)\right)$$
     Two shapes $(C_1, A_1)$ and $(C_2, A_2)$ are **rotationally equivalent** iff `rotationInvariantKey(C1, A1) == rotationInvariantKey(C2, A2)`.
     - **Enforced Generator Invariants (up to `maxAttempts = 100`, else `StateError`):**
       1. Target option has `rotationInvariantKey(target) == rotationInvariantKey(reference)`.
       2. Mirror distractor (`M(x,y) = (-x, y)` applied consistently to both `coords` and `anchor`) has `rotationInvariantKey(mirror) != rotationInvariantKey(reference)` (strict chirality).
       3. Structural distractor has `rotationInvariantKey(structural) != rotationInvariantKey(reference)` AND `!= rotationInvariantKey(mirror)`.
       4. Rendered `normalize(target) != normalize(mirror)` and `!= normalize(structural)`.
       5. Visual anchor marker renders directly at the transformed `anchor` cell `(ax, ay)`.
     - *(Verified programmatically on `4`-block `L4` and `5`-block `F5`, `P5`, `N5` catalogs: all pass chirality and pairwise structural distinctness.)*
6. **Difficulty Progression:** `4`-block shapes (`t1..t6`) → `5`-block shapes (`t7..t9`); cross-tier RT differences are **never** interpreted as pure rotation effects.
7. **Trial Count & Duration:** `9` scored trials (~`2.0–3.0 min`).
8. **Response Types & Timeout Behavior:** Forced 3-choice tap; `22,000 ms` (4-block) / `25,000 ms` (5-block); timeout logs `isMissed = true`, `isCorrect = false`, `responseTimeMs = trialTimeoutMs`, `timeoutReason = 'timeout_no_input'`.
9. **Raw Response Data (`responsePayloadJson`):** `tier`, `complexityBlocks`, `shapeId`, `rotationAngleDeg`, `angularDisparityDeg`, `expectedOptionIndex`, `selectedOptionIndex`, `selectedRole`, `pickedMirrorError`, `timeoutReason` *(while exact `referenceCoords`, `referenceAnchor`, and `options` transformed `coords`/`anchor` are persisted in `sessionPlanJson`)*.
10. **Accuracy & Partial Scoring:** Exact binary accuracy (`isCorrect = (selectedOptionIndex == expectedOptionIndex)`).
11. **Exploratory Angle Features (`explanationJson`):** `mirrorErrorCount`, `structuralErrorCount`, and—**computed ONLY within comparable 4-block trials when BOTH `validCorrect90Count >= 2` AND `validCorrect180Count >= 2`**—`meanRt90DegMs`, `meanRt180DegMs`, `exploratoryDisparityDeltaMs` (`meanRt180DegMs - meanRt90DegMs`), else `angleDisparityMetricsAvailable: false` and `exploratoryDisparityDeltaMs: null`.
12. **Confounders:** Refractive error, abstract geometry unfamiliarity, impulsive guessing.
13. **Localization (`en`, `ur`, `sd`):** Localized prompts; `CustomPaint` canvases and option row strictly wrapped in `Directionality(textDirection: TextDirection.ltr)`.

---

## 4. Shared Architecture, Output Contracts & Reproducibility

### 4.1 Common vs. Activity-Specific Feature Contracts
1. **Common Feature Extraction (`FeatureExtractor` → `PerformanceFeatures`):** Computes `correctCount`, `incorrectCount`, `missedCount`, `validTimedResponseCount`, `accuracyPct`, `meanRtMs`, `medianRtMs`, population `rtStdMs`, `completionTimeMs`, `responseConsistencyIndex`.
2. **Activity-Specific Metric Extractors (`ActivityMetricExtractor` → `AnalysisResults.explanationJson`):**
   - `executive_cue_switch` → `{repeatTrialCount, switchTrialCount, repeatValidCorrectRtCount, switchValidCorrectRtCount, repeatAccuracyPct, switchAccuracyPct, repeatMeanRtMs, switchMeanRtMs, exploratorySwitchCostRtMs, switchErrorCount}`
   - `executive_step_sequencing` → `{meanFirstResponseLatencyMs, meanPositionalMatchPct, totalDistractorIntrusions, descendingErrorTrials, exploratoryPrototypeNotice}`
   - `visuospatial_pattern_matrix` → `{meanPartialPatternPct, meanJaccardPct, totalHits, totalOmissions, totalFalseAlarms, tierBreakdown}`
   - `visuospatial_mental_rotation` → `{mirrorErrorCount, structuralErrorCount, angleDisparityMetricsAvailable, validCorrect90Count, validCorrect180Count, meanRt90DegMs, meanRt180DegMs, exploratoryDisparityDeltaMs}`

### 4.2 Exact Reproducibility Input Contract
Re-running scoring/analytics deterministically requires **all** of the following persisted inputs (response rows alone are insufficient for session-level duration and scheduled trial count):
1. **Raw Response-Derived Activity Metrics (`ActivityMetricExtractor`):** `activityCode`, `activityVersion`, `SessionPlan` (`sessionPlanJson` for trial metadata if needed), and `List<AssessmentResponseRecord>` ordered by `sequenceOrder`.
2. **Session-Level Features (`FeatureExtractor` → `PerformanceFeatures`):**
   - `AssessmentSessionRecord.activityCode`
   - `AssessmentSessionRecord.activityVersion`
   - `AssessmentSessionRecord.sessionPlanJson` (supplies `totalScheduledTrials = plan.trials.length`)
   - `AssessmentSessionRecord.totalDurationMs` / `activeElapsedMs` (supplies authoritative `completionTimeMs`)
   - `List<AssessmentResponseRecord>` (all persisted rows for `sessionId`)
   - `FeatureExtractor.engineVersion` (e.g. `'descriptive_m3_v1'`)
3. **Final Analysis Result (`AnalysisResults`):** `PerformanceFeatureRecord` + `ActivitySpecificMetrics` + `engineVersion` reproduce identical `summaryBand` and `explanationJson` (excluding generated UUIDs and wall-clock timestamps).

### 4.3 Proposed `v2 -> v3` Activation Migration (Deferred to Implementation)
Data/activation migration only (`schemaVersion = 3`, zero table alterations):
```sql
UPDATE assessment_types SET is_active = 1 WHERE id IN ('executive', 'visuospatial');
```

---

## 5. Evaluation, Migration & Acceptance Testing Plan

*(All 24 existing M1+M2 tests remain untouched and passing.)*

1. **E1 Generator & Extractor Tests:** Assert `12` trials, `6 shape / 6 size`, Trial 1 `baseline_first`, `5 repeat / 6 switch`, `3` of each of the 4 stimuli, `3/3` cue-specific expected balance in **both** Template A (`seed` even) and Template B (`seed` odd), zero consecutive identical `(cue, stimulus)`, and `exploratorySwitchCostRtMs == null` when `< 2` valid correct responses per bin.
2. **E2 Generator, Controller & Scoring Tests:** Assert exact 6-trial table, duplicate-tap ignore (`maxUniqueSelections = 4`), Tier 3 distractor tap acceptance without immediate error feedback, exact `positionalMatchCount` / `positionalMatchRatio` across exact, transposed, scrambled, and `timeout_partial_sequence` cases, and `firstResponseLatencyMs` logging.
3. **V1 Pattern Generation & Scoring Tests:** Assert constant `4,000 ms` study / `1,000 ms` retention across all tiers, row/column/half-grid/adjacency/anti-line constraints across all 8 trials, duplicate-pattern rejection, **attempt-limit exhaustion (`maxGenerationAttempts = 200`) triggering fallback validation or throwing `StateError`**, and partial/timeout `partialPatternRatio` + `jaccardOverlap`.
4. **V2 Rotational Uniqueness & Position Tests:** Assert `rotationInvariantKey` rejects a deliberately injected rotated-target structural distractor, verify strict target chirality against mirror, verify `3/3/3` screen-position balancing, verify `270° → 90°` disparity mapping, verify consistent anchor transformation, and verify `angleDisparityMetricsAvailable == false` when `< 2` valid correct trials exist in either bin.
5. **Reproducibility & Recovery Tests:**
   - Reconstruct `PerformanceFeatures` and `AnalysisResults` from persisted `(AssessmentSessionRecord, List<AssessmentResponseRecord>, engineVersion)` alone and assert field-for-field equality with original stored outputs.
   - Verify crash/restart recovery uses persisted `sessionPlanJson` geometry/stimuli directly without consulting generator logic.
6. **Genuine `v2 -> v3` Migration Test (`m3_migration_test.dart`):**
   1. Create an authentic `schemaVersion = 2` SQLite database (`PRAGMA user_version = 2`) with v2 schema (`activity_code`, `uq_responses_session_trial`, `valid_timed_response_count`, `response_consistency_index`).
   2. Populate representative M1 `user_profiles` and M2 `assessment_sessions`, `assessment_responses`, `performance_features`, and `analysis_results`.
   3. Open `AppDatabase` (`schemaVersion = 3`) to execute `v2 -> v3` migration.
   4. Assert all M1 and M2 rows remain intact.
   5. Assert `executive` and `visuospatial` become `isActive = true` (and `memory`/`attention` stay `true`).
   6. Assert `PRAGMA user_version == 3`.
   7. Separately initialize a fresh `schemaVersion = 3` in-memory DB and assert `onCreate` seeds all 4 domains active.
7. **Multilingual RTL & Accessibility Widget Tests (`en`, `ur`, `sd`):** Verify `360×640` + `largeTextEnabled: true` renders zero overflows, `>= 48×48 dp` tap targets, RTL text, and explicit `Directionality.ltr` on E2/V1/V2 spatial stimuli.

---

## 6. Risks, Limitations & Revision History

### Remaining Unresolved Research Limitations
1. Small trial counts (`6–12` trials) limit statistical stability for derived exploratory indices (`exploratorySwitchCostRtMs`, `exploratoryDisparityDeltaMs`).
2. Formal schooling, numeracy, and abstract geometry familiarity remain potential confounders among Pakistani older adults.
3. No local Pakistani normative distributions or IRB-approved clinical validity data exist yet; all tasks remain non-diagnostic research prototypes.

### Revision History

| Version | Date | Summary |
|---|---|---|
| `v1.0` | `2026-12-03` | Initial Milestone 3 technical design for Executive Function & Visuospatial Ability. |
| `v2.0` | `2026-12-03` | Addressed Round 2 review feedback on transitions, partial scoring, constant V1 exposure, V2 choice/angle balancing, and shared architecture separation. |
| `v3.0` | `2026-12-03` | **Round 3 Final Audit Corrections:** (1) Replaced E1 stimulus table with mathematically verified 12-trial schedule balanced `3/3` for both cues in Templates A & B, with explicit expected choices for both templates. (2) Chose Option A for E2 (`positionalMatchCount` / `positionalMatchRatio`), clarified `tileId` (`1..6`) vs `slotIndex`, duplicate/distractor tap handling, and exact worked examples. (3) Defined canonical `rotationInvariantKey(coords, anchor)` checking normalized geometry + anchor across all 4 rotations, with explicit `StateError` failure policy. (4) Added V1 `maxGenerationAttempts = 200` bound, validated deterministic fallback list, and `StateError` exhaustion policy. (5) Corrected reproducibility input contract (`AssessmentSessionRecord` + `AssessmentResponseRecord`s + `sessionPlanJson` + `engineVersion`). (6) Specified full 7-step `v2 -> v3` migration verification test. |
