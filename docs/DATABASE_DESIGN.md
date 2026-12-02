# Database Design — Yaadasht

**Status:** Milestone 3 Implemented in Drift ORM (`schemaVersion = 3`, `mobile/lib/core/database/`)

## 1. Design Principles
- **Offline-first SQLite** managed via **Drift (`^2.26.0`)** in `mobile/lib/core/database/app_database.dart` (`yaadasht.sqlite`).
- **Referential Integrity:** `PRAGMA foreign_keys = ON` enforced in `MigrationStrategy.beforeOpen`.
- **Migrations (`v1 -> v2 -> v3`):**
  - `v1 -> v2`: Preserves all existing `user_profiles`, adds M2 session recovery columns (`activity_code`, `activity_version`, `trial_seed`, `session_plan_json`, `active_elapsed_ms`), adds `uq_responses_session_trial`, adds `valid_timed_response_count`, renames `consistency_score` to `response_consistency_index`, and activates `memory` and `attention` in `assessment_types`.
  - `v2 -> v3`: Activates `executive` and `visuospatial` in `assessment_types` (`UPDATE assessment_types SET is_active = 1 WHERE id IN ('executive', 'visuospatial')`) while preserving all existing profiles, M2 sessions, responses, features, and analysis results. Fresh `onCreate` at v3 seeds all four domains active (`isActive: true`).

## 2. Implemented Entity-Relationship Overview

```text
user_profiles (1) ────────< (N) assessment_sessions (N) >──────── (1) assessment_types
                                   │            │
                                   │            └────< (N) assessment_responses
                                   │
                                   └──── (1) performance_features ─── (1) analysis_results
```

## 3. Table Specifications (`tables.dart`)

### 3.1 `user_profiles` (`UserProfiles` / `UserProfileRecord`)
- `id` (TEXT PK), `display_name` (TEXT 2..40), `role`, `age_bracket` (nullable), `preferred_locale`, `large_text_enabled`, `created_at`, `updated_at`.

### 3.2 `assessment_types` (`AssessmentTypes` / `AssessmentTypeRecord`)
- `id` (TEXT PK: `'memory'`, `'attention'`, `'executive'`, `'visuospatial'`), `domain_code` (UNIQUE), `version`, `default_trial_count`, `is_active` (`true` for all four domains in v3: `memory`, `attention`, `executive`, `visuospatial`), `created_at`.

### 3.3 `assessment_sessions` (`AssessmentSessions` / `AssessmentSessionRecord`)
- `id` (TEXT PK), `profile_id` (FK -> `user_profiles.id` CASCADE), `assessment_type_id` (FK -> `assessment_types.id` RESTRICT), `activity_code` (TEXT DEFAULT `'default'`), `activity_version` (INT DEFAULT `1`), `trial_seed` (INT DEFAULT `0`), `session_plan_json` (TEXT NULL), `active_elapsed_ms` (INT DEFAULT `0`), `locale_used`, `assisted_by_caregiver`, `status` (`'in_progress'`, `'paused'`, `'completed'`, `'abandoned'`), `started_at`, `completed_at` (NULL), `total_duration_ms` (NULL).
- Index: `idx_sessions_profile_started(profile_id, started_at)`.

### 3.4 `assessment_responses` (`AssessmentResponses` / `AssessmentResponseRecord`)
- `id` (TEXT PK), `session_id` (FK -> `assessment_sessions.id` CASCADE), `trial_key`, `sequence_order`, `attempt_number`, `is_correct`, `is_missed`, `response_time_ms`, `response_payload_json`, `responded_at`.
- Indexes: `idx_responses_session(session_id)`, `uq_responses_session_trial(session_id, trial_key)` (`UNIQUE`).

### 3.5 `performance_features` (`PerformanceFeatures` / `PerformanceFeatureRecord`)
- `id` (TEXT PK), `session_id` (UNIQUE FK -> `assessment_sessions.id` CASCADE), `correct_count`, `incorrect_count`, `missed_count`, `valid_timed_response_count`, `accuracy_pct`, `mean_rt_ms`, `median_rt_ms`, `rt_std_ms` (population SD), `completion_time_ms`, `response_consistency_index`, `computed_at`.

### 3.6 `analysis_results` (`AnalysisResults` / `AnalysisResultRecord`)
- `id` (TEXT PK), `session_id` (UNIQUE FK -> `assessment_sessions.id` CASCADE), `feature_id` (FK -> `performance_features.id` CASCADE), `summary_band`, `baseline_delta_accuracy` (nullable, reserved), `baseline_delta_rt_ms` (nullable, reserved), `explanation_json`, `engine_version` (`'descriptive_m2_v1'`), `created_at`.
- **Milestone 4 Read-Only Reuse:** M4 retains `schemaVersion = 3` untouched without database migration or mutating M1–M3 `performance_features` / `analysis_results` rows; `AnalyticsRepository` reads `assessment_sessions`, `assessment_responses`, `performance_features`, and `analysis_results` strictly scoped by `profile_id` and computes longitudinal deltas, domain summaries, and structured explanations in memory via `analytics_m4_v1`.

## 4. Implemented Repositories
- `ProfileRepository` (`profile_repository.dart`): Profile CRUD & session counting.
- `AssessmentRepository` (`assessment_repository.dart`): Session creation, key-based recovery (`getRecoverableSession`), transactional `recordTrialResponse`, pause/abandon transitions, and idempotent `completeSession`.
- `AnalyticsRepository` (`mobile/lib/features/analytics/analytics_repository.dart`): Read-only profile-isolated telemetry loader (`loadProfileTelemetry`) ordered chronologically (`started_at`, `id`) with deterministic response sorting (`sequence_order`, `responded_at`, `id`).
