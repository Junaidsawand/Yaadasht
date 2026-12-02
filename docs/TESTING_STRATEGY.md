# Testing Strategy — Yaadasht

**Status:** Initial Strategy & Harness Setup (December 2, 2026)

## 1. Testing Pyramid

| Layer | Framework | Scope | Verification Gate |
|---|---|---|---|
| Unit Tests (Dart) | `flutter_test` | Scoring logic, feature extraction (accuracy, RT mean/median/SD, deltas), rule-based explanations, localization lookup | Required before every milestone commit |
| Database Tests (Dart) | `flutter_test` + Drift in-memory `NativeDatabase.memory()` | Schema creation, FK constraints, CRUD DAOs, session aggregation queries | Milestone 1+ |
| Widget & Accessibility Tests (Dart) | `flutter_test` | RTL layout rendering (`ur`, `sd`), minimum touch-target sizes, loading/empty/error states | Milestone 1–5 |
| Integration Tests (Flutter) | `integration_test` / Android Emulator | End-to-end offline screening session -> DB save -> results -> PDF export | Milestone 5 |
| Backend & Analytics Tests (Python) | `pytest`, `httpx` | FastAPI endpoints, Pydantic validation, feature engineering & ML split integrity (no data leakage) | Every backend/analytics change |

## 2. Current Automated Checks
- `mobile/test/widget_test.dart` (default Flutter smoke test — will be updated alongside Milestone 1 app shell).
- `backend/tests/test_health.py` (FastAPI `/api/v1/health` test).
