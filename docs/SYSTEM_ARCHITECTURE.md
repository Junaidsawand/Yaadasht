# System Architecture — Yaadasht

**Status:** Milestone 2 Implemented (December 2, 2026)

## 1. Architectural Style
Yaadasht uses an **Offline-First Local-Core Architecture** in Flutter paired with an **Optional Companion Research API** in Python/FastAPI:

- **Primary Runtime (On-Device Mobile App):** All UI, localization, state management, SQLite/Drift persistence, deterministic trial generation, monotonic RT timing, feature extraction, and upcoming M3–M5 modules execute locally on-device with zero internet dependency.
- **Secondary Runtime (Optional Backend & Analytics Pipeline):** FastAPI + SQLAlchemy + Scikit-learn/Pandas/NumPy provide an optional companion API and Python research workspace.

## 2. Implemented Mobile Application Layers (`mobile/lib/`)

```text
Presentation Layer (app/theme.dart, onboarding, profile, dashboard, assessments/{shared,memory,attention}, settings)
        │  watches / dispatches via Riverpod
        ▼
Application State & Session Layer (core/providers/app_providers.dart, assessment_session_controller.dart, app/router.dart)
        │  calls pure-Dart engines & repositories
        ▼
Domain Engines (memory_trial_generator.dart, attention_trial_generator.dart, feature_extractor.dart)
        │  reads / writes transactionally
        ▼
Data & Persistence Layer (Drift schemaVersion = 2: app_database.dart, tables.dart, profile_repository.dart, assessment_repository.dart)
```

### Key Architectural Decisions (M1–M2)
1. **State & Session Lifecycle (`AssessmentSessionController`):** Enforces explicit states (`idle -> instructions -> activeTrial <-> paused -> completing -> completed`, plus terminal `abandoned`). Uses monotonic Dart `Stopwatch` timers excluding instructions, practice, and pause intervals; locks submissions per trial (`_trialLocked`) alongside SQLite `UNIQUE(session_id, trial_key)`.
2. **Crash & Restart Recovery:** `AssessmentSessions` persists `activity_code`, `activity_version`, `trial_seed`, `session_plan_json`, and `active_elapsed_ms`. Recovery computes unrecorded trials by filtering `plan.trials` against persisted `trialKey`s in `assessment_responses` and restarts an interrupted unsubmitted trial cleanly from its start.
3. **Pure-Dart Descriptive Analytics (`FeatureExtractor`):** Computes `correctCount`, `incorrectCount`, `missedCount`, `validTimedResponseCount`, `accuracyPct`, `meanRtMs`, `medianRtMs`, population `rtStdMs`, and `responseConsistencyIndex` (0–100) without clinical thresholds or diagnostic labels.
4. **Multilingual & RTL Orientation (`en`, `ur`, `sd`):** Instructions and labels switch dynamically with RTL support (`ur`, `sd`), while numeric discrimination stimuli (`3 → 4`, `6 | 9`) and spatial card/scan grids (`2×2`–`3×4`) wrap inside explicit `Directionality(textDirection: TextDirection.ltr)` to preserve spatial/numeric orientation.
