# Yaadasht (یادداشت)

**An AI-Assisted, Multilingual, Offline-First Cognitive Screening Research Prototype**

> **Research Disclaimer:** Yaadasht is a university Computer Science Final Year Project (FYP) research prototype. It is **not** a medical diagnostic device and does **not** diagnose Alzheimer's disease, dementia, or any neurological condition. All screening activities and analytical summaries are designed solely for preliminary research exploration and longitudinal tracking.

---

## Project Overview

Yaadasht is designed primarily for older adults in Pakistan, supporting caregivers and researchers with accessible, offline-first cognitive screening activities across four domains:
1. **Memory** (*Active — Milestone 2*): Everyday Object Recall (`memory_object_recall`) & Visual Pair Association (`memory_pair_match`)
2. **Attention** (*Active — Milestone 2*): Selective Target Identification (`attention_target_scan`) & Rule-Based Symbol-Digit Check (`attention_rule_discrimination`)
3. **Executive Function** (*Planned — Milestone 3*)
4. **Visuospatial Function** (*Planned — Milestone 3*)

### Current Milestone Status
- **Milestone 0 (Complete):** Repository structure, environment discovery, architecture & database planning, FastAPI health scaffold.
- **Milestone 1 (Complete):** Offline Flutter foundation (Riverpod, GoRouter, Material 3 healthcare theme), English/Urdu/Sindhi localization with RTL layout & bundled fonts, Drift SQLite profile CRUD & persistence.
- **Milestone 2 (Implemented & Tested):** Shared offline assessment session engine (lifecycle state machine, monotonic `Stopwatch` timing, key-based crash recovery, idempotent completion), Schema v2 migration, Memory & Attention activities (with ungraded practice/comprehension checks), pure-Dart descriptive `FeatureExtractor`, and localized `en`/`ur`/`sd` completion summaries.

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
