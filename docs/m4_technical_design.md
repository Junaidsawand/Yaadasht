# Yaadasht — Milestone 4.0 Technical Design & Research Specification
## Analytics & Explainability Engine

**Document Version:** `v3.1` (Blockers Resolved & Open Decisions Closed — Pending Final Authorization & `FR-09` Reconciliation Before M4 Coding)  
**Project:** Yaadasht (`یادداشت`) — AI-Assisted, Multilingual, Offline-First Cognitive Screening Research Prototype  
**Baseline Repository Checkpoint:** `9e7845a` (Post-M3 commit on `main`)  
**Verified Schema Version:** `schemaVersion = 3` (`mobile/lib/core/database/app_database.dart`)  

> **Research & Non-Diagnostic Boundary:** Yaadasht is an offline-first academic research prototype for descriptive behavioral performance tracking. Neither Milestone 4 nor any analytical output diagnoses Alzheimer's disease, dementia, Mild Cognitive Impairment (MCI), or any neurological condition, nor does M4 compute clinical risk classifications, population norms, sensitivity/specificity metrics, or LLM-generated interpretations.

---

## 1. Executive Summary

Milestone 4.0 (M4.0) adds a deterministic, reproducible, offline-first **Analytics & Explainability Layer** on top of the completed M1–M3 foundation. It transforms persisted session telemetry (`AssessmentSessions`, `AssessmentResponses`, `PerformanceFeatures`, `AnalysisResults`) into structured **Data Quality Reports**, **Metric Eligibility Decisions**, **Session / Domain / Activity Descriptive Summaries**, **Canonical-Config-Verified Longitudinal Comparisons**, and **Rule-Based, Language-Independent Explanation Items** ready for English (`en`), Urdu (`ur`), and Sindhi (`sd`) localization.

### Core M4.0 Architectural Position
1. **Strict Reuse:** Preserves `AppDatabase` (`schemaVersion = 3`), `AssessmentRepository`, `FeatureExtractor`, `ActivityMetricExtractor`, and all M1–M3 tests/activities untouched.
2. **Zero Database Migration for M4.0:** Existing SQLite tables and indexes (`idx_sessions_profile_started`, `uq_responses_session_trial`, `performance_features`, `analysis_results`) capture the behavioral telemetry needed for descriptive analytics, while gaps in historical lifecycle logging (such as prior pauses on completed sessions or empty abandoned attempts) are handled transparently via explicit `unknown` / `unverified` states rather than heuristic guessing.
3. **Rule-Based Explainability (Not an ML/AI Model):** All interpretations are deterministic mappings from verified numerical observations and explicit eligibility/comparability reason codes to parameterized localization keys.

---

## 2. Existing Architecture Inspection Findings

Full inspection of the repository at `9e7845a` established the following concrete facts, capabilities, and technical debt affecting M4.

### 2.1 Actual Project Architecture & Key Files
- **Framework & State:** Flutter (`sdk: ^3.7.2`), Riverpod (`^2.6.1`, `app_providers.dart`), GoRouter (`^14.8.1`, `app/router.dart`), Drift SQLite (`^2.26.0`, `app_database.dart`, `tables.dart`), `shared_preferences` (`^2.5.2`), `uuid` (`^4.5.1`). Note: `fl_chart` and PDF packages (`pdf`, `printing`) are **not** in `mobile/pubspec.yaml` and are deferred to later UI/reporting milestones.
- **Presentation & Navigation:** Placeholder screens exist at `mobile/lib/features/history/history_screen.dart` (currently displays a `StatusPill` and `sessionCountProvider` total) and `mobile/lib/features/reports/reports_screen.dart` (M5 placeholder).
- **Assessment Lifecycle:** `AssessmentSessionController` (`mobile/lib/features/assessments/shared/assessment_session_controller.dart`) transitions through `SessionPhase` (`idle -> instructions -> activeTrial <-> paused -> completing -> completed`, or terminal `abandoned`). Instructions and ungraded practice occur in `SessionPhase.instructions`; `createSession` (`startedAt`) is called inside `startScoredSession` when scored trials begin; monotonic Dart `Stopwatch` timers exclude pause periods; atomic completion runs via `AssessmentRepository.completeSession(...)`.

### 2.2 Existing Database Schema & Version (`schemaVersion = 3`)
Verified from `mobile/lib/core/database/app_database.dart` and `tables.dart`:
- `user_profiles` (`UserProfileRecord`): `id` (PK), `display_name` (2..40), `role`, `age_bracket` (nullable), `preferred_locale`, `large_text_enabled`, `created_at`, `updated_at`.
- `assessment_types` (`AssessmentTypeRecord`): `id` (`'memory'`, `'attention'`, `'executive'`, `'visuospatial'`), `domain_code` (UNIQUE), `version`, `default_trial_count`, `is_active` (`true` for all 4 domains in v3), `created_at`.
- `assessment_sessions` (`AssessmentSessionRecord`): `id` (PK), `profile_id` (FK CASCADE), `assessment_type_id` (FK RESTRICT), `activity_code` (DEFAULT `'default'`), `activity_version` (DEFAULT `1`), `trial_seed` (DEFAULT `0`), `session_plan_json` (TEXT NULL), `active_elapsed_ms` (DEFAULT `0`), `locale_used`, `assisted_by_caregiver` (DEFAULT `false`), `status` (`'in_progress'`, `'paused'`, `'completed'`, `'abandoned'`), `started_at`, `completed_at` (NULL), `total_duration_ms` (NULL). Indexed on `idx_sessions_profile_started(profile_id, started_at)`.
- `assessment_responses` (`AssessmentResponseRecord`): `id` (PK), `session_id` (FK CASCADE), `trial_key`, `sequence_order`, `attempt_number` (DEFAULT `1`), `is_correct`, `is_missed`, `response_time_ms`, `response_payload_json` (NULL), `responded_at`. Indexed on `idx_responses_session` and unique `uq_responses_session_trial(session_id, trial_key)`.
- `performance_features` (`PerformanceFeatureRecord`): `id` (PK), `session_id` (UNIQUE FK CASCADE), `correct_count`, `incorrect_count`, `missed_count`, `valid_timed_response_count`, `accuracy_pct`, `mean_rt_ms`, `median_rt_ms`, `rt_std_ms`, `completion_time_ms`, `response_consistency_index`, `computed_at`.
- `analysis_results` (`AnalysisResultRecord`): `id` (PK), `session_id` (UNIQUE FK CASCADE), `feature_id` (FK CASCADE -> `performance_features.id`), `summary_band`, `baseline_delta_accuracy` (REAL NULL), `baseline_delta_rt_ms` (REAL NULL), `explanation_json`, `engine_version`, `created_at`.

### 2.3 Existing Limitations, Inconsistencies & Technical Debt Found

| # | Observed Finding / Technical Debt | Source Location | Impact on M4 Design |
|---|---|---|---|
| **1** | **No historical pause/recovery lifecycle flag on `AssessmentSessions`:** Once a session finishes (`status = 'completed'`), SQLite stores no `pause_count`, `was_paused`, `was_recovered`, or transition log. Furthermore, wall-clock `completedAt - startedAt` diverges from `activeElapsedMs` due to OS backgrounding, clock changes, transaction overhead, or restarted trials. | `tables.dart:41-63`, `assessment_session_controller.dart:240-280` | **Critical constraint:** Completed sessions cannot know past pause/recovery history from v3 columns. M4 must report `InterruptionStatus.unknown` when `status == 'completed'`, and only report `InterruptionStatus.currentlyPaused` when `status == 'paused'`. |
| **2** | **Zero-trial abandoned/incomplete sessions lack stimulus-exposure evidence:** If a session ends with `0` `AssessmentResponseRecord`s, SQLite does not record whether Trial 1 was displayed on screen. | `assessment_repository.dart:30-94`, `tables.dart:41-91` | Longitudinal logic must separate `priorSessionRecordCount`, `priorSessionsWithRecordedTrialsCount` (`>= 1` persisted response), and `priorCompletedSessionCount`, avoiding familiarity claims when only empty session records exist. |
| **3** | **Stale `engineVersion` string (`'descriptive_m2_v1'`):** `FeatureExtractor.engineVersion` was not bumped when M3 extractors were added. | `feature_extractor.dart:343` | M3 rows carry `'descriptive_m2_v1'` in `AnalysisResults.engine_version`. M4 accepts `'descriptive_m2_v1'` as a valid M2/M3 source engine version and stamps `analysisAlgorithmVersion = 'analytics_m4_v1'` cleanly. |
| **4** | **`accuracyPct` includes timed-out trials in denominator:** `FeatureExtractor.extract` computes `accuracyPct = (correctCount / totalScheduledTrials) * 100`. | `feature_extractor.dart:428` | M4 retains this as **Scheduled-Trial Accuracy** while separately calculating **Attempted-Response Accuracy** and **Completion Rate**. |
| **5** | **1-sample `responseConsistencyIndex` artifact & `meanRt == 0` CV hazard:** When `validCount == 1`, `rtStd` is `0.0` (`dispersionDefined: false`), yet `FeatureExtractor` stores `100.0 * completionRatio`; when `meanRt == 0`, it sets `cv = 0`. | `feature_extractor.dart:458-465, 510` | M4 `MetricEligibilityEvaluator` requires **both** `validTimedResponseCount >= 2` AND `meanRtMs > 0.0`, withholding `responseConsistencyIndex` otherwise (`ELIG_INSUFFICIENT_RT_FOR_DISPERSION` / `ELIG_UNDEFINED_ZERO_MEAN_RT`). |
| **6** | **Asymmetric RT inclusion rules (Session vs. E1/V2):** Session `meanRtMs`/`medianRtMs` include all non-missed attempts (correct + incorrect), whereas E1 switch/repeat RTs and V2 disparity RTs use **correct** non-missed trials only. | `feature_extractor.dart:136,144,300,416` | Section 9 documents both populations explicitly so session RTs are never conflated with correct-only exploratory RT contrasts. |
| **7** | **`firstResponseLatencyMs` in E2 includes partial timeouts:** `_extractStepSequencing` records `firstResponseLatencyMs` even when `isMissed == true` (`timeout_partial_sequence`). | `feature_extractor.dart:197` | Valid capture of first motor initiation when `>= 1` tap occurred before timeout (`0 <= lat <= window`); explicitly documented in Section 9. |
| **8** | **Shared JSON key `'meanPartialRecallPct'` in M2:** `_extractDefaultPartialRecall` writes both `MemoryObjectRecall` (`partialRecallRatio`) and `AttentionTargetScan` (`partialHitRatio`) to `'meanPartialRecallPct'`. | `feature_extractor.dart:102-111` | M4 scopes metrics strictly by `(activityCode, metricId)`. |
| **9** | **1:1 `AnalysisResults` schema & unused `baselineDelta*`:** `analysis_results.session_id` is `UNIQUE NOT NULL` and `completeSession()` leaves `baselineDeltaAccuracy`/`baselineDeltaRtMs` `null`. | `tables.dart:128`, `assessment_repository.dart:282` | M4 computes multi-session longitudinal and domain summaries dynamically from persisted rows without schema changes. |
| **10** | **Missing multi-session queries & status filtering:** `AssessmentRepository` lacks `getSessionsForProfile(...)`; `ProfileRepository.countSessionsForProfile` counts uncompleted/abandoned rows. | `profile_repository.dart:85` | M4 `AnalyticsRepository` explicitly queries and filters by `status` (`'completed'` vs. all rows for exposure bookkeeping). |
| **11** | **Static `AssessmentTypes.defaultTrialCount` mismatch:** Seeded counts (`8, 12, 6, 8`) do not match per-activity scheduled counts (`8, 6, 10, 12, 12, 6, 8, 9`). | `app_database.dart:83-112` | M4 never reads `AssessmentTypes.defaultTrialCount` as an expected count; it uses `SessionPlan.trials.length`. |
| **12** | **`totalDurationMs == activeElapsedMs` completion invariant & `summaryBand` naming:** `AssessmentRepository.completeSession()` (`assessment_repository.dart:238-301`) sets `effectiveCompletionMs = max(completionTimeMs, session.activeElapsedMs)` and writes that **exact same integer** to both `active_elapsed_ms` and `total_duration_ms`. Any inequality or `null` `totalDurationMs` on a completed session therefore violates the completion contract and cannot be resolved by picking a maximum without external evidence. `summaryBand` is a descriptive completeness string (`'session_completed_all_responded'`, etc.). | `assessment_repository.dart:238-301`, `feature_extractor.dart:467-474` | M4 enforces `totalDurationMs == activeElapsedMs` (and `>= 0`) on completed sessions, **withholding** `session.active_duration_ms` on `null`, negative, or mismatched durations (`DQ_DURATION_MISMATCH`), and preserves M2/M3 `summaryBand` strictly as legacy completeness metadata. |
| **13** | **Terminology & Audit Status:** `app_en.arb` uses `"Visuospatial Function"` in `domainVisuospatialTitle` vs. `"Visuospatial Ability"` in `assessmentsAllActiveNotice`. M3 passed `40/40` local tests (`9e7845a`) but has **not** yet undergone independent external audit or physical Android execution. | `app_en.arb:109,269` | M4 normalizes domain ID `'visuospatial'` internally and marks M3 exploratory metrics with explicit unvalidated prototype metadata. |

