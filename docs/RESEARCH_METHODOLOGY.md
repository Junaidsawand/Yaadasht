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

## 5. Milestone 5.1 — Pakistani Cultural Localization, Accessibility & Offline Audio Evaluation
- **Pictorial Everyday Stimuli (`EverydayObjectGraphic`):** Generic Material icons that previously introduced cross-cultural ambiguity (a generic leaf icon for `apple`, Western fork-and-knife for `spoon`, modern lightbulb for `lamp` / *chiragh*, generic mug for *chai cup*) were replaced in the presentation layer with high-contrast vector illustrations of a teacup with saucer, traditional lantern (*chiragh*), single eating spoon, apple with stem/leaf, open book, key, analog wall clock, and umbrella. Underlying `EverydayObject` IDs, `MemoryTrialGenerator` rules, `CanonicalConfigSignature` (`cfg_v1`), `activityVersion = 1`, `descriptive_m2_v1`, and `analytics_m4_v1` were preserved unchanged; subtle visual-salience differences between pre- and post-M5.1 builds are documented transparently rather than silently re-scoring historical telemetry.
- **Multilingual Instruction & Older-Adult Clarity (`en`, `ur`, `sd`):** English, Urdu, and Sindhi activity descriptions, instructions, and task rules were refined to favor everyday phrasing suitable for Pakistani older adults (removing transliterated English loanwords such as `بارڈر` / `بارڊر` in favor of plain-language solid-line wording and aligning numeric digits inside rules with on-screen Western numerals `1–9`).
- **Accessibility Safeguards:** Added non-color selection indicators (`Icons.check_circle_rounded` badges), explicit option/card-back indices (`1..N`) in Visual Pair Association and 2D Rotation, non-leaking selection count feedback (`Selected: X` in Attention Target Scan; `Selected: X of Y` only where M1/V1 prompts already reveal target counts), high-contrast solid vs. dashed border differentiation in Executive Step Sequencing, and TalkBack `Semantics` (`liveRegion: true` on step progression and practice feedback) without altering trial timing or difficulty schedules.
- **Offline Audio Guidance Evaluation:** Evaluated offline voice guidance against offline-first and timing-integrity constraints. Cloud TTS violates offline operation; native Android TTS relies on OEM voice packs where offline Sindhi (`sd`) and regional Urdu (`ur`) voices are absent on typical devices; and audio playback during active trials could contaminate millisecond `Stopwatch` reaction times. Yaadasht therefore uses pre-trial plain-language instructions, caregiver-assisted reading support, and native OS screen-reader `Semantics` until deterministic pre-trial human-recorded audio assets can be validated.

## 6. Milestone 5.2 — Progress Visualization & Comparable Historical Trends
- **Metrics Visualized (Single-Unit, Per-Activity):** `ProgressVisualizationSelector` reads strictly from `DeterministicProfileAnalysis` (`analytics_m4_v1`) without recomputing scores, displaying one activity and one metric unit per chart: common metrics (`session.scheduled_accuracy_pct` [%], `session.median_rt_ms` [ms], `session.response_consistency_index` [0–100 index]) plus activity-specific M4 metrics (`mem_recall.mean_partial_recall_pct`, `att_scan.mean_partial_hit_pct`, `exec_switch.switch_cost_rt_ms`, `exec_seq.positional_match_pct`, `exec_seq.first_response_latency_ms`, `vis_matrix.jaccard_overlap_pct`, `vis_rot.mirror_error_count`, `vis_rot.disparity_delta_ms`).
- **Eligibility & `cfg_v1` Comparability Enforcement:** Only `completed` sessions without blocking `DataQualityReport` errors, with verified `SessionPlan` (`planVerified == true`), valid `cfg_v1` `CanonicalConfigSignature`, matching `cohortKey` (`$activityVersion|cfg_v1|$baseSignatureHash`) anchored to the latest valid session (matching `LongitudinalAnalyzer`), and M4-eligible finite `MetricObservation` values (`obs.isAvailable`) are connected in a chronological trend line.
- **Exclusion Transparency & Non-Diagnostic Interpretation:** Incomplete, blocked, metric-withheld, or different-configuration sessions (`CMP_CONFIG_SIGNATURE_MISMATCH` / `CMP_INCOMPATIBLE_ACTIVITY_VERSION`) are never merged onto a shared trend line; instead, explicit excluded counts and M4 caveats (including distinct diamond chart markers `◆` for caregiver-assisted or quality-noted sessions) explain scope. All charts depict descriptive behavioral history only and must not be interpreted as clinical improvement, deterioration, or diagnostic progression.

## 7. Milestone 5.3 — Offline Research PDF Reports & Export
- **Report Structure & Data Sources (`ResearchReportDataBuilder` + `ResearchPdfGenerator`):** Generates structured A4 PDF documents (`report_m5_v1`) entirely on-device via `package:pdf` from existing M4 (`DeterministicProfileAnalysis`) and M5.2 (`ProgressVisualizationSelector`) outputs without recalculating analytics metrics or mutating database state. Sections include: (A) Cover & Identification, (B) Prominent Non-Diagnostic Research Disclaimer, (C) Assessment Overview, (D) Separate Domain Summaries (`Memory`, `Attention`, `Executive Function`, `Visuospatial Function`), (E) Per-Activity / Single-Unit Historical Progress Tables enforcing `cfg_v1` comparability gates, (F) Data Quality & Limitations summary, and (G) Version Traceability (`report_m5_v1`, `analytics_m4_v1`, `descriptive_m2_v1`, `cfg_v1`, `schemaVersion = 3`).
- **Privacy & Explicit User Export (`PdfExportService`):** Report filenames omit participant display names and demographic identifiers (`yaadasht_research_summary_YYYYMMDD_HHMM_<shortId>.pdf`), non-Latin participant aliases are sanitized for safe glyph rendering, no participant telemetry is logged, and saving/printing or sharing via `Printing.layoutPdf` / `Printing.sharePdf` occurs solely upon explicit user action with verified platform confirmation booleans.
- **Supported Report Languages & Glyph Verification:** Empirical inspection of `package:pdf` (`v3.11.3`) and bundled TTF assets showed that `NotoNastaliqUrdu.ttf` lacks Presentation Forms-A/B glyphs (`U+FB50–U+FEFC`), `package:pdf`'s static shaper reverses wrapped multi-line RTL paragraphs top-to-bottom, and Sindhi-specific letters (`ڪ، ٽ، ڊ، ڏ، ڙ، ۽، ۾`) lack Presentation Form substitutions without an OpenType HarfBuzz shaper. To guarantee zero corrupted or disconnected glyphs without cloud font services, offline PDF generation produces verified **English (`en`)** research reports while keeping the entire Yaadasht interface and export workflow localized in English, Urdu, and Sindhi.
