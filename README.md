# Yaadasht (یادداشت)

**An AI-Assisted, Multilingual, Offline-First Cognitive Screening Research Prototype**

> **Research Disclaimer:** Yaadasht is a university Computer Science Final Year Project (FYP) research prototype. It is **not** a medical diagnostic device and does **not** diagnose Alzheimer's disease, dementia, or any neurological condition. All screening activities and analytical summaries are designed solely for preliminary research exploration and longitudinal tracking.

---

## Project Overview

Yaadasht is designed primarily for older adults in Pakistan, supporting caregivers and researchers with accessible, offline-first cognitive screening activities across four planned domains:
1. **Memory** (Milestone 2)
2. **Attention** (Milestone 2)
3. **Executive Function** (Milestone 3)
4. **Visuospatial Function** (Milestone 3)

### Current Milestone Status
- **Milestone 0 (Complete):** Repository structure, environment discovery, architecture & database planning, FastAPI health scaffold.
- **Milestone 1 (Implemented & Tested):** Offline Flutter foundation (Riverpod, GoRouter, Material 3 healthcare theme), English/Urdu/Sindhi localization with RTL layout & bundled `NotoNaskhArabic` / `NotoNastaliqUrdu` fonts, Drift SQLite schema (6 tables) with full User Profile CRUD & active profile persistence, Onboarding, Home Dashboard, Profiles, Settings, and honest upcoming placeholders for Assessments, History, and Reports.

### Supported Languages
- **English** (`en`, LTR)
- **Urdu** (`ur`, RTL)
- **Sindhi** (`sd`, RTL)

## Repository Structure

```text
Yaadasht/
├── mobile/       # Flutter offline-first mobile application (Dart, Riverpod, GoRouter, Drift)
├── backend/      # Optional FastAPI research companion API (Python, Pydantic, SQLAlchemy)
├── analytics/    # Reproducible statistical & ML research pipeline (Pandas, NumPy, Scikit-learn)
└── docs/         # Architecture, requirements, database, testing, and research documentation
```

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
flutter run -d chrome   # or -d <android_device_id> once Android Gradle/SDK setup completes
```

### Backend (FastAPI — Optional Companion)
```powershell
cd backend
python -m pytest -v
uvicorn app.main:app --reload
```