### 2.4 Reusable Capabilities vs. Requirements Requiring Earlier Schema Changes
- **Reused Directly:** Drift SQLite database, `AssessmentSessionRecord`, `AssessmentResponseRecord`, `PerformanceFeatureRecord`, `AnalysisResultRecord`, `FeatureExtractor.recomputeFromStored(...)`, `ActivityCodes.domainFor(...)`, and `AppLocaleCodes` / `Sindhi*FallbackDelegate`.
- **Not Satisfiable Without Schema Change (Handled Honestly via `unknown`/`unverified` in M4.0):**
  - Historical pause/recovery detection on completed sessions (`InterruptionStatus.unknown` on v3 completed rows).
  - Pre-trial stimulus exposure verification on `0`-response abandoned sessions (`unverified` beyond response rows).

---

## 3. Current M1–M3 Analytics Inventory

*(Summarized from `performance_features`, `assessment_responses.responsePayloadJson`, and `analysis_results.explanationJson`)*

### 3.1 Common Session Fields (`PerformanceFeatures`)
- Counts: `correct_count`, `incorrect_count`, `missed_count` (explicit + implicit), `valid_timed_response_count` (`!isMissed && responseTimeMs >= 0`).
- Accuracy & Duration: `accuracy_pct` (`correctCount / totalScheduledTrials * 100`), `completion_time_ms`.
- Latency & Dispersion: `mean_rt_ms`, `median_rt_ms`, `rt_std_ms` ($\sqrt{\frac{1}{k}\sum(rt_i-\mu)^2}$), `response_consistency_index`.

### 3.2 Activity-Specific Stored Telemetry
- `memory_object_recall` (`v1`, 8 trials, `3/3/2`): `hits`, `omissions`, `falsePositives`, `partialRecallRatio`, `netRecallScore`, `timeoutReason`; `explanationJson['meanPartialRecallPct']`, `tierBreakdown`.
- `memory_pair_match` (`v1`, 6 trials, `2/2/2`): `targetObjectId`, `targetSlotIndex`, `tappedSlotIndex`, `slotAssignments`, `timeoutReason`; `tierBreakdown`.
- `attention_target_scan` (`v1`, 10 trials, `4/3/3`): `targetSymbolId`, `targetCount`, `selectedCount`, `hits`, `omissions`, `commissionErrors`, `partialHitRatio`, `timeoutReason`; `explanationJson['meanPartialRecallPct']`, `tierBreakdown`.
- `attention_rule_discrimination` (`v1`, 12 trials, `4/4/4`): `ruleType` (`equals_five`, `identical_pair`, `ascending_plus_one`), `expectedMatch`, `userSelectedMatch`, `timeoutReason`; `tierBreakdown`.
- `executive_cue_switch` (`v1`, 12 trials, `4/4/4`, Templates `A`/`B`): `template`, `transitionType` (`baseline_first`, `repeat`, `switch`), `activeCue`, `previousCue`, `stimulusShape`, `stimulusSize`, `expectedChoice`, `selectedChoice`, `timeoutReason`; `repeatTrialCount`, `switchTrialCount`, `repeatValidCorrectRtCount`, `switchValidCorrectRtCount`, `repeatAccuracyPct`, `switchAccuracyPct`, `repeatMeanRtMs`, `switchMeanRtMs`, `exploratorySwitchCostRtMs`, `switchErrorCount`.
- `executive_step_sequencing` (`v1`, 6 trials, `2/2/2`): `ruleType` (`ascending`, `descending`, `filtered_ascending`), `distractorIds`, `expectedSequence`, `selectedSequence`, `firstResponseLatencyMs`, `interStepLatenciesMs`, `positionalMatchCount`, `positionalMatchRatio`, `distractorIntrusionCount`, `timeoutReason`; `meanFirstResponseLatencyMs`, `meanPositionalMatchPct`, `totalDistractorIntrusions`, `descendingErrorTrials`.
- `visuospatial_pattern_matrix` (`v1`, 8 trials, `3/3/2`, `4000ms` study / `1000ms` retention): `rows`, `cols`, `targetCount`, `selectedCount`, `hits`, `omissions`, `falseAlarms`, `partialPatternRatio`, `jaccardOverlap`, `usedFallbackPattern`, `timeoutReason`; `meanPartialPatternPct`, `meanJaccardPct`, `totalHits`, `totalOmissions`, `totalFalseAlarms`.
- `visuospatial_mental_rotation` (`v1`, 9 trials, `3/3/3`): `complexityBlocks` (`4` or `5`), `rotationAngleDeg`, `angularDisparityDeg`, `selectedRole` (`target`/`mirror`/`structural`), `pickedMirrorError`, `timeoutReason`; `mirrorErrorCount`, `structuralErrorCount`, `angleDisparityMetricsAvailable`, `validCorrect90Count`, `validCorrect180Count`, `meanRt90DegMs`, `meanRt180DegMs`, `exploratoryDisparityDeltaMs`.

---

## 4. Research & Non-Diagnostic Boundaries

1. **Purely Descriptive Measurements:** Outputs summarize recorded task behavior (counts, proportions, central tendencies, dispersion, and intra-individual differences).
2. **Prohibited Outputs:** No Alzheimer's, dementia, or MCI diagnosis; no impairment bands; no clinical risk stratification; no invented normative cutoffs; no sensitivity/specificity claims.
3. **Rule-Based Engine:** Deterministic `analytics_m4_v1` calculations and mappings—never described as an AI/ML model.
4. **Domain Coverage vs. Construct Validity:** Grouping activities under `'memory'`, `'attention'`, `'executive'`, and `'visuospatial'` reflects software organization (`domainCoverage`), **not** validated clinical construct validity (`isConstructValidated = false` invariant).

---

## 5. M4 Objectives and Non-Objectives

### Objectives
- Validate session integrity deterministically (`DQ_*` codes) without fabricating missing lifecycle history.
- Evaluate per-metric eligibility separately across session, activity, domain, and longitudinal levels.
- Clarify exact mathematical formulas, numerators, denominators, and partial/timeout inclusions for every M2 & M3 metric.
- Define versioned canonical configuration signatures (`CanonicalConfigSignature`) so longitudinal comparisons evaluate truly equivalent task forms.
- Produce reproducible deterministic payloads separated from volatile runtime generation metadata.
- Provide claim-level traceable explanations in English, Urdu, and Sindhi.

### Non-Objectives (Excluded from M4.0; Decision C Closed)
- **M4 Remains Engine-Only:** No `fl_chart` visualizations, redesigned `HistoryScreen` dashboard UI, or PDF export in M4.0 (moved cleanly to M5; no chart or PDF packages added to `pubspec.yaml` in M4). **Mandatory Pre-Coding Gate:** Before M4.1 implementation starts, formally update `docs/PROJECT_REQUIREMENTS.md` (`FR-09`) to re-assign `fl_chart` historical visualization from M4 to M5 (Section 25 Step 0).
- Cloud sync, LLM calls, or ML training (`MODEL_EVALUATION.md` dataset gate still active).
- Database migrations (`schemaVersion` remains `3`).

---

## 6. System Architecture

M4 operates as a **read-only analytics and explainability pipeline** in `mobile/lib/features/analytics/`, reading persisted Drift records via `AnalyticsRepository` and producing immutable `ProfileAnalysisBundle` (`DeterministicProfileAnalysis` + `AnalysisGenerationMetadata`) for Riverpod consumption.

```text
SQLite / Drift (schemaVersion = 3: AssessmentSessions, AssessmentResponses,
                PerformanceFeatures, AnalysisResults)
        │  indexed by idx_sessions_profile_started & uq_responses_session_trial
        ▼
AnalyticsRepository (read-only profile/session/response/feature queries)
        │
        ▼
DataQualityValidator ──► DataQualityReport (DQ_* issues, interruptionStatus, duration check)
        │
        ▼
MetricEligibilityEvaluator ──► Map<metricId, MetricEligibility>
        │
        ├──► PerformanceAggregator ──► SessionAnalytics + ActivityAnalytics + CanonicalConfigSignature
        │         (reuses FeatureExtractor.recomputeFromStored & ActivityMetricExtractor)
        ├──► DomainAggregator ──► Map<domainId, DomainAnalytics> (coverage vs construct validity)
        └──► LongitudinalAnalyzer ──► LongitudinalComparison[] (config-signature & version-gated)
                  │
                  ▼
          ExplanationEngine (deterministic reason codes + measured parameters)
                  │
                  ▼
      DeterministicProfileAnalysis + AnalysisGenerationMetadata
```

---

## 7. Module Responsibilities

| Module (`mobile/lib/features/analytics/`) | Primary Responsibility | Reuses Existing |
|---|---|---|
| `analytics_repository.dart` | Read-only Drift queries for a `profileId`: chronological completed/all sessions, batch-loaded responses, stored `PerformanceFeatures`, `AnalysisResults`, and exposure bookkeeping counts (`priorSessionRecordCount`, `priorSessionsWithRecordedTrialsCount`, `priorCompletedSessionCount`). | `AppDatabase`, `tables.dart`, `SessionCompletionBundle` |
| `data_quality_validator.dart` | Validates session status, interruption observability (`currentlyPaused` vs `unknown`), `sessionPlanJson` availability, duplicate `(sessionId, trialKey)` / `(sessionId, sequenceOrder)` integrity, `totalDurationMs` vs `activeElapsedMs` consistency, RT sanity, and stored-vs-recomputed consistency. | `SessionPlan.fromJsonString`, `ActivityCodes` |
| `metric_eligibility_evaluator.dart` | Enforces exact mathematical & sample-size eligibility across session, activity, domain, and longitudinal metrics (including `validTimedResponseCount >= 2` AND `meanRtMs > 0` for consistency). | `ActivityMetricExtractor` sample counters |
| `performance_aggregator.dart` | Produces `SessionAnalytics`, `ActivityAnalytics`, and `CanonicalConfigSignature`, explicitly separating scheduled vs. attempted accuracy and clarifying missing-plan denominator effects. | `FeatureExtractor.recomputeFromStored`, `PerformanceFeatureRecord` |
| `domain_aggregator.dart` | Aggregates per-domain coverage (`0/2`, `1/2`, `2/2`) and per-activity summaries while strictly prohibiting cross-activity blended scores and separating coverage from construct validity. | `ActivityCodes.domainFor` |
| `longitudinal_analyzer.dart` | Compares sessions strictly within `(profileId, activityCode, activityVersion)` sharing compatible `CanonicalConfigSignature`, verifies prior response-backed exposure, computes `pp`/`ms` deltas, and guards zero-baseline relative ratios. | `PerformanceAggregator`, `CanonicalConfigSignature` |
| `explanation_engine.dart` | Emits structured, language-independent `ExplanationItem`s across all 12 categories with traceable parameters and non-diagnostic caveats. | Typed `AnalyticsL10n` / ARB templates |
| `analysis_result_model.dart` | Immutable models separating deterministic analytical output (`DeterministicProfileAnalysis`) from volatile metadata (`AnalysisGenerationMetadata`). | Pure Dart (`dart:convert`) |

---

## 8. Data Quality Rules

`DataQualityValidator` assigns deterministic `DQ_*` codes (`error`, `warning`, `info`) without silently discarding records, inferring unlogged transitions, or fabricating missing payloads.

### 8.1 Corrected Interruption, Duration, Duplicate & Missing-Plan Contracts

1. **Pause / Recovery Detection (`InterruptionStatus`):**
   - Check persisted `session.status`:
     - If `session.status == 'paused'`: set `interruptionStatus = InterruptionStatus.currentlyPaused` (`DQ_STATUS_CURRENTLY_PAUSED`).
     - If `session.status == 'completed'`, `'in_progress'`, or `'abandoned'`: v3 `AssessmentSessions` persists **no** historical pause/recovery counter or transition log, so set **`interruptionStatus = InterruptionStatus.unknown`** (`DQ_CONTEXT_INTERRUPTION_UNKNOWN`, `info`).
   - **Prohibited:** Never infer pause or crash recovery from `(completedAt - startedAt) - activeElapsedMs > epsilon`.

2. **Duration Mismatch & Withholding Contract (`completeSession()` Invariant):**
   - By inspection of `AssessmentRepository.completeSession` (`assessment_repository.dart:238-301`), every valid completed session writes the identical `effectiveCompletionMs` integer to **both** `active_elapsed_ms` and `total_duration_ms`. They are **required to be identical** when `status == 'completed'`.
   - Exact deterministic eligibility & withholding rules for `session.active_duration_ms`:
     - **Non-completed session (`status != 'completed'`):** `session.active_duration_ms` is **withheld** (`ELIG_SESSION_NOT_COMPLETED`), even though `activeElapsedMs` is persisted for recovery.
     - **Missing duration (`totalDurationMs == null` on completed session):** Emit `DQ_MISSING_TOTAL_DURATION` (`warning`) and **withhold** `session.active_duration_ms` (`ELIG_MISSING_DURATION`). Do not substitute `activeElapsedMs` silently.
     - **Negative duration (`totalDurationMs < 0` or `activeElapsedMs < 0`):** Emit `DQ_NEGATIVE_DURATION` (`error`) and **withhold** `session.active_duration_ms` (`ELIG_NEGATIVE_DURATION`).
     - **Mismatched durations (`totalDurationMs != activeElapsedMs`):** Because v3 SQLite provides no independent audit trail proving which timestamp/counter is valid, do **not** select `max(totalDurationMs, activeElapsedMs)`. Emit **`DQ_DURATION_MISMATCH`** (`warning`) and **withhold** `session.active_duration_ms` (`ELIG_DURATION_MISMATCH`), recording both raw integers only in diagnostic metadata.

