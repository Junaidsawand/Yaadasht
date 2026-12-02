# Limitations — Yaadasht

**Status:** Initial Scope & Technical Limitations (December 2, 2026)

1. **Not a Medical Device:** Yaadasht is an academic Final Year Project prototype. It cannot diagnose dementia, Alzheimer's disease, Mild Cognitive Impairment (MCI), or any medical condition.
2. **Lack of Clinical Validation & Local Norms:** Without clinical trials across diverse Pakistani older-adult cohorts (varying literacy, education, and regional backgrounds), arbitrary score cutoffs cannot be presented as clinical thresholds.
3. **Sindhi (`sd`) Platform Localization:** Flutter 3.29.3 does not ship built-in `GlobalMaterialLocalizations` for `sd`; custom fallback localization delegates and bundled Arabic/Sindhi fonts are required.
4. **Device & Hardware Variability:** Touch screen latency and visual impairment among older adults may affect reaction time measurements independent of cognition.
5. **Offline Audio Guidance Availability:** Built-in offline Text-to-Speech (TTS) engines on Pakistani Android devices rarely include offline Sindhi (`sd`) or reliable offline Urdu (`ur`) voices, and bundling human-recorded multilingual voice assets or unverified audio plugins could inflate APK size or affect timed trial reaction-time accuracy. Consequently, Yaadasht relies on plain-language multilingual UI text, large-text scaling, caregiver reading support, and Android TalkBack `Semantics` rather than embedded TTS audio.
6. **Sparse Longitudinal Histories & Stimulus Configuration Sensitivity:** Older-adult cohorts with only one valid session, interrupted/incomplete attempts, or sessions across incompatible stimulus configurations (`cfg_v1` mismatches or localized pictorial updates) cannot be pooled into continuous multi-session trend lines; sparse observations also limit interpretation and prevent clinical trend inference.
7. **Solo-Developer Timeline (Dec 2–31, 2026):** Scope is intentionally focused on working offline-first functionality, four well-tested screening tasks, explainable analytics, and PDF reporting rather than cloud infrastructure or unvalidated deep learning models.
