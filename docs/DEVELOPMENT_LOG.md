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
