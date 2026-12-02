# Development Log — Yaadasht

## 2026-12-02 — Phase 1: Project Discovery & Foundation (Milestone 0)
- Audited environment, created repository structure, documentation baseline, Flutter + FastAPI scaffolding, and pushed commit `f6382aa` to `https://github.com/Junaidsawand/Yaadasht.git`.

## 2026-12-02 — Milestone 1: Application Foundation, Localization & Offline Database
- Implemented Drift SQLite schema v1 (`user_profiles`, `assessment_types`, `assessment_sessions`, `assessment_responses`, `performance_features`, `analysis_results`), English/Urdu/Sindhi ARB localizations with RTL fallback delegates and bundled `NotoNaskhArabic.ttf` / `NotoNastaliqUrdu.ttf`, Riverpod state, GoRouter routes, Profile CRUD, Dashboard, and Settings.
- Verified `flutter analyze` (`0 issues`) and `flutter test` (`5/5` passed); committed & pushed (`98c725a`, `561e25d`).
- Diagnosed Android build blocker (`task-371`): VS Code `redhat.java` JRE lacked `jlink.exe` for AGP `8.7.0`'s `JdkImageTransform`. Installed portable Temurin JDK `21.0.13.1+2` (with `jlink.exe`) and updated `flutter config --jdk-dir`; noted plugin NDK `27.0.12077973` requirement.

## 2026-12-02 — Milestone 2: Shared Assessment Engine, Memory & Attention Modules
- Created & revised `m2_technical_design.md` before coding.
- Implemented Drift `schemaVersion = 2` (`onUpgrade` migration from v1 preserving profiles, adding `activity_code`, `activity_version`, `trial_seed`, `session_plan_json`, `active_elapsed_ms`, `uq_responses_session_trial`, `valid_timed_response_count`, renaming `consistency_score` -> `response_consistency_index`, and activating `memory`/`attention`).
- Implemented `AssessmentRepository`, `FeatureExtractor` (descriptive accuracy, mean/median/population-SD RT, `responseConsistencyIndex`), deterministic `MemoryTrialGenerator` and `AttentionTrialGenerator`.
- Implemented `AssessmentSessionController`, `AssessmentShell` (pause/resume overlay, lifecycle auto-pause, abandon confirmation), `AssessmentInstructionsScreen` (ungraded practice & 2-step rule comprehension check), `AssessmentCompletionScreen`, and 4 original activities (`memory_object_recall`, `memory_pair_match`, `attention_target_scan`, `attention_rule_discrimination`) with full `en`/`ur`/`sd` localization and explicit LTR orientation for grids and numeric rules.
- Verified `flutter analyze` (`0 issues`) and full `flutter test` suite.

## 2026-12-03 — Milestone 3: Executive Function & Visuospatial Modules
- Created and finalized `docs/m3_technical_design.md` (`v3.0`) specifying `executive_cue_switch` (`v1`), `executive_step_sequencing` (`v1`), `visuospatial_pattern_matrix` (`v1`), and `visuospatial_mental_rotation` (`v1`), trial randomization guards, and non-diagnostic exploratory scoring contracts.
- Upgraded Drift schema to `schemaVersion = 3` (`v2 -> v3` migration activating `executive` and `visuospatial` while preserving existing profiles/sessions; fresh `onCreate` seeds all 4 domains active).
- Implemented deterministic `ExecutiveTrialGenerator` and `VisuospatialTrialGenerator` (including E1 Template A/B stimulus counterbalancing, E2 rule-ordered numeral/dot schedules with silent distractors, V1 constant `4000ms` study + non-collinear pattern constraints + verified fallback/failure bounds, and V2 3-choice polyomino rotation uniqueness checking).
- Refactored `FeatureExtractor` into common session extraction, `ActivityMetricExtractor`, and `recomputeFromStored`, adding E1 exploratory switch cost (`>=2` RT guard), E2 positional match & first-response latency, V1 partial/Jaccard overlap, and V2 mirror errors & `90°` vs `180°` disparity delta (`>=2` bin guard).
- Built and wired all 4 M3 UI views, ungraded practice steps (including E1 2-failure guided highlight hint), unlocked category cards, completion exploratory metrics, and `en`/`ur`/`sd` localizations with explicit `Directionality.ltr` isolation for spatial stimuli; fixed `360×640` large-text `RenderFlex` wrapping overflows in `ExecutiveCueSwitchView` and `AssessmentCompletionScreen`.
- Verified `flutter analyze` (`0 issues`), `flutter test` (`40/40` passed), and `flutter build apk --debug` (`app-debug.apk`).

