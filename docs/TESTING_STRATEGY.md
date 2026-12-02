# Testing Strategy — Yaadasht

**Status:** Milestone 2 Automated Test Suite Passing (December 2, 2026)

## 1. Testing Pyramid

| Suite | File | Coverage |
|---|---|---|
| Feature Extraction Unit Tests | `test/analytics/feature_extractor_test.dart` | Population SD ($\sqrt{\frac{1}{k}\sum(rt_i-\mu)^2}$), even/odd median, zero & single timed response edge cases, partial recall summary, separate counts |
| Trial Generator Unit Tests | `test/assessments/trial_generators_test.dart` | Seed determinism across all 4 activities, `3/3/2` Memory Object Recall tiers, non-repeating `(object, slot)` bindings in Memory Pair Match, balanced quadrant placement in Attention Target Scan, `6 Match / 6 Different` balance in Attention Rule Discrimination |
| Database & Migration Tests | `test/database/profile_repository_test.dart`, `test/database/assessment_repository_test.dart` | Seeded `assessment_types`, Profile CRUD, FK cascade deletes, duplicate `(sessionId, trialKey)` rejection, key-based recovery, idempotent completion, abandoned session rejection, authentic `v1 -> v2` SQLite schema migration |
| Memory Activity Widget Tests | `test/assessments/memory_activities_test.dart` | End-to-end Memory Object Recall (practice, partial selection, `timeout_before_confirm`, exact match, completion metrics) & Memory Pair Match (6 trials) |
| Attention & RTL Widget Tests | `test/assessments/attention_activities_test.dart` | End-to-end Attention Target Scan (10 trials, partial/timeout), Attention Rule Discrimination (2-item rule comprehension check + 12 trials), Urdu & Sindhi RTL rendering with explicit LTR grids/numeric rules |
| Lifecycle & Recovery Widget Tests | `test/assessments/session_lifecycle_recovery_test.dart` | Pause overlay stimulus hiding, crash mid-trial 3 restart recovery (`2 of 6 steps saved` -> `Step 3 of 6`, zero duplicate rows), and exit/abandon non-recoverability |
| Core App Shell Widget Tests | `test/widget_test.dart` | Onboarding, `en`/`ur`/`sd` switching & RTL, GoRouter navigation, profile validation/edit/restart persistence/delete confirmation |
| Backend Tests (Python) | `backend/tests/test_health.py` | `/api/v1/health` readiness check |

## 2. Running the Suite

```powershell
cd mobile
flutter analyze
flutter test
```
