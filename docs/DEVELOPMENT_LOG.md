# Development Log — Yaadasht

## 2026-12-02 — Phase 1: Project Discovery & Foundation (Milestone 0)
- **Environment Audit:**
  - Verified Git `2.44.0`, Flutter `3.29.3` (stable), Dart `3.7.2`, Python `3.13.1`, Android Studio `2026.2.1`, and `Pixel_3` emulator.
  - Verified Flutter `flutter_localizations` includes `ur` (`Urdu`) but lacks built-in `sd` (`Sindhi`) delegates.
- **Scaffolding & Git Checkpoint (`f6382aa`):**
  - Initialized Git, `.gitignore`, `README.md`, 9 docs in `docs/`, `mobile/` Flutter scaffold, `backend/` FastAPI scaffold, and `analytics/` workspace; pushed to `origin/main` (`https://github.com/Junaidsawand/Yaadasht.git`).

## 2026-12-02 — Milestone 1: Application Foundation, Localization & Offline Database
- **Android Toolchain Diagnostics:**
  - Confirmed Gradle `8.10.2` failed under bundled OpenJDK `25.0.3` (`What went wrong: 25.0.3`).
  - Configured Flutter `--jdk-dir` to local JDK `21.0.12` (`redhat.java` JRE/JDK) and updated `mobile/android/gradle.properties` (`-Xmx2G -XX:MaxMetaspaceSize=512m -Djava.net.preferIPv4Stack=true`) to resolve IPv6 timeouts and fit 8–16 GB RAM.
  - Detected connected `Pixel 6a` (`19301FDEE003AS`, Android 16 / API 36). Gradle `:gradle:jar` compiled under JDK 21, while `:app` Gradle configuration stalled/timed out in the terminal window; mobile development continued unblocked and verified via `flutter analyze` and `flutter test`.
- **Implemented Mobile Architecture (`mobile/lib/`):**
  - Added `flutter_riverpod`, `go_router`, `drift`, `sqlite3_flutter_libs`, `path_provider`, `path`, `shared_preferences`, `uuid`, `intl`, `flutter_localizations`, `drift_dev`, `build_runner`.
  - Bundled `NotoNaskhArabic.ttf` and `NotoNastaliqUrdu.ttf` in `mobile/assets/fonts/`.
  - Implemented `en`, `ur`, and `sd` ARB translations (`app_en.arb`, `app_ur.arb`, `app_sd.arb`), `locale_support.dart` RTL fallback delegates for `sd`, and zero hardcoded UI strings.
  - Implemented Drift database (`tables.dart`, `app_database.dart`, `app_database.g.dart`, `profile_repository.dart`) with 6 normalized tables, foreign keys (`PRAGMA foreign_keys = ON`), indexes, seeded `assessment_types`, and full Profile CRUD + active profile persistence.
  - Implemented calm healthcare Material 3 design system (`app/theme.dart`), GoRouter routes (`app/router.dart`), Onboarding, Home Dashboard (with honest Upcoming Milestone 2–5 badges), Profile List & Form, Assessment Categories preview, History placeholder, Reports placeholder, and Settings.
- **Verification:**
  - `flutter analyze`: `No issues found!`
  - `flutter test`: `5/5` passed (`3` Drift DB tests + `2` widget/navigation/l10n/persistence tests).