3. **Duplicate & Unknown Trial-Key Handling (`uq_responses_session_trial` Contract):**
   - `uq_responses_session_trial(session_id, trial_key)` prevents duplicate `(sessionId, trialKey)` rows on v2+ SQLite schemas.
   - `DataQualityValidator` sorts raw response rows deterministically by `(sequenceOrder ASC, trialKey ASC, respondedAt ASC, id ASC)` and checks both duplicate `trialKey` (defensive guard against legacy/corrupted imports) and duplicate `sequenceOrder`:
     - On any collision: set `hasBlockingErrors = true`, emit `DQ_DUPLICATE_TRIAL_RESPONSE` (`error`), and increment `excludedDuplicateCount` for duplicate rows beyond the first. Blocking errors suppress standard completed-session, domain, and longitudinal analytics cleanly.
   - When `sessionPlanJson` is valid (`planVerified == true`): verify every recorded `trialKey` belongs to `plan.trials`. Any foreign `trialKey` increments `excludedUnknownTrialKeyCount`, sets `hasBlockingErrors = true` (`DQ_UNKNOWN_TRIAL_KEY`, `error`), and is excluded from plan-matched denominators.

4. **Universal Payload-Integrity Decision Contract (`DQ_MALFORMED_RESPONSE_PAYLOAD`):**
   - Every response row's `responsePayloadJson` validity combines deterministically with its SQLite typed columns (`isCorrect`, `isMissed`, `responseTimeMs`) and `SessionPlan` according to the universal matrix below (zero per-activity undocumented overrides):

   | Trial State | Typed-Column Metrics (`scheduled/attempted accuracy`, `RTs`, `tier_acc`, `E1 repeat/switch acc & RTs` via `SessionPlan`) | Payload-Derived Metrics (`partialRecall`, `partialHit`, `positionalMatch`, `Jaccard`, `errorTotals`, `mirror/structural error role`, `firstResponseLatencyMs`) |
   |---|---|---|
   | **Valid recorded response** | Include per metric formula | Include valid payload fields |
   | **Explicit timeout, valid partial/empty payload** | Include per metric formula (`isMissed = true`, excluded from RT & attempted accuracy, included in scheduled denominator) | Include valid partial selection (`timeout_before_confirm`, `timeout_partial_sequence`) or `0` (`timeout_no_input`) |
   | **Explicit timeout, malformed/null payload** | Include typed DB columns (`isMissed = true`, `isCorrect = false`) cleanly; reconstruct tier/E1 condition via `SessionPlan` if available | Exclude malformed row from payload subset (`malformedPayloadCount++`); **withhold** any aggregate whose scheduled/trial payload selection cannot be reconstructed (`ELIG_MALFORMED_PAYLOAD_BLOCKS_METRIC`) |
   | **Missing response record (`implicitMissing`, plan valid)** | Treat as implicit miss (`0` correct, included in `missedCount`, scheduled denominators, plan tier/E1 denominators) | Apply documented scheduled policy (`0.0%` partial recall / positional match / Jaccard over $N_{\text{sched}}$ with `ELIG_WARN_IMPLICIT_MISSES_AS_ZERO`; **never** fabricate `falsePositives`, `falseAlarms`, `commissionErrors`, or `distractorIntrusions`, which stay strictly over $K_{\text{payload}}$ with warning) |
   | **Non-missed response, malformed/null payload** | Retain valid typed DB columns (`isCorrect`, `isMissed`, `responseTimeMs`) and `SessionPlan` tier/E1 condition | **Withhold** affected payload aggregate (`ELIG_MALFORMED_PAYLOAD_BLOCKS_METRIC`) whenever selection/role/latency payload fields cannot be reconstructed from typed columns + `SessionPlan` |

   - Whenever `validPayloadCount == 0`, **all** payload-dependent activity metrics are withheld (`ELIG_NO_VALID_PAYLOADS`).

5. **Zero-Response Sessions (`recordedResponseCount == 0`):**
   - If `sessionPlanJson` is missing/invalid AND `recordedResponseCount == 0`: fallback scheduled denominator is `0`, `hasBlockingErrors = true` (`DQ_ZERO_RECORDED_RESPONSES`), and **all** common, activity, domain, and longitudinal metrics are **withheld** (`ELIG_ZERO_SCHEDULED_TRIALS`).
   - If `sessionPlanJson` IS valid (`N_sched > 0`) AND `recordedResponseCount == 0` on a `'completed'` session: emit `DQ_ZERO_RECORDED_RESPONSES` (`warning`), `implicitMissingTrialCount = N_sched`, `completion_rate_pct = 0.0%`, `scheduled_accuracy_pct = 0.0%` (`eligibleWithWarnings`), and **withhold** `attempted_accuracy_pct`, all RT metrics, `response_consistency_index`, and **all** activity-specific payload metrics (`ELIG_ZERO_RECORDED_RESPONSES` / `ELIG_NO_VALID_PAYLOADS`) rather than substituting fabricated `0` payloads.

6. **Complete Missing-Plan Fallback Contract (`sessionPlanJson == null` or Unparseable):**
   - **`planVerified = false`** and emit **`DQ_MISSING_SESSION_PLAN`** (`warning`).
   - **Recorded-response count:** Let count of deduplicated recorded responses be `N_recorded = count(R_dedup)` (when `N_recorded > 0`; if `0`, Rule 5 applies).
   - **Fallback scheduled denominator:** Set fallback denominator `N_fallback = N_recorded` (matching `FeatureExtractor.recomputeFromStored` parity cleanly). Because unrecorded omitted trials cannot be detected without `SessionPlan`:
     - **Qualified (`eligibleWithWarnings`, `reasonCode = DQ_MISSING_SESSION_PLAN`):** `session.scheduled_trial_count` (`N_fallback`), `session.scheduled_accuracy_pct`, `session.completion_rate_pct` (explicitly disclosing denominator = recorded rows only), `session.mean_rt_ms` (`k >= 1`), `session.median_rt_ms` (`k >= 1`), and `session.rt_std_ms` (`k >= 2`). (`session.attempted_accuracy_pct` also remains mathematically clean over `attempt >= 1` recorded attempts, flagged `DQ_MISSING_SESSION_PLAN`.)
     - **Strictly Withheld When Original Plan Is Unavailable (`ELIG_MISSING_PLAN_REQUIRED` — Blocker 2 Fix):**
       - **`session.response_consistency_index`**: Strictly **withheld** (`ELIG_MISSING_PLAN_REQUIRED`) when `planVerified == false` (even if M2/M3 SQLite wrote a scalar!), because $1 - \frac{\text{missedCount}}{N}$ is mathematically invalid and overstates consistency when unknown unrecorded trials vanish from denominator $N$.
       - All longitudinal comparisons (`notComparable`, reason `CMP_MISSING_SESSION_PLAN`).
       - `CanonicalConfigSignature` (`configSignatureValid = false`, hashes `null`).
       - Condition-partitioned & scheduled-denominator activity metrics requiring `SessionPlan` denominators (`exec_switch.*`, `vis_rot.exploratoryDisparityDeltaMs`, `vis_rot.error_rate_scheduled_pct`, tier accuracies across M1/M2/A1/A2, `E2 meanPositionalMatchPct`, `V1 meanPartialPatternPct` / `meanJaccardPct`, `M1 meanPartialRecallPct`, `A1 meanPartialHitPct`).

### 8.2 Complete Data-Quality Check Catalog
- **`DQ_SESSION_NOT_COMPLETED` (`error`):** `session.status != 'completed'` -> blocks completed-session, domain coverage, duration, and longitudinal analytics.
- **`DQ_INVALID_ACTIVITY_CODE` / `DQ_UNSUPPORTED_ACTIVITY_VERSION` (`error`):** `activityCode == 'default'` or unmapped, or `activityVersion <= 0` -> blocks analytics.
- **`DQ_RESPONSE_COUNT_MISMATCH` (`warning`):** Valid plan exists (`plan.trials.length == N_sched`), yet matched response count `< N_sched` -> computes `implicitMissingTrialCount = N_sched - count(R_matched)`.
- **`DQ_TIMED_OUT_TRIALS_PRESENT` (`info`):** `explicitMissedCount > 0` -> excluded from valid RT stats, included in `missedCount` and scheduled denominators.
- **`DQ_INVALID_NEGATIVE_RT` (`warning`):** `!r.isMissed && r.responseTimeMs < 0` -> excluded from `validTimedResponseCount`, increments `excludedInvalidRtCount`.
- **`DQ_WARN_FAST_OR_ZERO_RT` (`info`/`warning`):** `!r.isMissed && 0 <= r.responseTimeMs < 100` -> **retained for M2/M3 `FeatureExtractor` parity and automated widget-test compatibility**, while surfacing a non-blocking technical touch-bounce/artifact warning (`fastRtCount`) rather than inventing an unvalidated clinical lower-bound cutoff.
- **`DQ_WARN_RT_EXCEEDS_WINDOW` (`warning`):** Valid plan trial exists and `!r.isMissed && r.responseTimeMs > trial.responseWindowMs + 2000` -> retained for parity, surfaced as technical timer-drift warning (`outOfWindowRtCount`).
- **`DQ_MISSING_STORED_FEATURES` / `DQ_STORED_FEATURE_MISMATCH` (`warning`):** Stored `PerformanceFeatureRecord` / `AnalysisResultRecord` missing or diverges from `FeatureExtractor.recomputeFromStored` -> uses verified recomputed snapshot cleanly.
- **`DQ_CONTEXT_CAREGIVER_ASSISTED` (`info`):** `session.assistedByCaregiver == true` -> retained, propagated as mandatory context note.

---

## 9. Metric Dictionary and Formulas

Every metric below specifies its exact **source**, **numerator**, **denominator**, **inclusion/exclusion rules**, **partial/timeout handling**, and **eligibility gate**. Let $R$ be the validated response list for a session, $N$ the scheduled trial count (`plan.trials.length`, or `count(R)` with `DQ_MISSING_SESSION_PLAN` warning if plan absent).

### 9.1 Common Session Metrics

