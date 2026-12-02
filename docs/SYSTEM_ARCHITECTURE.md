# System Architecture — Yaadasht

**Status:** Initial Architecture & Scaffold (December 2, 2026)

## 1. Architectural Style
Yaadasht uses an **Offline-First Local-Core Architecture** in Flutter paired with an **Optional Companion Research API** in Python/FastAPI:

- **Primary Runtime (On-Device Mobile App):** All UI, localization, assessment engines, SQLite/Drift persistence, behavioral feature extraction, explainable rule-based analysis, `fl_chart` visualizations, and PDF generation run completely on the user's device with zero network dependency.
- **Secondary Runtime (Optional Backend & Analytics Pipeline):** FastAPI + SQLAlchemy + Scikit-learn/Pandas/NumPy provide an optional local/research server for receiving anonymized session exports and running reproducible Python statistical/ML experiments.

## 2. Mobile Application Layers (`mobile/lib/`)

```text
Presentation Layer (Screens, Widgets, Theme, l10n)
        │  watches / triggers
        ▼
Application State Layer (Riverpod Providers / Notifiers)
        │  calls
        ▼
Domain & Engine Layer (Assessment Engines, Feature Extractor, Explainable Analyzer, PDF Builder)
        │  reads / writes
        ▼
Data Layer (Drift ORM + SQLite DAOs + Local Preferences)
```

### Key Technical Decisions
1. **Flutter 3.29 + Material 3 + Riverpod + GoRouter:** Provides strong typing, reactive session state, and deterministic route guards (e.g., onboarding/language check before dashboard).
2. **Drift ORM over raw `sqflite`:** Compile-time checked SQL queries, reactive streams for history dashboards, and clean schema migrations.
3. **Custom Sindhi (`sd`) Localization Delegate:** Verified in Flutter 3.29.3 (`C:\flutter\packages\flutter_localizations\lib\src\l10n`) that `ur` is built in while `sd` is absent. Therefore, Yaadasht will implement custom `MaterialLocalizations` and `CupertinoLocalizations` delegates for `sd` backed by RTL `TextDirection.rtl` and bundled fonts.
4. **On-Device Analytics First:** Descriptive statistics (accuracy %, mean/median/SD reaction time, omission/commission counts, intra-session consistency, baseline delta) execute in pure Dart immediately after each session, requiring no Python server.

## 3. Companion Backend & Analytics (`backend/`, `analytics/`)
- **FastAPI (`backend/app/`)**: Currently scaffolded with `GET /api/v1/health`. Future endpoints will accept anonymized session feature payloads for research aggregation.
- **Analytics (`analytics/`)**: Isolated Python workspace for exploring genuinely sourced, publicly licensed cognitive/reaction-time reference datasets (if suitable data is verified) using Pandas, NumPy, and Scikit-learn.
