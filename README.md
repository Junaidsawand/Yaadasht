# Yaadasht (یادداشت)

**An AI-Assisted, Multilingual, Offline-First Cognitive Screening Research Prototype**

> **Research Disclaimer:** Yaadasht is a university Computer Science Final Year Project (FYP) research prototype. It is **not** a medical diagnostic device and does **not** diagnose Alzheimer's disease, dementia, or any neurological condition. All screening activities and analytical summaries are designed solely for preliminary research exploration and longitudinal tracking.

---

## Project Overview

Yaadasht is designed primarily for older adults in Pakistan, supporting caregivers and researchers with accessible, offline-first cognitive screening activities across four domains:
1. **Memory** (*Active — Milestone 2*): Everyday Object Recall (`memory_object_recall`) & Visual Pair Association (`memory_pair_match`)
2. **Attention** (*Active — Milestone 2*): Selective Target Identification (`attention_target_scan`) & Rule-Based Symbol-Digit Check (`attention_rule_discrimination`)
3. **Executive Function** (*Active — Milestone 3*): Alternating Cue-Rule Check (`executive_cue_switch`) & Rule-Ordered Tile Sequencing (`executive_step_sequencing`)
4. **Visuospatial Function** (*Active — Milestone 3*): Grid Pattern Matrix Recall (`visuospatial_pattern_matrix`) & 2D Shape Turn & Match (`visuospatial_mental_rotation`)

### Current Milestone Status
- **Milestone 0 (Complete):** Repository structure, environment discovery, architecture & database planning, FastAPI health scaffold.
- **Milestone 1 (Complete):** Offline Flutter foundation (Riverpod, GoRouter, Material 3 healthcare theme), English/Urdu/Sindhi localization with RTL layout & bundled fonts, Drift SQLite profile CRUD & persistence.
- **Milestone 2 (Complete):** Shared offline assessment session engine (lifecycle state machine, monotonic `Stopwatch` timing, key-based crash recovery, idempotent completion), Schema v2 migration, Memory & Attention activities (with ungraded practice/comprehension checks), pure-Dart descriptive `FeatureExtractor`, and localized `en`/`ur`/`sd` completion summaries.
- **Milestone 3 (Complete):** Drift Schema v3 activation of `executive` and `visuospatial` domains, deterministic `ExecutiveTrialGenerator` & `VisuospatialTrialGenerator`, four new offline screening activities (`executive_cue_switch`, `executive_step_sequencing`, `visuospatial_pattern_matrix`, `visuospatial_mental_rotation`) integrated into `AssessmentSessionController`, exploratory domain metric extraction (`ActivityMetricExtractor` + `FeatureExtractor.recomputeFromStored`), compact `360×640` + `largeText` RTL/LTR accessibility verification, and Android debug APK build verification.
- **Milestone 4.2 (Frozen & Complete):** Integrated the offline M4.1 Analytics & Explainability Engine into the live UI and navigation (`HomeDashboardScreen` -> `HistoryScreen`), displaying domain coverage, session metrics, longitudinal comparisons, data-quality warnings, withheld-metric reasons, and localized `en`/`ur`/`sd` explanations (`0485431`).
- **Milestone 5.0 (Implemented & Verified):** Added the offline **Profile Analytics Dashboard** (`ProfileAnalyticsDashboardScreen` at `/analytics`, activated directly from `HomeDashboardScreen`), displaying active profile header, 4-tile assessment overview, 4-domain coverage summary, per-activity latest valid performance metrics (`withheld` & exploratory labels preserved), concise recent session activity linking into detailed `HistoryScreen`, and honest longitudinal progress/comparability summaries (`fl_chart` trend visualizations & PDF reports remain scoped to M5.1/M5.2; `68/68` Flutter tests passing, `0` analyzer issues, Android debug APK verified).

### Supported Languages
- **English** (`en`, LTR)
- **Urdu** (`ur`, RTL)
- **Sindhi** (`sd`, RTL)

## Documentation Index

- [Project Requirements](docs/PROJECT_REQUIREMENTS.md)
- [System Architecture](docs/SYSTEM_ARCHITECTURE.md)
- [Database Design](docs/DATABASE_DESIGN.md)
- [API Documentation](docs/API_DOCUMENTATION.md)
- [Testing Strategy](docs/TESTING_STRATEGY.md)
- [Research Methodology](docs/RESEARCH_METHODOLOGY.md)
- [Model Evaluation](docs/MODEL_EVALUATION.md)
- [Limitations](docs/LIMITATIONS.md)
- [Development Log](docs/DEVELOPMENT_LOG.md)

## Quick Start

### Mobile (Flutter)
```powershell
cd mobile
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter run -d chrome
```

### Backend (FastAPI — Optional Companion)
```powershell
cd backend
python -m pytest -v
uvicorn app.main:app --reload
```
