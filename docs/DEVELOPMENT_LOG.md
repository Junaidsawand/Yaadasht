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
