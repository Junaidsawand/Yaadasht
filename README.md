# Yaadasht (یادداشت)

**An AI-Assisted, Multilingual, Offline-First Cognitive Screening Research Prototype**

> **Research Disclaimer:** Yaadasht is a university Computer Science Final Year Project (FYP) research prototype. It is **not** a medical diagnostic device and does **not** diagnose Alzheimer's disease, dementia, or any neurological condition. All screening activities and analytical summaries are designed solely for preliminary research exploration and longitudinal tracking.

---

## Project Overview

Yaadasht is designed primarily for older adults in Pakistan, supporting caregivers and researchers with accessible, offline-first cognitive screening activities across four domains:
1. **Memory** (Visual object/image recall)
2. **Attention** (Target identification & pattern recognition)
3. **Executive Function** (Sequencing & planning tasks)
4. **Visuospatial Function** (Visual pattern & spatial arrangement tasks)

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

## Quick Start (Current Scaffold)

### Mobile (Flutter)
```bash
cd mobile
flutter pub get
flutter analyze
flutter test
flutter run -d chrome   # or -d <android_emulator_id> once Android licenses are accepted
```

### Backend (FastAPI — Optional Companion)
```bash
cd backend
uvicorn app.main:app --reload
pytest
```
