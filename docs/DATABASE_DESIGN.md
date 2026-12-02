# Database Design — Yaadasht

**Status:** Schema Designed (Planned for Implementation in Milestone 1 via Drift ORM)

## 1. Design Principles
- **Offline-first SQLite** managed through **Drift ORM** on the mobile device.
- **Normalized relational schema** with explicit primary keys (`INTEGER` or `TEXT` UUIDv4), foreign keys with `ON DELETE CASCADE` / `RESTRICT`, `created_at` / `updated_at` ISO-8601/epoch timestamps, and indexes on query paths.
- **Data Minimization:** Stores display alias, age bracket (not exact DOB/CNIC), preferred locale, and role (`older_adult`, `caregiver`, `researcher`).

## 2. Entity-Relationship Overview

```text
users (1) ──────────────< (N) assessment_sessions (N) >────────────── (1) assessment_types
                                 │        │        │
                                 │        │        └──────< (N) reports
                                 │        │
                                 │        └───────────────< (1) performance_features ─── (1) analysis_results
                                 │
assessment_questions (1) ────────┴────────< (N) assessment_responses
```

## 3. Table Specifications

### 3.1 `users`
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | TEXT | PK | UUIDv4 |
| `display_name` | TEXT | NOT NULL | User-chosen alias or first name |
| `role` | TEXT | NOT NULL, CHECK IN ('older_adult','caregiver','researcher') | Target user category |
| `age_bracket` | TEXT | NULLABLE | e.g. '60-69', '70-79', '80+' |
| `preferred_locale` | TEXT | NOT NULL DEFAULT 'ur' | 'en', 'ur', or 'sd' |
| `large_text_enabled` | INTEGER | NOT NULL DEFAULT 1 | Boolean (0/1) accessibility flag |
| `created_at` | INTEGER | NOT NULL | Unix epoch ms |
| `updated_at` | INTEGER | NOT NULL | Unix epoch ms |

### 3.2 `assessment_types`
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | TEXT | PK | 'memory', 'attention', 'executive', 'visuospatial' |
| `domain_code` | TEXT | UNIQUE NOT NULL | Canonical domain identifier |
| `version` | INTEGER | NOT NULL DEFAULT 1 | Protocol/task version for consistency |
| `default_trial_count` | INTEGER | NOT NULL | Standard number of items/trials |
| `is_active` | INTEGER | NOT NULL DEFAULT 1 | Boolean (0/1) |

### 3.3 `assessment_sessions`
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | TEXT | PK | UUIDv4 |
| `user_id` | TEXT | FK -> `users.id` ON DELETE CASCADE, NOT NULL | Subject profile |
| `assessment_type_id` | TEXT | FK -> `assessment_types.id`, NOT NULL | Domain assessed |
| `locale_used` | TEXT | NOT NULL | Language during session ('en','ur','sd') |
| `assisted_by_caregiver` | INTEGER | NOT NULL DEFAULT 0 | Whether caregiver assisted |
| `status` | TEXT | NOT NULL, CHECK IN ('in_progress','completed','abandoned') | Session lifecycle |
| `started_at` | INTEGER | NOT NULL | Unix epoch ms |
| `completed_at` | INTEGER | NULLABLE | Unix epoch ms |
| `total_duration_ms` | INTEGER | NULLABLE | Active completion duration |

### 3.4 `assessment_questions`
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | TEXT | PK | Deterministic stimulus/trial ID (e.g. `mem_v1_t01`) |
| `assessment_type_id` | TEXT | FK -> `assessment_types.id`, NOT NULL | Domain |
| `sequence_order` | INTEGER | NOT NULL | Trial order |
| `difficulty_level` | INTEGER | NOT NULL DEFAULT 1 | Consistent difficulty tag |
| `prompt_key` | TEXT | NOT NULL | Localization key (no hardcoded strings) |
| `stimulus_payload_json` | TEXT | NOT NULL | Structured stimulus config |

