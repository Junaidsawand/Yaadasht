# Model Evaluation — Yaadasht

**Status:** Pre-Training Gate (No ML Model Trained Yet — December 2, 2026)

## 1. Evaluation Policy
No machine learning model has been trained at Milestone 0. Per project scientific integrity rules:
- Metrics (accuracy, precision, recall, F1, ROC-AUC) will **only** be reported after evaluating on a held-out test split of a genuinely sourced, licensed, and documented dataset.
- Train/test splits will enforce subject-level grouping (no session leakage across splits).

## 2. Candidate Reference Datasets (To Be Audited in Phase 4)
Potential public datasets (e.g., open cognitive reaction-time / UCI / Kaggle / PhysioNet behavioral datasets with explicit licenses) will be audited against:
1. Source & license verification
2. Population demographics & age range
3. Feature compatibility with Yaadasht's 4 tasks
4. Label validity and limitations

## 3. Baseline Analytical Engine
Until a compatible external dataset is audited and documented, the primary on-device analysis is a **transparent descriptive statistical and intra-individual trend engine** (not a predictive classifier).
