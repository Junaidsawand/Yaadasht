# Research Methodology — Yaadasht

**Status:** Initial Protocol (December 2, 2026)

## 1. Research Objective
To design and evaluate an accessible, offline-first, multilingual (English, Urdu, Sindhi) mobile cognitive screening prototype tailored for older adults in Pakistan, capturing fine-grained behavioral performance metrics across four cognitive domains.

## 2. Screening Domains (Non-Diagnostic Research Tasks)
1. **Memory (Visual Recall):** Short encoding phase with culturally familiar everyday objects, followed by recognition/recall trials.
2. **Attention (Selective Target Identification):** Timed identification of target digits/symbols amid distractors.
3. **Executive Function (Sequencing & Planning):** Ordered number/rule-switching or step-sequencing tasks.
4. **Visuospatial Function (Pattern & Spatial Arrangement):** Grid pattern matching and spatial orientation comparisons.

*Note: All tasks are original research-prototype exercises inspired by standard cognitive domain constructs without copying proprietary clinical test batteries.*

## 3. Measurable Behavioral Features
Per session, Yaadasht records trial-level telemetry (`is_correct`, `is_missed`, `response_time_ms`, `attempt_number`) and derives:
- `correct_count`, `incorrect_count`, `missed_count`
- `accuracy_pct`
- `mean_rt_ms`, `median_rt_ms`, `rt_std_ms`
- `completion_time_ms`
- `consistency_score` (derived from intra-session RT dispersion and error clustering)
- `baseline_delta_accuracy`, `baseline_delta_rt_ms` (longitudinal change across repeated sessions for the same user)

## 4. Analytical & ML Integrity Policy
- **No fabricated data or labels:** Synthetic or invented patient scores will never be treated as clinical ground truth.
- **Dataset vetting gate:** Before training any Scikit-learn model, a public dataset must be verified for source, license, population relevance, and label validity.
- **Transparent fallback:** In the absence of validated clinical labels matching Yaadasht's exact task parameters, Yaadasht uses an explainable descriptive statistical & rule-based baseline comparison engine and documents it explicitly as a non-clinical analytical prototype.
