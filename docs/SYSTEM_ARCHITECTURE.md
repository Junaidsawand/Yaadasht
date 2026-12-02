# System Architecture — Yaadasht

**Status:** Milestone 1 Implemented (December 2, 2026)

## 1. Architectural Style
Yaadasht uses an **Offline-First Local-Core Architecture** in Flutter paired with an **Optional Companion Research API** in Python/FastAPI:

- **Primary Runtime (On-Device Mobile App):** All UI, localization, state management, SQLite/Drift persistence, and upcoming assessment/analytics/PDF modules execute locally on-device with zero internet dependency.
- **Secondary Runtime (Optional Backend & Analytics Pipeline):** FastAPI + SQLAlchemy + Scikit-learn/Pandas/NumPy provide an optional companion API and Python research workspace.

## 2. Implemented Mobile Application Layers (`mobile/lib/`)

```text
Presentation Layer (app/theme.dart, features/* screens, shared/widgets/*, core/l10n/)
        │  watches / dispatches via Riverpod
        ▼
Application State Layer (core/providers/app_providers.dart, app/router.dart)
        │  calls repository / prefs
        ▼
Data & Persistence Layer (core/database/app_database.dart, tables.dart, profile_repository.dart)
```

### Implemented Key Decisions (Milestone 1)
1. **State Management (`flutter_riverpod`):** Manages `LocaleController`, `LargeTextController`, `OnboardingController`, `ActiveProfileIdController`, `profilesStreamProvider`, `activeProfileProvider`, and `sessionCountProvider`. Preferences (`locale_code`, `active_profile_id`, `onboarding_done`, `large_text`) persist across app restarts via `SharedPreferences`.
2. **Navigation (`go_router`):** Routes `/onboarding`, `/dashboard`, `/profiles`, `/profiles/new`, `/profiles/:id/edit`, `/assessments`, `/history`, `/reports`, and `/settings`, with initial location driven by persisted onboarding status and standard back-stack behavior.
3. **Localization (`en`, `ur`, `sd`):**
   - ARB resources in `mobile/lib/core/l10n/` (`app_en.arb`, `app_ur.arb`, `app_sd.arb`) compiled via `flutter gen-l10n` (`synthetic-package: false`).
   - Built-in Flutter Material/Cupertino/Widgets delegates handle `en` and `ur`.
   - Lightweight `SindhiMaterialFallbackDelegate`, `SindhiCupertinoFallbackDelegate`, and `SindhiWidgetsFallbackDelegate` in `locale_support.dart` delegate Sindhi (`sd`) Material/Cupertino strings to `ur` RTL defaults while keeping `Locale('sd')` active for `AppLocalizations` and wrapping `MaterialApp.router` with explicit `Directionality`.
   - Bundled offline fonts in `mobile/assets/fonts/` (`NotoNaskhArabic.ttf`, `NotoNastaliqUrdu.ttf`); `NotoNaskhArabic` is applied across RTL UI text (`height: 1.55`) for readability by older adults.
4. **Design System (`app/theme.dart`):** Material 3 calm healthcare palette (`#0F6B66` primary, `#F6F8F7` background), `56dp` minimum button heights, clear status pills separating active features from upcoming Milestone 2–5 features, and optional Large Text scaling (`1.12x`).
5. **Android Build Environment Note:** Gradle `8.10.2` failed under bundled Java `25.0.3`; Flutter was pointed to local JDK `21.0.12` via `flutter config --jdk-dir`, and `mobile/android/gradle.properties` was tuned to `-Xmx2G -XX:MaxMetaspaceSize=512m -Djava.net.preferIPv4Stack=true`.

## 3. Companion Backend & Analytics (`backend/`, `analytics/`)
- **FastAPI (`backend/app/`)**: Scaffolded with `GET /api/v1/health`.
- **Analytics (`analytics/`)**: Workspace reserved for Phase 4 dataset auditing and feature/ML evaluation.
