# Database Design — Yaadasht

**Status:** Milestone 1 Implemented in Drift ORM (`mobile/lib/core/database/`)

## 1. Design Principles
- **Offline-first SQLite** managed via **Drift (`^2.26.0`)** in `mobile/lib/core/database/app_database.dart` (`yaadasht.sqlite`).
- **Referential Integrity:** `PRAGMA foreign_keys = ON` enforced in `MigrationStrategy.beforeOpen`.
- **Migrations:** `schemaVersion => 1`; `onCreate` creates all 6 tables, indexes, and seeds the 4 `assessment_types` (`memory`, `attention`, `executive`, `visuospatial` with `isActive = false`).
- **Data Minimization:** Stores display name/alias, role, optional age bracket, preferred locale, and large-text flag—no CNIC, phone, address, or medical diagnosis fields.

## 2. Implemented Entity-Relationship Overview (Milestone 1)

```text
user_profiles (1) ────────< (N) assessment_sessions (N) >──────── (1) assessment_types
                                   │            │
                                   │            └────< (N) assessment_responses
                                   │
                                   └──── (1) performance_features ─── (1) analysis_results
```

*(Note: `assessment_questions` and `reports` tables from the early master plan are deferred to Milestones 2–5 as modules are implemented.)*

## 3. Implemented Table Specifications (`tables.dart`)

### 3.1 `user_profiles` (`UserProfiles` / `UserProfileRecord`)
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | TEXT | PK | UUIDv4 |
| `display_name` | TEXT | NOT NULL, length 2..40 | Display name or alias |
| `role` | TEXT | NOT NULL, DEFAULT `'older_adult'` | `'older_adult'`, `'caregiver'`, `'researcher'` |
| `age_bracket` | TEXT | NULLABLE | `'under_60'`, `'60_69'`, `'70_79'`, `'80_plus'` |
| `preferred_locale` | TEXT | NOT NULL, DEFAULT `'en'` | `'en'`, `'ur'`, `'sd'` |
| `large_text_enabled` | INTEGER (BOOL) | NOT NULL, DEFAULT `1` | Accessibility text scale preference |
| `created_at` | INTEGER | NOT NULL | Unix epoch ms |
| `updated_at` | INTEGER | NOT NULL | Unix epoch ms (indexed: `idx_user_profiles_updated`) |

### 3.2 `assessment_types` (`AssessmentTypes` / `AssessmentTypeRecord`)
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | TEXT | PK | `'memory'`, `'attention'`, `'executive'`, `'visuospatial'` |
| `domain_code` | TEXT | UNIQUE NOT NULL | Canonical domain code |
| `version` | INTEGER | NOT NULL, DEFAULT `1` | Protocol version |
| `default_trial_count` | INTEGER | NOT NULL | Planned trial count (8, 12, 6, 8) |
| `is_active` | INTEGER (BOOL) | NOT NULL, DEFAULT `0` | Currently `false` until Milestones 2–3 |
| `created_at` | INTEGER | NOT NULL | Unix epoch ms |

### 3.3 `assessment_sessions` (`AssessmentSessions` / `AssessmentSessionRecord`)
- `id` (PK), `profile_id` (FK -> `user_profiles.id`, `ON DELETE CASCADE`), `assessment_type_id` (FK -> `assessment_types.id`, `ON DELETE RESTRICT`), `locale_used`, `assisted_by_caregiver`, `status`, `started_at`, `completed_at` (nullable), `total_duration_ms` (nullable).
- Index: `idx_sessions_profile_started(profile_id, started_at)`.

### 3.4 `assessment_responses` (`AssessmentResponses` / `AssessmentResponseRecord`)
- `id` (PK), `session_id` (FK -> `assessment_sessions.id`, `ON DELETE CASCADE`), `trial_key`, `sequence_order`, `attempt_number`, `is_correct`, `is_missed`, `response_time_ms`, `response_payload_json` (nullable), `responded_at`.
- Index: `idx_responses_session(session_id)`.

### 3.5 `performance_features` (`PerformanceFeatures` / `PerformanceFeatureRecord`)
- `id` (PK), `session_id` (UNIQUE FK -> `assessment_sessions.id`, `ON DELETE CASCADE`), `correct_count`, `incorrect_count`, `missed_count`, `accuracy_pct`, `mean_rt_ms`, `median_rt_ms`, `rt_std_ms`, `completion_time_ms`, `consistency_score`, `computed_at`.
- Index: `idx_features_session(session_id)`.

### 3.6 `analysis_results` (`AnalysisResults` / `AnalysisResultRecord`)
- `id` (PK), `session_id` (UNIQUE FK -> `assessment_sessions.id`, `ON DELETE CASCADE`), `feature_id` (FK -> `performance_features.id`, `ON DELETE CASCADE`), `summary_band`, `baseline_delta_accuracy` (nullable), `baseline_delta_rt_ms` (nullable), `explanation_json`, `engine_version`, `created_at`.
- Index: `idx_analysis_session(session_id)`.

## 4. Implemented Repository (`profile_repository.dart`)
- **Milestone 1 Active CRUD:** `watchProfiles`, `getAllProfiles`, `getProfileById`, `createProfile`, `updateProfile`, `deleteProfile`, `getAssessmentTypes`, and read-only `countSessionsForProfile`.
- Session/response/feature/analysis write methods will be added in Milestones 2–4 alongside the assessment modules.