## 2026-12-03 — Milestone 4.0: Analytics & Explainability Engine
- Authored and finalized `docs/m4_technical_design.md` (`v3.1`) after multi-round independent review and reconciled `FR-08` (`Active (M4)`) / `FR-09` (`Planned (M5)`) in `docs/PROJECT_REQUIREMENTS.md`.
- Implemented the pure-Dart offline Analytics & Explainability Engine in `mobile/lib/features/analytics/` (`analytics_m4_v1`, read-only over Drift `schemaVersion = 3` while preserving M1–M3 `descriptive_m2_v1`): `analysis_result_model.dart` (with pure-Dart RFC 6234 SHA-256 `CanonicalJsonCodec`), `analytics_repository.dart`, `data_quality_validator.dart` (including `CanonicalConfigSignatureBuilder`), `metric_eligibility_evaluator.dart`, `performance_aggregator.dart`, `domain_aggregator.dart`, `longitudinal_analyzer.dart`, `explanation_engine.dart`, `analytics_service.dart`, and `analytics_l10n.dart`.
- Added 29+ localized `exp*`/`metric*`/`dir*` ARB keys across `app_en.arb`, `app_ur.arb`, and `app_sd.arb`, updated `historyEmptyBody` to Milestone 5, regenerated `app_localizations*.dart`, and wired `analyticsRepositoryProvider`, `analyticsServiceProvider`, and `profileAnalysisProvider` in `app_providers.dart`.
- Added 7 new M4 automated test suites (`data_quality_validator_test.dart`, `performance_aggregator_test.dart`, `domain_aggregator_test.dart`, `longitudinal_analyzer_test.dart`, `explanation_engine_test.dart`, `analytics_reproducibility_test.dart`, `analytics_localization_test.dart`); verified `flutter analyze` (`0 issues`) and full `flutter test` (`60/60` passed).

## 2026-12-03 — Milestone 4.1: Post-Audit Corrective Release
- Resolved all Priority 0, Priority 1, and Minor findings from the M4.0 Independent Verification Audit:
  - Enforced per-activity required payload schema/type validation (`DataQualityValidator._isValidActivityPayload`) distinguishing valid partial timeouts from `{}` / wrong types, and aligned explicit-timeout malformed payload withholding across M1, A1, E2, V1, and V2 (`PerformanceAggregator`).
  - Added deterministic session sorting `(startedAt, completedAt ?? -1, id)` at the start of `AnalyticsService.analyzeSnapshot` and aligned SQL ordering in `AnalyticsRepository`.
  - Hardened `CanonicalJsonCodec` with explicit `CanonicalSerializationException` on `NaN`/`Infinity` and non-`String` map keys, `MetricObservation` non-finite withholding (`ELIG_NON_FINITE_VALUE`), and cross-runtime Dart VM/JS integer-valued double serialization.
  - Surfaced `priorAssistedWithRecordedTrialsCount` in localized `expRepeatedExposureAssistedCaveat` (`en`/`ur`/`sd`), emitted explicit `CMP_NO_PRIOR_COMPARABLE_SESSION` (`baselineSessionId: null`) for single-session cohorts, added `skippedIncompleteAttemptCount`, fixed empty-plan `planVerified`, propagated RT quality warnings, aligned `DQ_NEGATIVE_DURATION` blocking state, and preserved observed V2 disparity shortfall counts.
- Verified `flutter analyze` (`0 issues`), full `flutter test` (`65/65` passed), and `flutter build apk --debug` (`app-debug.apk`).

## 2026-12-03 — Milestone 4.2: Final UI Integration & M4 Freeze
- Integrated M4.1 offline analytics (`profileAnalysisProvider`) into `HistoryScreen` (`mobile/lib/features/history/history_screen.dart`), updated `HomeDashboardScreen` History navigation card to `Active`, added `profileAnalysisProvider` invalidations on session completion and discard/abandonment (`AssessmentSessionController`, `AssessmentCategoriesScreen`), and added localized `en`/`ur`/`sd` UI section labels via `flutter gen-l10n`.
- Handled loading, error/retry, no-profile, zero-completed-session, incomplete/blocked session, longitudinal baseline, data-quality warning, withheld-metric, and caregiver-assisted caveat states without inventing clinical thresholds or M5 charts.
- Added `mobile/test/analytics/history_integration_test.dart` covering full Dashboard -> History navigation across `en`, `ur` (RTL), and `sd` (RTL) at `360×640` with `largeTextEnabled: true`; verified `flutter analyze` (`0` issues), `flutter test` (`68/68` passed), and `flutter build apk --debug`.

## 2026-12-03 — Milestone 5.0: Profile Analytics Dashboard
- Implemented `ProfileAnalyticsDashboardScreen` (`mobile/lib/features/analytics/analytics_dashboard_screen.dart`) registered at `/analytics` (`router.dart`) and activated directly on `HomeDashboardScreen` without altering Drift `schemaVersion = 3`, `descriptive_m2_v1`, or `analytics_m4_v1`.
- Extracted shared metric/timestamp formatting helpers (`formatSessionTimestamp`, `formatMetricObservation`, `activityHighlightMetrics`) into `AnalyticsL10n` reused cleanly by both `HistoryScreen` and `ProfileAnalyticsDashboardScreen`.
- Integrated all required sections (Profile Header, Assessment Overview, Cognitive Domain Overview, Activity Performance Overview, Recent Assessment Activity linking to `/history`, longitudinal Progress & Comparability overview, and `ResearchDisclaimerBanner`) plus all 7 states (`loading`, `no profile`, `no completed assessments`, `insufficient data`, `partial availability`, `warnings`, `error`) localized across `en`, `ur`, and `sd`.
- Extended `mobile/test/analytics/history_integration_test.dart` to verify Dashboard -> Profile Analytics Dashboard -> History flow across `en`, `ur` (RTL), and `sd` (RTL) at `360×640` with `largeTextEnabled: true`; verified `flutter analyze` (`0` issues), `flutter test` (`68/68` passed), and `flutter build apk --debug`.