| Metric ID | Unit | Exact Numerator, Denominator & Edge Cases | Eligibility Rule |
|---|---|---|---|
| `session.scheduled_trial_count` | `trials` | $N = \text{plan.trials.length}$ (fallback `count(R)` if `planVerified == false` with `DQ_MISSING_SESSION_PLAN`). | `N > 0` |
| `session.attempted_trial_count` | `trials` | Numerator: $\sum_{r \in R} \mathbf{1}[\neg r.\text{isMissed}]$ (`correctCount + incorrectCount`). Timed-out/missing trials excluded. | `session.status == 'completed'` |
| `session.missed_trial_count` | `trials` | Explicit missed ($\sum_{r \in R}\mathbf{1}[r.\text{isMissed}]$) $+$ implicit unrecorded ($\max(0, N - \text{count}(R))$). Both components also stored separately in `SessionAnalytics`. | `N > 0` |
| `session.completion_rate_pct` | `%` | Numerator: `attemptedTrialCount`; Denominator: $N$; Formula: $\frac{\text{attemptedTrialCount}}{N} \times 100$. (`eligibleWithWarnings` if `planVerified == false` because implicit missing trials are unknown.) | `N > 0` |
| `session.scheduled_accuracy_pct` | `%` | Numerator: $\sum_{r \in R}\mathbf{1}[\neg r.\text{isMissed} \land r.\text{isCorrect}]$ (`correctCount`); Denominator: $N$; Formula: $\frac{\text{correctCount}}{N} \times 100$. Exact M2/M3 `accuracyPct` parity (`eligibleWithWarnings` if `planVerified == false`). | `N > 0` |
| `session.attempted_accuracy_pct` | `%` | Numerator: `correctCount`; Denominator: `attemptedTrialCount` (`correctCount + incorrectCount`). Excludes all timed-out and missing trials cleanly. | `attemptedTrialCount >= 1` (`ELIG_ZERO_ATTEMPTS` if `0`) |
| `session.valid_timed_response_count` | `responses` | Count $k = \sum_{r \in R}\mathbf{1}[\neg r.\text{isMissed} \land r.\text{responseTimeMs} \ge 0]$ (includes both correct and incorrect attempted trials). | Always emitted |
| `session.mean_rt_ms` | `ms` | Numerator: $\sum_{i=1}^{k} rt_i$ across valid timed set ($k$ trials); Denominator: $k$. | `k >= 1` (`ELIG_NO_VALID_RT` if `0`) |
| `session.median_rt_ms` | `ms` | Sorted valid RTs $S_{(0..k-1)}$: $S_{(k/2)}$ if $k$ odd, else $(S_{(k/2 - 1)} + S_{(k/2)}) / 2$. | `k >= 1` (`ELIG_NO_VALID_RT` if `0`) |
| `session.rt_std_ms` | `ms` | Population SD: $\sqrt{\frac{1}{k}\sum_{i=1}^{k} (rt_i - \text{mean\_rt\_ms})^2}$. | `k >= 2` (`ELIG_INSUFFICIENT_RT_FOR_DISPERSION` if `< 2`) |
| `session.response_consistency_index` | `score (0-100)` | $\text{CV} = \frac{\text{rt\_std\_ms}}{\text{mean\_rt\_ms}}$; Index $= 100 \cdot (1 - \min(1, \text{CV})) \cdot (1 - \frac{\text{missedCount}}{N})$, clamped `0..100`. **Clarification:** Both explicit timeouts and implicit missing trials (`missedCount = explicit + implicit`) reduce $(1 - \text{missedCount}/N)$ cleanly when `planVerified == true` (`eligibleWithWarnings` if `implicitMissing > 0`). **Withheld** when `planVerified == false`, $k < 2$, OR $\text{mean\_rt\_ms} \le 0$. | **`planVerified == true` AND `k >= 2` AND `meanRtMs > 0.0`** (`ELIG_MISSING_PLAN_REQUIRED`, `ELIG_INSUFFICIENT_RT_FOR_DISPERSION`, `ELIG_UNDEFINED_ZERO_MEAN_RT`) |
| `session.active_duration_ms` | `ms` | Exact validated `totalDurationMs` when `status == 'completed'`, `totalDurationMs != null`, `totalDurationMs >= 0`, and **`totalDurationMs == activeElapsedMs`** (Section 8.1 #2). | **Identical non-negative `totalDurationMs == activeElapsedMs` on completed session** (`ELIG_DURATION_MISMATCH` / `ELIG_MISSING_DURATION` otherwise) |

### 9.2 Complete Missing-Trial & Denominator Audit Across All 8 Activities

M4 never silently averages only $K$ recorded payloads as if missing scheduled trials did not exist, and never fabricates missing `responsePayloadJson` entries. Let $R_{\text{clean}}$ be deduplicated plan-matched responses, $N_{\text{sched}}$ the count of scheduled trials in `SessionPlan` (or `null` when `planVerified == false`), $K_{\text{payload}}$ the count of responses with valid parsed payloads, $A_{\text{att}}$ non-missed attempts, and $V_{\text{rt}}$ valid timed responses. If $K_{\text{payload}} == 0$ (e.g. zero-response session), all payload-dependent metrics are **withheld** (`ELIG_NO_VALID_PAYLOADS` / `ELIG_ZERO_RECORDED_RESPONSES`). Every M3 exploratory metric's `MetricObservation` carries `isExploratory: true` **and** `prototypeValidationStatus: 'unvalidated_research_prototype'`.

#### Activity Metric Denominators, Missing-Trial & Malformed-Payload Contract

| Activity & Metric | Scheduled Denom ($N_{\text{sched}}$) | Recorded Payload ($K$) / Attempted ($A$) / Valid RT ($V$) | Explicit Timeouts & Partial Responses | Missing Response Records (`implicitMissing > 0`) & Malformed Payloads | Incomplete-Session & Plan-Absent Eligibility |
|---|---|---|---|---|---|
| **`memory_object_recall` (`v1`, 8 trials: `3/3/2`)**<br>• `tier_accuracy_pct` (`1..3`)<br>• `mean_partial_recall_pct`<br>• `error_totals` (`hits`, `omissions`, `falsePositives`) | • Tier acc: scheduled tier count $N_t$ (`3,3,2`)<br>• Partial recall: $N_{\text{sched}} = 8$<br>• `error_totals`: $K_{\text{payload}}$ (`missingPayloadCount` attached) | • Tier acc: $N_t$ (from plan)<br>• Partial recall: numerator sum over $K_{\text{payload}}$, **denominator $N_{\text{sched}} = 8$**<br>• Error totals: sum over $K_{\text{payload}}$ only | • Explicit timeout (`timeout_before_confirm`): preserves partial hits/FP ratio cleanly.<br>• `timeout_no_input`: `0%` partial recall. | • Missing response row: plan supplies `tier` & `targetCount` -> included in $N_t$ and $N_{\text{sched}} = 8$ as **`0` correct / `0.0%` partial recall** (`ELIG_WARN_IMPLICIT_MISSES_AS_ZERO`); **no `hits`/`falsePositives` payloads fabricated** (`error_totals` reflects $K_{\text{payload}}$ only with warning).<br>• Malformed payload on non-missed trial: **withhold** `mean_partial_recall_pct` & `error_totals` (`ELIG_MALFORMED_PAYLOAD_BLOCKS_MEAN`) rather than imputing `0%` on an attempted trial, while retaining SQLite typed columns (`isCorrect`, `isMissed`) for tier accuracy. | • `implicitMissing > 0` ($K_{\text{payload}} \ge 1$): tier acc & partial recall = `eligibleWithWarnings`; `error_totals` = `eligibleWithWarnings` (recorded subset).<br>• `planVerified == false`: tier accuracy & `mean_partial_recall_pct` **withheld** (`ELIG_MISSING_PLAN_REQUIRED`). |
| **`memory_pair_match` (`v1`, 6 trials: `2/2/2`)**<br>• `tier_accuracy_pct` (`1..3`) | • Scheduled tier count $N_t$ (`2,2,2`) | • Numerator: recorded `!isMissed && isCorrect` in tier $t$ (typed columns work even if payload malformed!)<br>• Denominator: $N_t$ | • Explicit timeout: counted `0` correct in $N_t$.<br>• Partial response: N/A (single forced tap). | • Missing response row: plan provides `tier` -> counted as implicit miss (`0` correct) in $N_t$.<br>• Malformed payload: **still valid** for tier accuracy because `PlannedTrial.tier` and `AssessmentResponses.isCorrect` / `isMissed` provide all needed fields. | • `implicitMissing > 0`: `eligibleWithWarnings`.<br>• `planVerified == false`: tier accuracy **withheld** (`ELIG_MISSING_PLAN_REQUIRED`). |
| **`attention_target_scan` (`v1`, 10 trials: `4/3/3`)**<br>• `tier_accuracy_pct`<br>• `mean_partial_hit_pct`<br>• `commission_errors` | • Tier acc: $N_t$ (`4,3,3`)<br>• Partial hit: $N_{\text{sched}} = 10$<br>• Commission errors: $K_{\text{payload}}$ | • Partial hit: sum of `partialHitRatio * 100` over valid $K_{\text{payload}}$, **denominator $N_{\text{sched}} = 10$**<br>• Commission errors: sum over $K_{\text{payload}}$ | • `timeout_before_confirm`: preserves `hits / targetCount` & `commissionErrors`.<br>• `timeout_no_input`: `0%` hit, `0` commission errors. | • Missing response row: included as `0` correct / `0.0%` hit in $N_t$ & $N_{\text{sched}} = 10$; **no `commissionErrors` fabricated** (`commission_errors` recorded over $K_{\text{payload}}$ only with warning).<br>• Malformed non-missed payload: retained in tier acc via typed DB columns + `PlannedTrial.tier`; **withhold** `mean_partial_hit_pct` & `commission_errors` (`ELIG_MALFORMED_PAYLOAD_BLOCKS_MEAN`) rather than substituting `0` for an attempted response. | • `implicitMissing > 0` ($K_{\text{payload}} \ge 1$, 0 malformed non-missed): `eligibleWithWarnings`.<br>• `planVerified == false`: tier acc & `mean_partial_hit_pct` **withheld**. |
| **`attention_rule_discrimination` (`v1`, 12 trials: `4/4/4`)**<br>• `tier_accuracy_pct` (`1..3`) | • Scheduled tier count $N_t$ (`4,4,4`) | • Numerator: recorded `!isMissed && isCorrect` in tier $t$; Denominator: $N_t$ | • Explicit timeout: counted `0` correct in $N_t$.<br>• Partial response: N/A (binary choice). | • Missing response row: plan provides `tier` & `ruleType` -> implicit miss (`0` correct) in $N_t$.<br>• Malformed payload: valid via typed DB columns + `PlannedTrial.tier`. | • `implicitMissing > 0`: `eligibleWithWarnings`.<br>• `planVerified == false`: tier accuracy **withheld**. |
| **E1 `executive_cue_switch` (`v1`, 12 trials: `1` baseline, `5` repeat, `6` switch)**<br>• `repeat_accuracy_pct`<br>• `switch_accuracy_pct`<br>• `repeat_mean_rt_ms` / `switch_mean_rt_ms`<br>• `switch_cost_rt_ms` | • Repeat acc: $N_{\text{repeat}} = 5$ (from plan `transitionType == 'repeat'`)<br>• Switch acc: $N_{\text{switch}} = 6$ (from plan `'switch'`) | • Accuracy: numerator `!isMissed && isCorrect`, **denom $N_{\text{repeat}} / N_{\text{switch}}$**<br>• Mean RTs & Cost: $\text{count}(V_{\text{repeat}}^{+})$, $\text{count}(V_{\text{switch}}^{+})$ (correct non-missed non-negative RTs only!) | • Explicit timeout (`isMissed == true`): counted `0` correct inside $N_{\text{repeat}} / N_{\text{switch}}$, excluded from RT subsets.<br>• Trial 1 (`baseline_first`) excluded from all 5 metrics. | • Missing response row: plan assigns `'repeat'` or `'switch'` -> included as `0` correct in scheduled $N_{\text{repeat}}$ / $N_{\text{switch}}$ (`ELIG_WARN_IMPLICIT_MISSES_INCLUDED`); excluded from RT subsets ($V^{+}$).<br>• Malformed payload: plan STILL provides `'transitionType'`, and SQLite provides `isCorrect` / `isMissed` / `responseTimeMs`, so condition accuracy & RT stay exact (`DQ_MALFORMED_RESPONSE_PAYLOAD` warning). | • `implicitMissing > 0`: accuracies = `eligibleWithWarnings`; `switch_cost_rt_ms` requires BOTH $\text{count}(V_{\text{repeat}}^{+}) \ge 2 \land \text{count}(V_{\text{switch}}^{+}) \ge 2$ (`eligibleWithWarnings` if any missing trial).<br>• `planVerified == false`: **all 5 metrics withheld** (`ELIG_MISSING_PLAN_REQUIRED`). |
| **E2 `executive_step_sequencing` (`v1`, 6 trials: `2/2/2`)**<br>• `positional_match_pct`<br>• `first_response_latency_ms`<br>• `distractor_intrusions` | • Positional match: $N_{\text{sched}} = 6$<br>• First-tap latency: $L$ (recorded trials with non-null `lat >= 0`)<br>• Intrusions: $K_{\text{payload}}$ | • Positional match: numerator $\sum_{j \in K_{\text{payload}}} (\frac{\text{matches}_j}{\text{len}(E_j)}\times 100)$, **denominator $N_{\text{sched}} = 6$**<br>• First-tap latency: $L$ ($L \le N_{\text{sched}}$) | • `timeout_partial_sequence`: preserves partial prefix matches `/ 4` AND valid `firstResponseLatencyMs`.<br>• `timeout_no_input`: `0%` match; `firstResponseLatencyMs == null` (excluded from $L$). | • Missing response row: contributes `0.0%` positional match to **$N_{\text{sched}} = 6$** (`ELIG_WARN_IMPLICIT_MISSES_AS_ZERO`); excluded from $L$; **no distractor intrusions fabricated** (`totalDistractorIntrusions` marked recorded subset only if $K_{\text{payload}} < 6$).<br>• Malformed non-missed payload: **withhold** `positional_match_pct` & `distractor_intrusions` (`ELIG_MALFORMED_PAYLOAD_BLOCKS_MEAN`) rather than pretending an attempted response scored `0%`. | • `implicitMissing > 0` ($K_{\text{payload}} \ge 1$, 0 malformed non-missed): `positional_match_pct` = `eligibleWithWarnings`; `first_response_latency_ms` eligible iff $L \ge 1$ (`eligibleWithWarnings` if $K < 6$).<br>• `planVerified == false`: `positional_match_pct` & `distractor_intrusions` **withheld** (`ELIG_MISSING_PLAN_REQUIRED`). |
| **V1 `visuospatial_pattern_matrix` (`v1`, 8 trials: `3/3/2`)**<br>• `partial_pattern_pct`<br>• `jaccard_overlap_pct`<br>• `hits` / `omissions` / `falseAlarms` | • Partial & Jaccard: $N_{\text{sched}} = 8$<br>• Cell counts: $K_{\text{payload}}$ | • Partial: $\sum (\frac{\text{hits}_j}{\text{count}(T_j)}\times 100) / N_{\text{sched}}$<br>• Jaccard: $\sum (\frac{\text{count}(T_j \cap S_j)}{\text{count}(T_j \cup S_j)}\times 100) / N_{\text{sched}}$<br>• Counts: sum over $K_{\text{payload}}$ | • `timeout_before_confirm`: preserves `selectedCells` hits & false alarms (`Jaccard` penalizes FAs).<br>• `timeout_no_input`: `0%` partial & `0%` Jaccard. | • Missing response row: contributes `0.0%` partial & `0.0%` Jaccard (`T ∩ ∅ = ∅`) to **$N_{\text{sched}} = 8$** (`ELIG_WARN_IMPLICIT_MISSES_AS_ZERO`); **no cell `falseAlarms`/`omissions` payloads fabricated** (totals strictly over $K_{\text{payload}}$ with warning).<br>• Malformed non-missed payload: **withhold** `partial_pattern_pct` & `jaccard_overlap_pct` (`ELIG_MALFORMED_PAYLOAD_BLOCKS_MEAN`). | • `implicitMissing > 0` ($K_{\text{payload}} \ge 1$, 0 malformed): `eligibleWithWarnings`.<br>• `planVerified == false`: all V1 matrix means/totals **withheld** (`ELIG_MISSING_PLAN_REQUIRED`). |
| **V2 `visuospatial_mental_rotation` (`v1`, 9 trials: `6`×4-block, `3`×5-block)**<br>• `mirror_error_count` & `structural_error_count`<br>• `error_share_of_errors_pct`<br>• `error_rate_attempted_pct`<br>• `error_rate_scheduled_pct`<br>• `disparity_delta_ms` | • Counts & shares: recorded non-missed errors $E_{\text{att}}$<br>• Attempted rate: $A_{\text{att}}$<br>• Scheduled rate: $N_{\text{sched}} = 9$<br>• Disparity delta: $V_{4\text{-blk},90}^{+}$ & $V_{4\text{-blk},180}^{+}$ | • Error counts: sum over $E_{\text{att}}$<br>• Share of errors: `/ count(E_att) * 100`<br>• Attempted rate: `/ count(A_att) * 100`<br>• Scheduled rate: `/ 9 * 100`<br>• **Disparity Contrast (Blocker 5 Clarification):** Per `visuospatial_trial_generator.dart:413` and `feature_extractor.dart:298-309`, `rotationAngleDeg == 90°` AND `270°` both fold to shortest planar disparity `angularDisparityDeg == 90°` (`includedRotationAnglesIn90DegBin: [90, 270]`), compared strictly against `180°` (`[180]`) within `complexityBlocks == 4` valid correct trials (**Tier 3 5-block trials excluded** to prevent block-count confounding: `excludedComplexityBlocks: [5]`, `excludedRotationAngles: []`). | • Explicit timeout (`isMissed == true`): excluded from mirror/structural numerators, `E_att`, `A_att`, and disparity RTs; included in `N_sched = 9` denominator of `error_rate_scheduled_pct`.<br>• Partial response: N/A (single tap). | • Missing response row: excluded from error numerators, `E_att`, `A_att`, and disparity RTs; reduces available RT pool ($< 2$ per bin withholds disparity delta); counts in `N_sched = 9` (`eligibleWithWarnings` if `implicitMissing > 0`).<br>• Malformed payload on non-missed incorrect or 4-block correct trial: follow universal matrix (**withhold** affected error count/rate or disparity contrast with `ELIG_MALFORMED_PAYLOAD_BLOCKS_METRIC`). | • `implicitMissing > 0`: counts/shares/rates flagged `eligibleWithWarnings` (`ELIG_WARN_RECORDED_SUBSET_ONLY`); disparity requires `validCorrect90Count >= 2` AND `validCorrect180Count >= 2`.<br>• `planVerified == false`: `scheduled` error rate & `disparity_delta_ms` **withheld** (`ELIG_MISSING_PLAN_REQUIRED`).<br>• **Trace parameters emitted on `disparity_delta_ms`:** `includedRotationAnglesIn90DegBin: [90, 270]`, `includedRotationAnglesIn180DegBin: [180]`, `excludedComplexityBlocks: [5]`, `excludedRotationAngles: []`. |

### 9.3 Worked Numerical Examples for Incomplete Sessions

1. **Worked Example A — Incomplete V1 Pattern Matrix (`visuospatial_pattern_matrix`, $N_{\text{sched}} = 8$):**
   - Suppose `SessionPlan` has $8$ trials (`study = 4000ms`), and SQLite has $6$ responses (`implicitMissingTrialCount = 2`, `status = 'completed'` with warning `DQ_RESPONSE_COUNT_MISMATCH`):
     - Trials `1..5`: confirmed exact matches ($\text{partial}_j = 100\%$, $\text{jaccard}_j = 100\%$).
     - Trial `6`: `timeout_before_confirm` on a `4`-cell target with `2` hits and `1` false alarm ($\text{partial}_6 = 2/4 = 50.0\%$, $\text{jaccard}_6 = 2/(4+1) = 40.0\%$).
     - Trials `7..8`: **no `AssessmentResponseRecord` rows exist**.
   - **M4 Output (Scheduled Denominator $N_{\text{sched}} = 8$, NO silent recorded-only inflation):**
     - `session.scheduled_accuracy_pct` $= \frac{5}{8} \times 100 = 62.5\%$ (`eligibleWithWarnings`).
     - `session.attempted_accuracy_pct` $= \frac{5}{5} \times 100 = 100.0\%$ (Trial `6` is explicit `isMissed == true`; `attemptedTrialCount = 5`).
     - `session.completion_rate_pct` $= \frac{5}{8} \times 100 = 62.5\%$ (`eligibleWithWarnings`).
     - `vis_matrix.mean_partial_pattern_pct` $= \frac{5(100) + 50 + 2(0)}{8} = \frac{550}{8} = \mathbf{68.75\%}$ (`eligibleWithWarnings`, vs. inflated $550/6 = 91.67\%$ if averaged over $K=6$!).
     - `vis_matrix.mean_jaccard_pct` $= \frac{5(100) + 40 + 2(0)}{8} = \frac{540}{8} = \mathbf{67.50\%}$ (`eligibleWithWarnings`).
     - `vis_matrix.falseAlarms` $= 1$ (strictly recorded subset $K=6$, labeled `missingPayloadTrialCount = 2`).

2. **Worked Example B — Incomplete E1 Alternating Cue Switch (`executive_cue_switch`, $N_{\text{sched}} = 12$):**
   - `SessionPlan` schedules Trial 1 (`baseline_first`), `5` `repeat` trials, and `6` `switch` trials (`1` baseline $+ 5 + 6 = 12$).
   - Suppose `Trial 1` is correct (`RT = 900ms`, excluded from repeat/switch), `4` recorded repeat trials are correct (`RTs = [800, 850, 820, 810]`), **`Trial 6` (`repeat` per `SessionPlan`) is missing from SQLite (`implicitMissing`)**, `4` recorded switch trials are correct (`RTs = [950, 990, 960, 980]`), `Trial 4` (`switch`) is an explicit `timeout_no_input` (`isMissed = true`), and `Trial 10` (`switch`) is an incorrect fast tap (`isCorrect = false`, `RT = 700ms`).
   - **M4 Output:**
     - `exec_switch.repeat_accuracy_pct` $= \frac{4}{5} \times 100 = \mathbf{80.0\%}$ (denominator $= 5$ scheduled repeats from plan, NOT $4$ recorded repeats!; `eligibleWithWarnings`).
     - `exec_switch.switch_accuracy_pct` $= \frac{4}{6} \times 100 = \mathbf{66.67\%}$ (denominator $= 6$ scheduled switches; Trial 4 timeout counts in denominator).
     - `exec_switch.repeat_mean_rt_ms` $= \frac{800+850+820+810}{4} = \mathbf{820.0\text{ ms}}$ ($|V_{\text{repeat}}^{+}| = 4 \ge 2$).
     - `exec_switch.switch_mean_rt_ms` $= \frac{950+990+960+980}{4} = \mathbf{970.0\text{ ms}}$ (Trial 10 incorrect tap excluded from $V_{\text{switch}}^{+}$, $|V_{\text{switch}}^{+}| = 4 \ge 2$).
     - `exec_switch.switch_cost_rt_ms` $= 970.0 - 820.0 = \mathbf{+150.0\text{ ms}}$ (`eligibleWithWarnings`, `isExploratory: true`).

### 9.4 Cross-Activity Metric Aggregation Policy
- **Cross-activity blended domain accuracy or mean RT:** **Prohibited** (unequal trial counts `6..12`, heterogeneous chance levels `50%`/`33%`/multi-select, and incompatible multi-tap timing durations).
- **Composite accuracy + RT score:** **Prohibited.**
- **Partial domain coverage (`1/2` activities completed):** **Permitted (`partialCoverage`)**, reporting available activity results alongside explicit `DOMAIN_MISSING_ACTIVITY` without cross-task imputation.

---

## 10. Session Aggregation (`SessionAnalytics`)

`PerformanceAggregator.aggregateSession(...)` operates on persisted `(session, responses, features?, analysis?)`:
1. Runs `DataQualityValidator` -> `DataQualityReport` (checks status, plan presence, duplicate invariants, `totalDurationMs` vs `activeElapsedMs`, and interruption observability).
2. Recomputes deterministic verification vector via `FeatureExtractor.recomputeFromStored` (`DQ_STORED_FEATURE_MISMATCH` flagged if divergent from persisted `PerformanceFeatureRecord`).
3. Emits `SessionAnalytics` preserving:
   - M2/M3 `legacySummaryBand` (`session_completed_all_responded`, etc.) alongside explicit M4 `SessionCompletenessStatus` (`completed_all_responded`, `completed_with_timeouts`, `completed_zero_valid_responses`, `incomplete_or_invalid`) — **never** arbitrary performance grading bands.
   - All common `MetricObservation`s (Section 9.1), `ActivityAnalytics` (Sections 9.2–9.3), and `CanonicalConfigSignature` (Section 13.1).

---

## 11. Domain Aggregation (`DomainAnalytics`)

`DomainAggregator.aggregateDomain(...)` organizes results under `'memory'`, `'attention'`, `'executive'`, and `'visuospatial'`:
- **Blocking DQ Exclusion:** Only completed sessions **without blocking data-quality errors** (`status == 'completed' && !dataQuality.hasBlockingErrors`) contribute to `coveredActivityCodes` and `completedSessionCount`. Incomplete sessions or sessions with blocking DQ errors (`DQ_DUPLICATE_TRIAL_RESPONSE`, `DQ_ZERO_RECORDED_RESPONSES`, etc.) are excluded from coverage and counted separately in `blockedOrIncompleteCountByActivity`.
- `coverageStatus`: `empty` (`0/2` valid activities covered), `partialCoverage` (`1/2`), `fullCoverage` (`2/2`).
- `isConstructValidated`: **`false` (compile-time invariant)** — explicitly separates **operational activity coverage** (`coveredActivityCodes` / `missingActivityCodes`) from **unproven clinical construct validity** (Section 4).
- **Strict Separation of Latest Valid Summary vs. Latest Chronological Status (Blocker 6 Fix):** Emits two distinct maps per activity and **never overwrites the first with the second**:
  1. `latestValidCompletedSessionByActivity`: holds solely the chronologically latest session passing `status == 'completed' && !dataQuality.hasBlockingErrors` (e.g., Session 2 remains shown when Session 3 is incomplete or DQ-blocked).
  2. `latestChronologicalSessionStatusByActivity`: always reflects the chronologically latest `AssessmentSessionRecord` (e.g., Session 3: `{sessionId, status, hasBlockingErrors, blockingReasonCodes, startedAtEpochMs, supersededByOlderValidSession}`), surfacing explicit `CMP_LATEST_SESSION_INELIGIBLE` warnings when newer incomplete/blocked rows exist.

---

## 12. Activity-Specific Aggregation (`ActivityAnalytics`)

Preserves all M2 and M3 specialized metrics keyed strictly by `(activityCode, activityVersion)`, including exact `MetricObservation` eligibility (`withheld` vs `eligible`), `tierBreakdown`, timeout reason counts (`timeout_no_input`, `timeout_before_confirm`, `timeout_partial_sequence`), and exploratory metadata (`isExploratoryActivity`).

---

## 13. Longitudinal Analysis Rules

`LongitudinalAnalyzer` evaluates repeated completed sessions for the **same** `profileId` and `activityCode`, ordered deterministically by `(startedAtEpochMs ASC, completedAtEpochMs ASC, sessionId ASC)`.

### 13.1 Versioned Canonical Configuration Signature & Pre-Hash Invariants (`cfg_v1`)
Matching only `activityVersion` and `trials.length` is insufficient because task parameters, tier splits, rule distributions, or counterbalancing variants alter task demand, and a SHA-256 hash alone cannot prove that a malformed plan is methodologically valid. Therefore M4 **validates structural invariants first**, normalizes canonical demand structures, and **only computes hashes when `configSignatureValid == true`**. Missing or invalid plans yield `configSignatureValid = false`, `baseSignatureHash = null`, `strictSignatureHash = null`, and `CMP_INVALID_CONFIG_SIGNATURE` / `CMP_MISSING_SESSION_PLAN` (`notComparable`).

```text
CanonicalConfigSignature {
  configSignatureVersion : 'cfg_v1'
  configSignatureValid   : bool
  invalidationReasons    : List<String>                // sorted ascending, e.g. 'CFG_INVALID_E2_EXPECTED_SEQ'
  activityCode           : String
  activityVersion        : int
  scheduledTrialCount    : int
  normalizedTierSchedule : List<(tier, count, responseWindowMs)>
  structuralProfile      : ActivityStructuralParams?   // null iff !configSignatureValid
  counterbalanceVariant  : String?                     // e.g. E1 'template_A' | 'template_B'
  baseSignatureHash      : String?                     // SHA-256(canonicalJson(cfg_v1..structuralProfile))
  strictSignatureHash    : String?                     // SHA-256(canonicalJson(cfg_v1..counterbalanceVariant))
}
```

#### Complete Activity-by-Activity Configuration Contract (`cfg_v1`)

| Activity | Required Plan Fields & Pre-Hash Invariants | Normalization Rules & Signature Partition (`base` vs `counterbalanceVariant`) | Excluded Randomization & Why Demand Is Unchanged |
|---|---|---|---|
| **M1 `memory_object_recall`** (`8` trials) | `trials` non-empty; each trial has integer `tier >= 1`, `responseWindowMs > 0`, non-empty `targetIds`, `optionIds`, `gridCols > 0`, `studyMs > 0`, `retentionMs >= 0`. Invariant: `targetIds` subset of `optionIds` (no duplicate IDs inside `targetIds` or `optionIds`). | Sort trial tuples `(tier, targetIds.length, optionIds.length, gridCols, studyMs, retentionMs, responseWindowMs)` -> `baseSignatureHash`; `counterbalanceVariant = null`. | Specific `targetIds` / distractor `EverydayObject` IDs and `optionIds` grid shuffle: preserves equal working-memory load (`2, 3, 4` items) and distractor ratio across seeds (subject to object-familiarity caveat already documented in M2). |
| **M2 `memory_pair_match`** (`6` trials) | `tier >= 1`, `responseWindowMs > 0`, `totalSlots > 0`, `cols > 0`, `studyMs > 0`, `slotAssignments` map, `targetObjectId`, `targetSlotIndex`. Invariant: `slotAssignments[targetSlotIndex] == targetObjectId`; all slot indices in `[0, totalSlots - 1]`. | Sort trial tuples `(tier, slotAssignments.length, totalSlots, cols, studyMs, responseWindowMs)` -> `baseSignatureHash`; `counterbalanceVariant = null`. | Specific `slotAssignments` permutation & `targetObjectId` choice: randomized to prevent cross-trial spatial memorization while preserving equal set size and slot load. |
| **A1 `attention_target_scan`** (`10` trials) | `tier >= 1`, `responseWindowMs > 0`, `rows > 0`, `cols > 0`, `targetSymbolId`, `targetIndices`, `cells`. Invariant: `cells.length == rows * cols`; every `idx` in `targetIndices` has `cells[idx] == targetSymbolId` and zero extra `targetSymbolId` entries exist outside `targetIndices`. | Sort trial tuples `(tier, rows, cols, targetIndices.length, cells.length - targetIndices.length, responseWindowMs)` -> `baseSignatureHash`; `counterbalanceVariant = null`. | Specific `targetSymbolId`, distractor icons, and quadrant coordinates: preserves identical visual search set size (`6, 9, 12` cells) and target prevalence (`1, 2, 3`). |
| **A2 `attention_rule_discrimination`** (`12` trials) | `tier >= 1`, `responseWindowMs > 0`, `ruleType` in `{'equals_five', 'identical_pair', 'ascending_plus_one'}`, bool `expectedMatch`, non-empty `displayText`. **Pre-hash Invariant:** `trials.length == 12`, Tier `1` = `'equals_five'` (`2 Match / 2 Different`), Tier `2` = `'identical_pair'` (`2 Match / 2 Different`), Tier `3` = `'ascending_plus_one'` (`2 Match / 2 Different`). | Group counts `(tier, ruleType, expectedMatch, responseWindowMs)` sorted ascending -> `baseSignatureHash`; `counterbalanceVariant = null`. | Randomly sampled operand digits (`2..9`) within each rule class: preserves identical symbolic comparison rule and `6 Match / 6 Different` probability. |
| **E1 `executive_cue_switch`** (`12` trials) | `tier >= 1`, `responseWindowMs > 0`, `template` in `{'A','B'}`, `activeCue` in `{'shape','size'}`, `transitionType` in `{'baseline_first','repeat','switch'}`, `stimulusShape`, `stimulusSize`, `expectedChoice`. **Pre-hash Invariants (Blocker 3 Verified Balance):** `trials.length == 12`, Trial `0` is `baseline_first`, `5` repeat + `6` switch transitions matching consecutive `activeCue` equality, `6 shape` + `6 size` cues, `expectedChoice == (activeCue == 'shape' ? stimulusShape : stimulusSize)`, `3×4` stimulus totals, **AND exact `(transitionType, stimulusShape, stimulusSize)` distribution** (`baseline: {large_circle: 1}`; `repeat: {small_circle: 2, large_square: 1, small_square: 2}`; `switch: {large_circle: 2, small_circle: 1, large_square: 2, small_square: 1}`), plus **`switch` cue split = `3 shape / 3 size`** and **`repeat` cue split multiset = `{2, 3}`**. | Base profile hashes sorted `(tier, responseWindowMs)` + transition totals + `(transitionType, stimulusShape, stimulusSize)` counts + `switch` cue balance (`3/3`) + unordered `repeat` cue balance (`{2,3}`) -> identical **`baseSignatureHash`** across valid Template A & Template B; `counterbalanceVariant = 'template_${template}'` differs cleanly in **`strictSignatureHash`**. | Seed parity (`seed.isEven` selecting Template A vs B): both share exact stimulus × transition schedule while swapping only which rule opens on Trial 1 (`shape` vs `size`), compared cleanly with warning `CMP_WARN_COUNTERBALANCED_TEMPLATE_SHIFT`. Any modified schedule violating `(transition, stimulus)` counts fails base equivalence cleanly. |
| **E2 `executive_step_sequencing`** (`6` trials) | `tier >= 1`, `responseWindowMs > 0`, `rows > 0`, `cols > 0`, `ruleType` in `{'ascending','descending','filtered_ascending'}`, `tilePositions` map, `distractorIds` list, `expectedSequence` list, `maxUniqueSelections > 0`. **Pre-hash Invariants:** `tilePositions.length == rows * cols`, distinct integer `tileId`s, `distractorIds` subset of `tilePositions.values`, `maxUniqueSelections == expectedSequence.length`, and `expectedSequence` equals exact rule evaluation over `tilePositions.values \ distractorIds`. | **Blocker 4 Fix:** Inspection of `executive_trial_generator.dart:105-166` shows `expectedSequence` & `distractorIds` are **deterministic constants across all `v1` seeds** while only `tilePositions` slot indices shuffle! Therefore M4 includes exact sorted trial tuples `(tier, rows, cols, ruleType, expectedSequence, distractorIds, maxUniqueSelections, responseWindowMs)` inside **`baseSignatureHash`** (never collapsing `[1,2,3,4]` with `[2,3,5,6]`); `counterbalanceVariant = null`. | Randomized `tilePositions` grid slot placement: keeps `4`-target numeral sets and distractor identities invariant across seeds. **Explicit Unvalidated Assumption:** Spatial distance/visual scan paths across `tilePositions` vary slightly by seed without experimental validation (`CMP_WARN_E2_SPATIAL_LAYOUT_VARIED`). |
| **V1 `visuospatial_pattern_matrix`** (`8` trials) | `tier >= 1`, `responseWindowMs > 0`, `rows > 0`, `cols > 0`, `targetCount > 0`, `targetCells` list, `studyMs > 0`, `retentionMs > 0`. **Pre-hash Invariants:** `targetCells.length == targetCount`, all cell indices unique and within `[0, rows * cols - 1]`. | Sort trial tuples `(tier, rows, cols, targetCount, studyMs, retentionMs, responseWindowMs)` -> `baseSignatureHash`; `counterbalanceVariant = null`. | Specific `targetCells` coordinates and `usedFallbackPattern` flag (`usedFallbackPattern` logged in quality report): all generated patterns satisfy identical non-collinearity/orthogonality & study/retention timing constraints. |
| **V2 `visuospatial_mental_rotation`** (`9` trials) | `tier >= 1`, `responseWindowMs > 0`, `complexityBlocks` in `{4,5}`, `rotationAngleDeg` in `{90,180,270}`, `angularDisparityDeg` in `{90,180}`, `expectedOptionIndex` in `{0,1,2}`, `referenceCoords`, `referenceAnchor`, `options`. **Pre-hash Invariants (Explicitly Verified):** `options.length == 3`; option roles contain exact set `{'target','mirror','structural'}` with `options[expectedOptionIndex].role == 'target'`; `angularDisparityDeg == (rotationAngleDeg == 180 ? 180 : 90)`; per 3-trial block (`t1..3`, `t4..6`, `t7..9`) `rotationAngleDeg` multiset equals `{90:1, 180:1, 270:1}`; AND `VisuospatialTrialGenerator.areOptionsRotationallyUnique(...)` passes (canonical `rotationInvariantKey` proves target matches reference under planar rotation, mirror differs under rotation, structural differs from both). | Normalize sorted block distributions of `(tier, complexityBlocks, angularDisparityDeg, rotationAngleDeg, optionsCount: 3, responseWindowMs)` -> `baseSignatureHash`; `counterbalanceVariant = null`. Notice canonical polyomino normalization guarantees 4-block/5-block asymmetry & chirality uniqueness without hashing exact coordinates. | Drawn `shapeId` order (`L4`/`J4`, `F5`/`P5`/`N5`), random permutation order of `{90,180,270}` within each block, distractor angles, and shuffled `expectedOptionIndex` (`3/3/3` overall): preserves equal mental-rotation angular disparity load and 3AFC chance rate. |

### 13.2 Longitudinal Comparability Preconditions (`ComparabilityStatus`)
For earlier $S_1$ and later $S_2$:
1. Same `profileId`, same `activityCode`, same `activityVersion`, both `status == 'completed'`, zero blocking `DQ_*` errors, and both `configSignature.configSignatureValid == true` with matching `configSignatureVersion` and `baseSignatureHash` (otherwise `notComparable`).
2. Both pass per-metric eligibility for metric $M$ (else `insufficientData`).
3. **Counterbalancing & Context Qualifiers (`comparableWithWarnings`):** `S_1.counterbalanceVariant != S_2.counterbalanceVariant` emits `CMP_WARN_COUNTERBALANCED_TEMPLATE_SHIFT`; assistance/locale changes emit `CMP_WARN_ASSISTANCE_CHANGED` / `CMP_WARN_LOCALE_CHANGED`; response-backed prior sessions emit `CMP_WARN_REPEATED_EXPOSURE`.

### 13.3 Difference Calculations & Neutral Labels
- `absoluteDelta = laterValue - earlierValue` (`pp`, `ms`, `score`).
- `relativeDeltaPct`: computed **strictly** for ratio latencies (`mean_rt_ms`, `median_rt_ms`, `firstResponseLatencyMs`) when `earlierValue > 0.0`; `null` when `earlierValue == 0.0` or for percentage metrics.
- `ChangeDirection`: `notComparable`, `insufficientData`, `noMeaningfulDifference` ($|\Delta| < \epsilon_{\text{quant}}$: `< 0.01` rounded %, `< 0.5 ms` latencies — precision floor only), `increased`, `decreased`.

### 13.4 Deterministic Longitudinal Baseline & Cohort Selection Rules
Given all persisted `AssessmentSessions` for `(profileId, activityCode)` sorted ascending by `(startedAtEpochMs ASC, completedAtEpochMs ?? -1 ASC, sessionId ASC)`:

1. **Incomplete Latest Chronological Session:**
   - Incomplete (`in_progress`, `paused`, `abandoned`) sessions or sessions with blocking DQ errors (`hasBlockingErrors == true`) are **never** eligible comparison targets or baselines.
   - If the chronologically latest row in `AssessmentSessions` for `(profileId, activityCode)` is incomplete or blocked, record `latestChronologicalSessionStatus` and emit a profile/activity warning (`CMP_LATEST_SESSION_INELIGIBLE`); do **not** treat an incomplete latest session as completed history.
2. **Valid Completed Cohort Partitioning (Configuration Changes):**
   - Only sessions with `status == 'completed' && !hasBlockingErrors && configSignature.configSignatureValid` belong to active cohorts partitioned strictly by key **`cohortKey = (activityVersion, configSignatureVersion, baseSignatureHash)`**.
   - Whenever task configuration or `activityVersion` changes (`baseSignatureHash` differs), a **new comparability cohort** starts; metrics are **never** bridged across cohort boundaries (`CMP_CONFIG_SIGNATURE_MISMATCH` -> `notComparable`).
3. **Target Selection ($S_{\text{target}}$):**
   - $S_{\text{target}}$ is the chronologically latest session in the valid pool (`status == 'completed' && !hasBlockingErrors && configSignatureValid`). Notice its active cohort is $C_{\text{target}} = \text{cohort}(S_{\text{target}})$.
4. **Immediate Previous-Session Selection (No Silent Substitution):**
   - Inspect the immediately preceding completed session $S_{\text{prev}}$ before $S_{\text{target}}$ (including sessions blocked by DQ errors or config mismatch):
     - If `S_prev` is `in_progress`/`paused`/`abandoned`: ignore incomplete abandoned artifacts in completed chronology *while incrementing `skippedIncompleteAttemptCount`* cleanly.
     - If the immediately preceding **completed** session $S_{\text{prev\_completed}}$ has `hasBlockingErrors == true`, `configSignatureValid == false`, or a different `cohortKey`: emit the primary previous-session comparison status as **`notComparable`** (with exact reason `CMP_BLOCKING_DQ_ERROR` / `CMP_CONFIG_SIGNATURE_MISMATCH` / `CMP_MISSING_SESSION_PLAN`) — **never silently replace `S_prev_completed` with an older session as if no incompatible completed session intervened**. Optionally, emit a secondary cohort comparison against the most recent session *inside* $C_{\text{target}}$ tagged explicitly `isAdjacentCompletedSession: false` and `skippedInterveningCompletedCount > 0`.
   - **Earliest-Baseline vs. Previous-Session Role (Decision B Closed):** Both comparisons are computed as independent `LongitudinalComparison` records without overwriting each other: **`previous_session`** (`defaultComparisonRole = 'previous_session'`, comparing $S_{\text{prev\_completed}} \rightarrow S_{\text{target}}$) serves as the primary default comparison view, while **`earliest_valid_baseline`** (`earliest_baseline`, comparing $S_{\text{baseline}} \rightarrow S_{\text{target}}$ inside cohort $C_{\text{target}}$) is exposed separately. If $S_{\text{baseline}}.\text{sessionId} == S_{\text{target}}.\text{sessionId}$, baseline comparison is marked unavailable (`CMP_NO_PRIOR_COMPARABLE_SESSION`).
6. **Per-Metric Ineligibility Inside Comparable Sessions (No Metric Skipping):**
   - If $S_{\text{baseline}}$ or $S_{\text{prev\_completed}}$ is structurally comparable (same `cohortKey`) yet lacks a valid measurement for metric $M$ (e.g. `validTimedResponseCount < 2` -> `responseConsistencyIndex` withheld on an intermediate session), emit `LongitudinalComparison` for metric $M$ with **`ComparabilityStatus.insufficientData`** (`CMP_INSUFFICIENT_OBSERVATIONS`). **Never** reach backward past an eligible session with missing metric $M$ to pull a value from a different earlier session!
7. **E1 Counterbalance Variants (`template_A` vs `template_B`):**
   - Because Template A and Template B share `baseSignatureHash` (and differ only in `counterbalanceVariant` / `strictSignatureHash`), they fall in the same `baseSignatureHash` cohort and are compared cleanly as **`comparableWithWarnings`** (`CMP_WARN_COUNTERBALANCED_TEMPLATE_SHIFT`), while `strictSignatureHash` remains available for strict identical-template filtering.

---

## 14. Practice-Effect & Prior-Attempt Bookkeeping

To prevent claiming familiarity effects without verifiable evidence (Issue 3 & Semantic Clarification #3):
1. `AnalyticsRepository` computes **distinct evidence-tiered counts** before a target session $S$ (same `profileId`, `activityCode`, `startedAt < S.startedAt`):
   - `priorSessionRecordCount`: all prior `AssessmentSessions` rows (any status, including `0`-response abandoned rows).
   - `priorSessionsWithRecordedTrialsCount`: prior sessions (any status) with **$\ge 1$ persisted `AssessmentResponseRecord`**.
   - `priorAssistedWithRecordedTrialsCount`: subset of `priorSessionsWithRecordedTrialsCount` where `assistedByCaregiver == true`.
   - `priorCompletedSessionCount`: prior sessions with `status == 'completed' && !hasBlockingErrors`.
2. **Evidence & Caveat Rule:**
   - **Verified interaction ≠ independent unassisted participation:** Having $\ge 1$ recorded response row proves only that trial interaction telemetry was written under that `profileId`—it does **not** prove independent, unassisted stimulus exposure (especially when `assistedByCaregiver == true`).
   - Repeat-exposure warnings (`CMP_WARN_REPEATED_EXPOSURE`, `EXP_REPEATED_EXPOSURE_CAVEAT`) are emitted **when and only when `priorSessionsWithRecordedTrialsCount >= 1`**, explicitly displaying `priorSessionsWithRecordedTrialsCount`, `priorCompletedSessionCount`, and `priorAssistedWithRecordedTrialsCount` (if $>0$).
   - Empty `0`-response abandoned records produce `ExposureEvidenceStatus.unverifiedPriorAttemptOnly` via `priorSessionRecordCount` and never trigger practice/familiarity claims.

---

## 15. Explainability Rules & Templates

Every `ExplanationItem` is traceable (`id`, `category`, `templateKey`, `reasonCodes`, `metricId`, `formulaSummaryCode`, `sourceSessionId`, `comparisonSessionId`, `measuredParameters`, `limitationCodes`) across all 12 categories:
1. `session_completion` (`expSessionCompleted`, `expSessionCompletedWithTimeouts`, `expSessionZeroValid`)
2. `accuracy` (`expAccuracyDescriptive` — reporting both scheduled % and attempted % when they differ)
3. `reaction_time` (`expRtSummary`, `expRtUnavailable`)
4. `response_consistency` (`expConsistencyAvailable`, `expConsistencyWithheld` — including `validCount < 2` and `meanRt <= 0`)
5. `activity_specific` (`expExecSwitchCost`, `expExecSeqPositional`, `expVisMatrixOverlap`, `expVisRotationErrors`, `expMemoryPartialRecall`, `expAttentionScanPartial`, `expExploratoryWithheld`)
6. `domain_summary` (`expDomainPartialCoverage`, `expDomainFullCoverage`, `expDomainEmpty` — explicitly separating coverage from construct validity)
7. `longitudinal_difference` (`expLongitudinalDiffPct`, `expLongitudinalDiffRt`, `expLongitudinalNoDiff`)
8. `insufficient_data` (`expInsufficientDataForMetric`)
9. `missing_activity_data` (`expDomainMissingActivity`)
10. `incomparable_sessions` (`expSessionsNotComparable` — citing `configSignature` / version / missing-plan codes)
11. `repeated_exposure_caveat` (`expRepeatedExposureCaveat` — parameterized strictly by verified `priorSessionsWithRecordedTrialsCount` + `priorCompletedSessionCount`)
12. `data_quality_warning` (`expQualityCaregiverAssisted`, `expQualityInterruptionUnknown`, `expQualityMissingPlan`, `expQualityFastRts`, `expQualityDurationMismatch`)

---

## 16. Data Contracts (Reproducibility-Clean Immutable Models)

In `mobile/lib/features/analytics/analysis_result_model.dart`, deterministic output is strictly decoupled from volatile generation timestamps (Issue 2):

```dart
enum DataQualitySeverity { error, warning, info }
enum InterruptionStatus { unknown, currentlyPaused }
enum ExposureEvidenceStatus { none, verifiedTrialInteraction, unverifiedPriorAttemptOnly }
enum EligibilityStatus { eligible, eligibleWithWarnings, withheld, ineligible }
enum MetricCategory { completion, accuracy, reactionTime, consistency, activitySpecific }
enum DomainCoverageStatus { empty, partialCoverage, fullCoverage }
enum ComparabilityStatus { comparable, comparableWithWarnings, notComparable, insufficientData }
enum ChangeDirection { increased, decreased, noMeaningfulDifference, notComparable, insufficientData }
```

### Core Composite Contracts
1. **`CanonicalConfigSignature`** (`configSignatureVersion`, `activityCode`, `activityVersion`, `scheduledTrialCount`, `tierSchedule`, `structuralProfile`, `counterbalanceVariant`, `baseSignatureHash`, `strictSignatureHash`)
2. **`DataQualityIssue`** & **`DataQualityReport`** (includes `interruptionStatus`, `planVerified`, `storedFeaturesVerified`, `recomputedFromRaw`, `durationVerified`, `excludedDuplicateCount`, `excludedInvalidRtCount`, `fastRtCount`, `outOfWindowRtCount`, `issues`)
3. **`MetricEligibility`** & **`MetricObservation`** (`metricId`, `category`, `value` [`null` iff withheld/ineligible], `unit`, `isExploratory`, `prototypeValidationStatus` [`'unvalidated_research_prototype'` on every M3 exploratory observation], `eligibility`, `sourceField`, `formulaId`)
4. **`ActivityAnalytics`** & **`SessionAnalytics`** (includes `configSignature`, `legacySummaryBand`, `completenessStatus`, `exposureStatus`, `priorSessionRecordCount`, `priorSessionsWithRecordedTrialsCount`, `priorAssistedWithRecordedTrialsCount`, `priorCompletedSessionCount`, `commonMetrics`, `activityAnalytics`, `dataQuality`, `explanations`)
5. **`DomainAnalytics`** (`isConstructValidated = false`, `coverageStatus`, `coveredActivityCodes`, `missingActivityCodes`, `blockedOrIncompleteCountByActivity`, `latestValidCompletedSessionByActivity`, `latestChronologicalSessionStatusByActivity`, `activityComparisons`, `explanations`)
6. **`LongitudinalComparison`** (`comparisonRole` [`'previous_session' | 'earliest_valid_baseline' | 'cohort_adjacent'`], `configSignatureVersion`, `baselineConfigHash`, `comparisonConfigHash`, `isAdjacentCompletedSession`, `skippedInterveningCompletedCount`, `comparability`, `direction`, `earlierValue`, `laterValue`, `absoluteDelta`, `relativeDeltaPct`, `priorSessionsWithRecordedTrialsCount`, `priorCompletedSessionCount`, `warningCodes`, `incomparabilityReasonCode`, `explanationKeys`)
7. **`ExplanationItem`** (Section 15 fields)
8. **`DeterministicProfileAnalysis`** (100% pure function of persisted records + algorithm/signature versions; **zero** runtime timestamps or UUIDs):
   - `String profileId`, `String analysisAlgorithmVersion` (`'analytics_m4_v1'`), `String configSignatureVersion` (`'cfg_v1'`), `bool isNonDiagnosticPrototype` (`true`), `List<SessionAnalytics> sessionAnalyses`, `Map<String, DomainAnalytics> domainAnalyses`, `Map<String, List<LongitudinalComparison>> comparisonsByActivity`, `List<ExplanationItem> profileExplanations`, `String toCanonicalJson()`.
9. **`AnalysisGenerationMetadata`** (volatile provenance metadata kept outside deterministic comparison):
   - `int generatedAtEpochMs`, `String engineContractVersion`, `Map<String, String> sourceEngineVersionsBySessionId`.
10. **`AnalysisResult` (`ProfileAnalysisBundle`)**:
    - `DeterministicProfileAnalysis payload`, `AnalysisGenerationMetadata metadata`.

---

## 17. Reproducibility, Persistence & Canonical Serialization Design

### 17.1 Exact Source Inputs & Separation of Volatile Metadata
- **Exact Source Inputs:** Persisted `AssessmentSessionRecord`s, deduplicated `AssessmentResponseRecord`s, `sessionPlanJson`, and stored `PerformanceFeatureRecord`/`AnalysisResultRecord` (for integrity comparison only). Live trial generators are **never** invoked during historical analysis.
- **Reproducibility Contract:** Repeated execution of M4 over identical SQLite inputs under the same `analysisAlgorithmVersion` / `configSignatureVersion` produces **bit-identical `payload.toCanonicalJson()`**, while `metadata.generatedAtEpochMs` tracks execution timestamp outside `payload`.
- **Hybrid Persistence Choice:** Retain v3 single-session atomic snapshots written at completion by `AssessmentRepository.completeSession`, and compute `ProfileAnalysisBundle` deterministically on demand from indexed SQLite reads (latency to be benchmarked in M4 tests on local storage rather than assumed).

### 17.2 Canonical Deterministic Serialization (`toCanonicalJson()`)
No runtime timestamps, random UUIDs (`Uuid().v4()`), hash-iteration order variance, or locale-specific number formatting (`intl.NumberFormat` commas/Arabic-Indic numerals) may enter `DeterministicProfileAnalysis`. Every collection obeys an explicit deterministic total order before recursive key-sorted JSON serialization (`SplayTreeMap<String, Object?>` at all nesting levels):

| Collection / Field | Mandatory Deterministic Ordering & Normalization Rule |
|---|---|
| **Sessions (`sessionAnalyses`)** | Sorted ascending by `(startedAtEpochMs ASC, completedAtEpochMs ?? -1 ASC, sessionId ASC)`. |
| **Responses inside Aggregation** | Sorted ascending by `(sequenceOrder ASC, trialKey ASC, respondedAt ASC, id ASC)`. |
| **Domains (`domainAnalyses`)** | Fixed alphabetical domain keys: `['attention', 'executive', 'memory', 'visuospatial']`. |
| **Activities (`coveredActivityCodes`, `missingActivityCodes`, `comparisonsByActivity` keys, `blockedOrIncompleteCountByActivity`)** | Sorted lexicographically ascending by `activityCode ASC`. |
| **Metric Observations (`commonMetrics`, `activityAnalytics.metrics`, `tierBreakdown`, `timeoutReasonCounts`)** | `SplayTreeMap` sorted lexicographically ascending by `metricId ASC` / map key `ASC`. |
| **Data-Quality Issues (`dataQuality.issues`)** | Sorted ascending by `(severity.index ASC, code ASC, affectedField ?? '' ASC, excludedCount ?? -1 ASC)`. |
| **Explanations (`explanations`, `profileExplanations`)** | Deterministic `id = '${sourceSessionId}_${comparisonSessionId ?? "none"}_${category}_${templateKey}_${metricId ?? "all"}'`; sorted ascending by `(sourceSessionId ASC, comparisonSessionId ?? '' ASC, category ASC, templateKey ASC, metricId ?? '' ASC, id ASC)`. |
| **Longitudinal Comparisons (`comparisonsByActivity[code]`)** | Sorted ascending by `(baselineStartedAtEpochMs ASC, comparisonStartedAtEpochMs ASC, baselineSessionId ASC, comparisonSessionId ASC, metricId ASC)`. |
| **Warning, Reason, Limitation & Explanation Codes** | Deduplicated via `Set` and sorted lexicographically ascending (`list.sort()`). |
| **All Nested JSON Maps (`measuredParameters`, `structuralProfile`, `payload`)** | Recursively copied into `SplayTreeMap<String, Object?>` ordered by `String` key (`compareTo`); floats serialized canonically using Dart dot-decimal formatting (`v.toString()`, rejecting `-0.0` by normalizing `-0.0 -> 0.0`). |

---

## 18. Database Migration Assessment

**Decision: Zero Database Schema Migration Required for M4.0 (`schemaVersion` remains `3`).**
- Preserves all M1–M3 tables, indexes, and records unchanged.
- Honest representation (`InterruptionStatus.unknown`, `ExposureEvidenceStatus.unverifiedPriorAttemptOnly`) prevents inventing columns prematurely; any future historical pause logging or snapshot caching belongs cleanly to an optional reviewed `v4` migration in M5+.

---

## 19. Localization Strategy (`en`, `ur`, `sd`)

- Business logic emits only language-independent codes (`templateKey`, `reasonCodes`, numeric parameters).
- Parameterized `AnalyticsL10n` helper resolves `AppLocalizations` keys across `app_en.arb`, `app_ur.arb`, and `app_sd.arb` (with existing `Sindhi*FallbackDelegate`).
- Signed deltas (`+10.0 pp`, `-145 ms`) and decimal statistics inside RTL Urdu/Sindhi text wrap in explicit Unicode LTR isolates (`\u2066...\u2069`) or `Directionality(textDirection: TextDirection.ltr)` spans so signs and units never visually invert.

---

## 20. Privacy and Offline Behavior

- 100% on-device execution over local SQLite; zero network calls, zero third-party telemetry, strict `WHERE profile_id = :profileId` isolation across all analytics and longitudinal queries, preserving cascading deletes.

---

## 21. Accessibility Requirements

- Wrappable text layout (`Flexible`/`Expanded`/`Wrap`) tested on `360×640` with `largeTextEnabled: true`.
- Explicit LTR numeric isolation in RTL locales.
- Declarative `Semantics` labels supplied on every `MetricObservation` and `ExplanationItem` for screen-reader consumption by future M5 views.

---

## 22. Detailed Testing Strategy & Acceptance Conditions

All **40** existing M1–M3 tests remain untouched and passing alongside 7 M4 test suites:

| Planned M4 Test Suite | Core Verification Scope | Acceptance Criteria |
|---|---|---|
| `data_quality_validator_test.dart` | Status checks; **`paused` -> `currentlyPaused` vs. `completed` (with large wall-clock gap) -> `unknown`**; **duration withholding on `null`, `< 0`, `!= activeElapsedMs`, and non-completed sessions**; **universal payload-integrity table** (valid vs timeout-partial vs timeout-malformed vs missing-record vs non-missed-malformed); missing plan fallback (`N_fallback`, zero-response `hasBlockingErrors`, **withheld `response_consistency_index` (`ELIG_MISSING_PLAN_REQUIRED`)**, withheld condition/scheduled-activity metrics); duplicate/unknown `trialKey`; fast/out-of-window RT warnings. | Exact `DQ_*`, `ELIG_*`, and `InterruptionStatus` assertions; zero false pauses; consistency strictly withheld on missing plan; duration withheld on mismatch. |
| `performance_aggregator_test.dart` | `0`/`1` RT & **`meanRt == 0` consistency withholding**; Worked Examples A (incomplete V1 `6/8`) & B (incomplete E1 `11/12` plan-reconstructed repeat/switch) proving scheduled denominators prevent silent recorded-only inflation; malformed non-missed payload withholding; **V2 angular disparity testing verifying `[90, 270]` bin folding (`angularDisparityDeg == 90`), `excludedComplexityBlocks: [5]`, `>= 2` valid correct responses in BOTH `90°` (`[90,270]`) and `180°` bins, and exact trace parameters (`includedRotationAnglesIn90DegBin`, `excludedRotationAngles`)**; `prototypeValidationStatus == 'unvalidated_research_prototype'` on every M3 metric observation. | Hand-verified numerators/denominators match (`<= 1e-6`); zero fabricated payloads; explicit `90°` & `180°` bin minimums verified. |
| `domain_aggregator_test.dart` | `0/2`, `1/2`, `2/2` domain coverage; **sessions with blocking DQ errors excluded from `coveredActivityCodes`**; **`latestValidCompletedSessionByActivity` retains Session 2 while `latestChronologicalSessionStatusByActivity` reports blocked/incomplete Session 3 without overwriting Session 2**; `isConstructValidated == false`; unequal trial counts; zero blended cross-activity scores. | Incomplete/blocked latest sessions never overwrite `latestValidCompletedSessionByActivity` or inflate coverage. |
| `longitudinal_analyzer_test.dart` | `CanonicalConfigSignature` (`cfg_v1`) pre-hash invariants for all 8 activities; **E1 equivalence test fixture proving: (1) valid Template A & B produce identical `baseSignatureHash`, (2) distinct `strictSignatureHash`, (3) identical `(transitionType, stimulusShape, stimulusSize)` distribution, and (4) a deliberately altered switch/repeat stimulus schedule fails `baseSignatureHash` equivalence**; **E2 exact `expectedSequence` hash sensitivity (`[1,2,3,4]` vs `[2,3,5,6]` not collapsed) + spatial shuffle warning**; both `previous_session` (default) & `earliest_valid_baseline` computed separately; incomplete latest & blocked intermediate session handling; `unverifiedPriorAttemptOnly` vs verified trial interaction. | E1 equivalence proof & altered-template failure pass; E2 numerical sets distinct; zero silent substitutions or false familiarity claims. |
| `explanation_engine_test.dart` | All 12 `ExplanationCategory` templates; parameter accuracy; **`AnalysisResult` schema/template contract checks** verifying (a) closed `templateKey` allowlist, (b) **zero** affirmative diagnostic claim patterns (e.g. positive dementia/Alzheimer/MCI/impairment/decline assertions) across extreme fixture profiles (`0%`, `100%`, `-50% pp` drop, slow RT), and (c) legitimate non-diagnostic disclaimers ("not diagnostic", negative framing) **pass cleanly without false-positive rejection**. | Claim-level & template-contract assertions pass across extreme edge fixtures without breaking legitimate disclaimers. |
| `analytics_reproducibility_test.dart` | Repeated runs over identical persisted DB inputs inserted/queried in shuffled order produce **bit-exact `payload.toCanonicalJson()`**, verifying deterministic map-key sorting (`SplayTreeMap`), sorted issue/code/explanation lists, dot-decimal formatting, normalized `-0.0`, and isolation from `metadata.generatedAtEpochMs`. | Byte-for-byte identical canonical JSON across runs, distinct timestamps, and varying locale settings. |
| `analytics_localization_test.dart` | Rendering across `en`, `ur` (RTL), `sd` (RTL) at `360×640` + `largeTextEnabled: true`, verifying LTR isolates around signed deltas (`-145 ms`, `+10.0 pp`) and zero overflow. | Zero layout errors; exact visual order of signed numbers and units in RTL. |

---

## 23. Acceptance Criteria for Future M4 Implementation

0. **Mandatory Pre-Implementation Scope Gate:** Formally reconcile [`PROJECT_REQUIREMENTS.md`](file:///c:/Users/n%20tech/OneDrive/Desktop/Yaadasht/docs/PROJECT_REQUIREMENTS.md) (`FR-09`, re-assigning `fl_chart` visual trend UI from M4 to M5) with written authorization before M4 coding begins.
1. `flutter analyze` returns `0` issues; all **40** existing M1–M3 tests + all 7 new M4 suites pass with zero relaxed/deleted assertions (`HistoryScreen` & PDF UI deferred cleanly to M5; no `fl_chart`/`pdf` added in M4).
2. `schemaVersion` remains `3`; M1–M3 completion, `FeatureExtractor.engineVersion = 'descriptive_m2_v1'`, and scoring mechanics remain untouched; M4 stamps `analysisAlgorithmVersion = 'analytics_m4_v1'`.
3. Canonical analysis payloads reproduce deterministically (`toCanonicalJson()`) independent of wall-clock run timestamps.
4. No diagnostic classifications, false pause inferences, missing-plan consistency scores, unverified exposure claims, or undefined `meanRt == 0` / `validCount == 1` consistency outputs exist.

---

## 24. Risks and Mitigations

| Risk | Mitigation |
|---|---|
| Inferring pauses from `completedAt - startedAt - activeElapsedMs` causing false alarms | Strictly prohibited; completed sessions emit `InterruptionStatus.unknown` under v3 schema. |
| Overstating `response_consistency_index` when original plan is absent | Strictly withheld (`ELIG_MISSING_PLAN_REQUIRED`) whenever `planVerified == false`. |
| Claiming practice effects when a participant never saw Trial 1 | Separate `priorSessionRecordCount` from `priorSessionsWithRecordedTrialsCount`; only verified trial interactions trigger exposure caveats. |
| Comparing E1 Template A and B blindly or collapsing distinct E2 numeral sets | Versioned `CanonicalConfigSignature` (`cfg_v1`) enforces `(transitionType, stimulus)` balance in E1 and keeps distinct E2 `expectedSequence` sets inside `baseSignatureHash`. |
| Division by zero / undefined CV in consistency (`meanRt == 0` or `validCount == 1`) | Explicitly withheld with `ELIG_UNDEFINED_ZERO_MEAN_RT` / `ELIG_INSUFFICIENT_RT_FOR_DISPERSION`. |
| Flaky substring anti-diagnosis tests rejecting disclaimers | Replaced with closed template allowlists and positive diagnostic-claim regex assertions that preserve disclaimers. |

---

## 25. Implementation Sequence (Post-Approval Only)

0. **Step 0 — Pre-Coding Requirements Reconciliation Gate (Blocker 7):** Obtain written sign-off to update `docs/PROJECT_REQUIREMENTS.md` (`FR-09`: move `fl_chart` History UI from M4 to M5) and `HistoryScreen` milestone notice cleanly.
1. `analysis_result_model.dart` + `CanonicalConfigSignature` + `analytics_repository.dart` + repository & config-signature/E1-equivalence tests.
2. `data_quality_validator.dart` (including Universal Payload-Integrity Matrix) + `metric_eligibility_evaluator.dart` + `DQ_*` / `ELIG_*` tests.
3. `performance_aggregator.dart` + `domain_aggregator.dart` (`latestValidCompleted` vs `latestChronologicalStatus`) + `longitudinal_analyzer.dart` (`previous_session` default + `earliest_valid_baseline`) + canonical reproducibility & edge-case tests.
4. `explanation_engine.dart` + `AnalyticsL10n` (`en`/`ur`/`sd` ARB keys) + explainability/claim-audit & RTL accessibility tests + SQLite query latency benchmark on target test profiles.

---

## 26. Closed Decisions, Open Implementation Gates & Review Checkpoints

### Decisions Closed in `v3.1` (Section 3 Resolution)
1. **Decision A — `FeatureExtractor.engineVersion`:** **Resolved.** Preserve `'descriptive_m2_v1'` on historical and M2/M3 `AnalysisResults` rows cleanly without rewriting history; track M4 independently via **`analysisAlgorithmVersion = 'analytics_m4_v1'`**.
2. **Decision B — Longitudinal Default Comparison:** **Resolved.** Compute both **`previous_session`** and **`earliest_valid_baseline`** separately (`LongitudinalComparison.comparisonRole`); future M5 views make **`previous_session`** the primary default and expose **`earliest_valid_baseline`** separately.
3. **Decision C — `HistoryScreen` Scope:** **Resolved Architecturally / Gated Formally.** Keep M4.0 strictly engine-only (no `fl_chart` or PDF packages in M4), conditional on completing the **Pre-Implementation Requirements Gate (Step 0)** reconciling `FR-09` cleanly to M5 before M4 coding starts.

### Verified Review Checkpoints A–H
- **Review A (Architecture):** Reuses Drift v3 schema, `FeatureExtractor.recomputeFromStored`, `ActivityMetricExtractor`, and `AppLocaleCodes` without duplicate engines or schema changes.
- **Review B (Mathematical Correctness):** Fixed 1-sample, zero-mean RT, and missing-plan consistency withholding; enforced universal payload-integrity table across all 8 activities; documented V2 `[90, 270]` disparity bin symmetry folding & 5-block exclusion; removed duration-max guessing.
- **Review C (Research Defensibility):** Replaced heuristic pause/exposure guesses with `unknown` / `unverifiedPriorAttemptOnly`; separated `latestValidCompletedSessionByActivity` from `latestChronologicalSessionStatusByActivity`; stamped `prototypeValidationStatus = 'unvalidated_research_prototype'` on every M3 metric observation.
- **Review D (Reproducibility):** Separated `DeterministicProfileAnalysis` from `AnalysisGenerationMetadata` and defined recursive total ordering & `SplayTreeMap` canonical JSON rules for all 10 collections.
- **Review E (Longitudinal Validity):** Verified E1 Template A/B `(transitionType, stimulus)` balance proof, preserved E2 numerical sets in `cfg_v1` + documented `tilePositions` spatial caveat, and enforced explicit previous/earliest baseline cohort selection.
- **Review F (Explainability):** All 12 explanation categories trace directly to `metricId`, `reasonCodes`, `formulaSummaryCode`, and `measuredParameters`.
- **Review G (Localization):** Zero hardcoded prose; LTR isolates safeguard signed numeric/unit deltas in Urdu/Sindhi RTL.
- **Review H (Testability):** Added E1 A/B hash equivalence/alteration fixture, universal payload-integrity coverage, `90°`/`180°` >=2 bin checks, claim-based anti-diagnosis testing, and preservation of all 40 M1–M3 tests.
