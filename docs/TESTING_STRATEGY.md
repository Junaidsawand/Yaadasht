# Testing Strategy — Yaadasht

**Status:** Milestone 4.2 Frozen & Automated Test Suite Passing (`68/68` Flutter tests; `0` analyzer issues)

## 1. Testing Pyramid

| Suite | File | Coverage |
|---|---|---|
| Feature Extraction Unit Tests | `test/analytics/feature_extractor_test.dart` | Population SD ($\sqrt{\frac{1}{k}\sum(rt_i-\mu)^2}$), even/odd median, zero & single timed response edge cases, M2 partial recall & M3 domain metrics (`switchCostRtMs` with `>=2` RT guard, `positionalMatchRatio`, Jaccard/partial overlap, `mirrorErrorCount`, angular disparity delta with `>=2` bin guard), exact `recomputeFromStored` reproducibility |
| M4 Data Quality & Signature Tests | `test/analytics/data_quality_validator_test.dart` | Wall-clock interruption `unknown` rule (never infers pause), active paused blocking, `totalDurationMs` vs `activeElapsedMs` mismatch withholding, missing-plan fallback + blocking empty records, duplicate/unknown `trialKey` blocking, fast `<100ms` & out-of-window RT warnings |
| M4 Performance Aggregation Tests | `test/analytics/performance_aggregator_test.dart` | `validCount >= 2 && meanRt > 0 && planVerified` consistency gating, Worked Examples A & B scheduled vs attempted & switch/repeat denominator reconstruction, malformed non-missed payload blocking, V2 `270° -> 90°` bin folding & 5-block exclusion |
| M4 Domain Aggregation Tests | `test/analytics/domain_aggregator_test.dart` | Non-blended domain coverage (`empty`, `partialCoverage`, `fullCoverage`), `isConstructValidated == false`, separation of `latestValidCompletedSessionByActivity` vs blocked/incomplete `latestChronologicalSessionStatusByActivity` |
| M4 Longitudinal & Signature Tests | `test/analytics/longitudinal_analyzer_test.dart` | All 8 live activity `CanonicalConfigSignatureBuilder` validations, E1 Template A/B shared base vs distinct strict hashes + counterbalance warning, E2 fixed-sequence invariance across shuffled positions, blocked intermediate session non-substitution & zero-trial exposure caveat guard |
| M4 Explainability & Claim Tests | `test/analytics/explanation_engine_test.dart` | All 12 `ExplanationCategory` outputs, closed 29-key ARB `templateKey` allowlist, extreme bounds, unresolved-placeholder guard, and regex audit verifying zero affirmative clinical/diagnostic claims across `en`, `ur`, and `sd` |
| M4 Reproducibility & Benchmark Tests | `test/analytics/analytics_reproducibility_test.dart` | Pure-Dart RFC 6234 SHA-256 NIST vectors, canonical `-0.0 -> 0.0` + recursive key sorting, Drift multi-profile isolation & bit-identical `toCanonicalJson()` across insertion orders and clocks, 100-session in-memory SQLite benchmark |
| M4 RTL Localization & Viewport Tests | `test/analytics/analytics_localization_test.dart` | All 29 `exp*` templates rendered inside `360×640` viewport with `1.3×` text scaling across `en`, `ur` (RTL), and `sd` (RTL + fallback delegates): verifies `0` `RenderFlex` overflows and `\u2066...\u2069` LRI/PDI isolation on signed negative numbers |
| Trial Generator Unit Tests | `test/assessments/trial_generators_test.dart`, `test/assessments/m3_trial_generators_test.dart` | Seed determinism across all 8 M2+M3 activities, `3/3/2` Memory Object Recall tiers, non-repeating `(object, slot)` bindings in Memory Pair Match, balanced quadrant placement in Attention Target Scan, `6 Match / 6 Different` balance in Attention Rule Discrimination, E1 12-trial Template A/B cue & stimulus balance (`1 baseline_first + 5 repeat + 6 switch`), E2 6-trial progression & distractor schedules, V1 `4000ms` study + non-collinear pattern constraints + deterministic fallback & bounded exhaustion error, V2 `{90,180,270}` counterbalancing + `3/3/3` option positions + `rotationInvariantKey` uniqueness rejection |
| Database & Migration Tests | `test/database/profile_repository_test.dart`, `test/database/assessment_repository_test.dart`, `test/database/m3_migration_test.dart` | Seeded `assessment_types`, Profile CRUD, FK cascade deletes, duplicate `(sessionId, trialKey)` rejection, key-based recovery, idempotent completion, abandoned session rejection, authentic `v1 -> v3` and `v2 -> v3` SQLite schema migrations preserving profiles & M2 history while activating `executive` & `visuospatial` |
| Memory Activity Widget Tests | `test/assessments/memory_activities_test.dart` | End-to-end Memory Object Recall (practice, partial selection, `timeout_before_confirm`, exact match, completion metrics) & Memory Pair Match (6 trials) |
| Attention & RTL Widget Tests | `test/assessments/attention_activities_test.dart` | End-to-end Attention Target Scan (10 trials, partial/timeout), Attention Rule Discrimination (2-item rule comprehension check + 12 trials), Urdu & Sindhi RTL rendering with explicit LTR grids/numeric rules |
| Executive Activity Widget Tests | `test/assessments/executive_activities_test.dart` | End-to-end Executive Cue Switch (2-step practice + 2-failure highlight hint + 12 trials + timeout + exploratory switch cost) & Executive Step Sequencing (practice retry, duplicate-tap ignore, silent distractor allowance, `timeout_partial_sequence`, positional match) |
| Visuospatial Activity Widget Tests | `test/assessments/visuospatial_activities_test.dart` | End-to-end Visuospatial Pattern Matrix (`2×2` 4s practice, 8 scored trials, `4000ms` study + `1000ms` retention, `timeout_before_confirm`) & Visuospatial Mental Rotation (practice retry, 9 scored trials, mirror vs structural error counts) |
| M3 Compact RTL & Accessibility Tests | `test/assessments/m3_rtl_accessibility_test.dart` | Compact `360×640` viewport with `largeTextEnabled: true` across `en`, `ur` (RTL), and `sd` (RTL): verifies 0 `RenderFlex` overflow errors, `>= 48×48 dp` interactive tap targets, RTL instruction shells, and explicit `Directionality.ltr` isolation on E2, V1, and V2 spatial stimuli |
| Lifecycle & Recovery Widget Tests | `test/assessments/session_lifecycle_recovery_test.dart` | Pause overlay stimulus hiding, crash mid-trial 3 restart recovery (`2 of 6 steps saved` -> `Step 3 of 6`, zero duplicate rows), and exit/abandon non-recoverability |
| Core App Shell Widget Tests | `test/widget_test.dart` | Onboarding, `en`/`ur`/`sd` switching & RTL, GoRouter navigation, profile validation/edit/restart persistence/delete confirmation |
| Backend Tests (Python) | `backend/tests/test_health.py` | `/api/v1/health` readiness check |

## 2. Running the Suite

```powershell
cd mobile
flutter analyze
flutter test
```
