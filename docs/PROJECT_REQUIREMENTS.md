# Project Requirements — Yaadasht

**Status:** Initial Baseline (December 2, 2026)

## 1. Scope & Research Boundary
Yaadasht is an offline-first, multilingual preliminary cognitive screening prototype for older adults in Pakistan, supporting caregivers and researchers. It does **not** provide medical diagnoses and uses custom research-prototype tasks rather than proprietary clinical instruments.

## 2. Target User Categories
1. **Older Adults:** Complete screening activities with large touch targets, calm contrast, minimal clutter, and English/Urdu/Sindhi instructions.
2. **Caregivers:** Assist with onboarding, profile switching, session execution, and reviewing/exporting PDF reports.
3. **Researchers / Authorized Professionals:** Review domain-level behavioral metrics, longitudinal trends, and explainable analytical summaries.

## 3. Functional Requirements (FR)

| ID | Category | Requirement | Priority | Status |
|---|---|---|---|---|
| FR-01 | Localization | Support English (`en`), Urdu (`ur`, RTL), and Sindhi (`sd`, RTL) with runtime switching and zero hardcoded UI strings. | Must | Planned (M1) |
| FR-02 | Profiles | Create and switch local user profiles (minimal non-sensitive fields: display name/alias, age bracket, preferred language, role). | Must | Planned (M1) |
| FR-03 | Offline Persistence | Persist all profiles, sessions, trials/questions, responses, features, analysis results, and report metadata in local SQLite (Drift). | Must | Planned (M1) |
| FR-04 | Assessment: Memory | Visual memory recall exercise recording accuracy, response time, errors, and attempts. | Must | Planned (M2) |
| FR-05 | Assessment: Attention | Target identification & number/pattern recognition recording hits, false positives, misses, and reaction time. | Must | Planned (M2) |
| FR-06 | Assessment: Executive | Sequencing & simple planning tasks recording errors, completion time, and step consistency. | Must | Planned (M3) |
| FR-07 | Assessment: Visuospatial | Visual pattern matching & spatial arrangement recording accuracy and completion status. | Must | Planned (M3) |
| FR-08 | Analytics | Extract session features and generate explainable on-device descriptive statistical summaries, data-quality checks, plus longitudinal comparisons and explanations (`M4`: Analytics & Explainability Engine). | Must | Active (M4) |
| FR-09 | History & Charts | Display historical domain views and response time trends using `fl_chart` (`M5`: migrated from M4 per M4.0 `v3.1` scope decision keeping M4 engine-only). | Must | Planned (M5) |
| FR-10 | PDF Reports | Generate and share/print localized offline PDF summary reports containing non-diagnostic disclaimers. | Must | Planned (M5) |
| FR-11 | Companion API | Provide optional FastAPI endpoints for anonymized research export ingestion and Python batch analysis. | Should | Scaffolded (M0) |

## 4. Non-Functional Requirements (NFR)

| ID | Category | Requirement |
|---|---|---|
| NFR-01 | Offline-First | 100% of core user workflows (profile, assessments, scoring, history, PDF export) must execute with airplane mode enabled. |
| NFR-02 | Accessibility | Minimum touch target `>= 48x48 dp` (prefer `56 dp` for primary actions), body font `>= 18 sp`, WCAG AA contrast (`>= 4.5:1`), unambiguous icons + text labels. |
| NFR-03 | Script & Font Integrity | Bundled Arabic/Urdu/Sindhi-capable fonts (`.ttf`) so RTL text renders consistently offline in both Flutter UI and generated PDFs. |
| NFR-04 | Privacy & Data Minimization | No CNIC, phone numbers, home addresses, or medical record numbers stored; local data remains on-device unless explicitly exported. |
| NFR-05 | Maintainability | Clean feature-first modular architecture separating UI, Riverpod state, domain logic, and Drift persistence. |
| NFR-06 | Scientific Honesty | No fabricated datasets, clinical cutoffs, or unverified accuracy claims; clear separation between statistical summaries and any ML evaluation. |