### 3.5 `assessment_responses`
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | TEXT | PK | UUIDv4 |
| `session_id` | TEXT | FK -> `assessment_sessions.id` ON DELETE CASCADE, NOT NULL | Parent session |
| `question_id` | TEXT | FK -> `assessment_questions.id`, NOT NULL | Trial/question |
| `attempt_number` | INTEGER | NOT NULL DEFAULT 1 | Attempt counter |
| `is_correct` | INTEGER | NOT NULL | 1 = correct, 0 = incorrect |
| `is_missed` | INTEGER | NOT NULL DEFAULT 0 | 1 = timeout / omission |
| `response_time_ms` | INTEGER | NOT NULL CHECK (`response_time_ms >= 0`) | Reaction/response time |
| `response_payload_json` | TEXT | NULLABLE | User selection/order detail |
| `responded_at` | INTEGER | NOT NULL | Unix epoch ms |

### 3.6 `performance_features`
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | TEXT | PK | UUIDv4 |
| `session_id` | TEXT | UNIQUE FK -> `assessment_sessions.id` ON DELETE CASCADE, NOT NULL | 1-to-1 with completed session |
| `correct_count` | INTEGER | NOT NULL | Total correct responses |
| `incorrect_count` | INTEGER | NOT NULL | Total commission errors |
| `missed_count` | INTEGER | NOT NULL | Total omission errors |
| `accuracy_pct` | REAL | NOT NULL CHECK (`accuracy_pct >= 0 AND accuracy_pct <= 100`) | `(correct / total) * 100` |
| `mean_rt_ms` | REAL | NOT NULL | Mean response time |
| `median_rt_ms` | REAL | NOT NULL | Median response time |
| `rt_std_ms` | REAL | NOT NULL | Intra-session RT variability (consistency) |
| `completion_time_ms` | INTEGER | NOT NULL | Total session active time |
| `consistency_score` | REAL | NOT NULL | Normalized consistency metric (0–100) |
| `computed_at` | INTEGER | NOT NULL | Unix epoch ms |

### 3.7 `analysis_results`
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | TEXT | PK | UUIDv4 |
| `session_id` | TEXT | UNIQUE FK -> `assessment_sessions.id` ON DELETE CASCADE, NOT NULL | 1-to-1 with session |
| `feature_id` | TEXT | FK -> `performance_features.id` ON DELETE CASCADE, NOT NULL | Source feature vector |
| `summary_band` | TEXT | NOT NULL | Descriptive research band (e.g. 'consistent_with_baseline', 'needs_follow_up_observation') |
| `baseline_delta_accuracy` | REAL | NULLABLE | Change vs user's prior sessions |
| `baseline_delta_rt_ms` | REAL | NULLABLE | RT change vs prior sessions |
| `explanation_json` | TEXT | NOT NULL | Machine-readable & localizable explanation factors |
| `engine_version` | TEXT | NOT NULL | e.g. `rule_v1.0` |
| `created_at` | INTEGER | NOT NULL | Unix epoch ms |

### 3.8 `reports`
| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | TEXT | PK | UUIDv4 |
| `user_id` | TEXT | FK -> `users.id` ON DELETE CASCADE, NOT NULL | Subject |
| `session_id` | TEXT | FK -> `assessment_sessions.id` ON DELETE SET NULL, NULLABLE | Specific session or multi-session summary |
| `locale` | TEXT | NOT NULL | Report language ('en','ur','sd') |
| `file_path` | TEXT | NOT NULL | Local app-sandbox PDF path |
| `generated_at` | INTEGER | NOT NULL | Unix epoch ms |

## 4. Recommended Indexes
- `idx_sessions_user_completed` on `assessment_sessions(user_id, completed_at DESC)`
- `idx_responses_session` on `assessment_responses(session_id)`
- `idx_features_session` on `performance_features(session_id)`
- `idx_reports_user` on `reports(user_id, generated_at DESC)`
