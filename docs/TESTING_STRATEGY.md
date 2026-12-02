# Testing Strategy — Yaadasht

**Status:** Milestone 1 Unit, Database, and Widget Tests Passing (December 2, 2026)

## 1. Testing Pyramid

| Layer | Framework | Scope | Status |
|---|---|---|---|
| Database & Repository Tests (Dart) | `flutter_test` + `NativeDatabase.memory()` | Schema init, seeded `assessment_types`, Profile CRUD, FK cascade deletes | **3/3 passing** (`test/database/profile_repository_test.dart`) |
| Widget, Localization & Navigation Tests (Dart) | `flutter_test` + `ProviderScope` overrides | Onboarding, `en`/`ur`/`sd` runtime switching & RTL, GoRouter navigation & back stack, empty states, form validation, profile create/edit/restart persistence/delete confirmation | **2/2 passing** (`test/widget_test.dart`) |
| Static Analysis (Dart) | `flutter analyze` | Type safety, lint rules, unused imports | **0 issues** |
| Backend Tests (Python) | `pytest` + `TestClient` | `/api/v1/health` readiness check | **1/1 passing** (`backend/tests/test_health.py`) |
| Android Device Verification | `flutter build apk --debug` + physical `Pixel 6a` | Gradle/APK build, RTL Sindhi/Urdu glyph shaping on device | Pending Android Gradle build completion |

## 2. Running the Suite

```powershell
cd mobile
flutter analyze
flutter test
```

```powershell
cd backend
python -m pytest -v
```
