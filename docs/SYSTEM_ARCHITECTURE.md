# System Architecture — Yaadasht

**Status:** Milestone 4.0 Analytics & Explainability Engine Implemented

## 1. Architectural Style
Yaadasht uses an **Offline-First Local-Core Architecture** in Flutter paired with an **Optional Companion Research API** in Python/FastAPI:

- **Primary Runtime (On-Device Mobile App):** All UI, localization, state management, SQLite/Drift persistence, deterministic trial generation, monotonic RT timing, feature extraction, and the Milestone 4.0 Analytics & Explainability Engine (`analytics_m4_v1`) execute locally on-device with zero internet dependency; visual charts & PDF reports remain scoped for M5.
- **Secondary Runtime (Optional Backend & Analytics Pipeline):** FastAPI + SQLAlchemy + Scikit-learn/Pandas/NumPy provide an optional companion API and Python research workspace.

## 2. Implemented Mobile Application Layers (`mobile/lib/`)

```text
Presentation Layer (app/theme.dart, onboarding, profile, dashboard, history, analytics/analytics_dashboard_screen.dart, assessments/{shared,memory,attention,executive,visuospatial}, settings)
        │  watches / dispatches via Riverpod
        ▼
Application State & Session Layer (core/providers/app_providers.dart, assessment_session_controller.dart, app/router.dart)
        │  calls pure-Dart engines & repositories
        ▼
Domain & M4 Analytics Engines (memory/attention/executive/visuospatial trial generators, feature_extractor.dart [descriptive_m2_v1],
                                analytics/{analysis_result_model,data_quality_validator,metric_eligibility_evaluator,performance_aggregator,
                                           domain_aggregator,longitudinal_analyzer,explanation_engine,analytics_service,analytics_l10n}.dart [analytics_m4_v1])
        │  reads (M4 read-only) / writes transactionally (M1–M3)
        ▼
Data & Persistence Layer (Drift schemaVersion = 3: app_database.dart, tables.dart, profile_repository.dart, assessment_repository.dart, analytics_repository.dart)
```

### Key Architectural Decisions (M1–M4)
1. **State & Session Lifecycle (`AssessmentSessionController`):** Enforces explicit states (`idle -> instructions -> activeTrial <-> paused -> completing -> completed`, plus terminal `abandoned`). Uses monotonic Dart `Stopwatch` timers excluding instructions, practice, and pause intervals; locks submissions per trial (`_trialLocked`) alongside SQLite `UNIQUE(session_id, trial_key)`.
2. **Crash & Restart Recovery:** `AssessmentSessions` persists `activity_code`, `activity_version`, `trial_seed`, `session_plan_json`, and `active_elapsed_ms`. Recovery computes unrecorded trials by filtering `plan.trials` against persisted `trialKey`s in `assessment_responses` and restarts an interrupted unsubmitted trial cleanly from its start.
3. **Pure-Dart Descriptive Analytics (`FeatureExtractor` & `ActivityMetricExtractor`):** `FeatureExtractor.extract` computes session-level metrics (`correctCount`, `incorrectCount`, `missedCount`, `validTimedResponseCount`, `accuracyPct`, `meanRtMs`, `medianRtMs`, population `rtStdMs`, `responseConsistencyIndex`) while `ActivityMetricExtractor` computes exploratory activity-specific JSON payloads (`meanPartialRecallPct`, `exploratorySwitchCostRtMs`, `meanPositionalMatchPct`, `meanFirstResponseLatencyMs`, `meanPartialPatternPct`, `meanJaccardPct`, `mirrorErrorCount`, `exploratoryDisparityDeltaMs`) without clinical thresholds or diagnostic labels. `FeatureExtractor.recomputeFromStored` supports exact offline recomputation from persisted rows.
4. **Multilingual & RTL Orientation (`en`, `ur`, `sd`):** Instructions and labels switch dynamically with RTL support (`ur`, `sd`), while numeric discrimination stimuli (`3 → 4`, `6 | 9`), spatial card/scan grids (`2×2`–`3×4`), E1 center shape figures, E2 sequencing tile grids, V1 pattern matrices, and V2 `PolyominoPainter` canvases wrap inside explicit `Directionality(textDirection: TextDirection.ltr)` so RTL UI mirroring never flips spatial geometry or sequence order. `AnalyticsL10n` wraps formatted numbers and signed deltas inside Unicode `LRI` (`\u2066`) / `PDI` (`\u2069`) isolates.
5. **M4 Read-Only Analytics & Explainability Engine (`analytics_m4_v1`):** Evaluates persisted telemetry cleanly on top of schema v3 without altering M1–M3 scoring (`descriptive_m2_v1`): validates session/plan/duration/RT integrity (`DataQualityValidator`), checks metric eligibility (`MetricEligibilityEvaluator`), preserves scheduled-vs-attempted denominators (`PerformanceAggregator`), separates non-blended domain coverage from blocked/latest chronological records (`DomainAggregator`), compares cohorts by `CanonicalConfigSignatureBuilder` base/strict hashes (`LongitudinalAnalyzer`), generates 12 rule-based non-diagnostic `ExplanationCategory` records (`ExplanationEngine`), and isolates wall-clock `generatedAtEpochMs` metadata from bit-exact `DeterministicProfileAnalysis.toCanonicalJson()` (`CanonicalJsonCodec`).
