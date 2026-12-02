# API Documentation — Yaadasht Companion Backend

**Status:** Initial Health Endpoint Scaffolded (December 2, 2026)

> **Important:** Yaadasht is offline-first. All screening activities, scoring, analytics, history, and PDF reports operate **without** this backend. The FastAPI service is an optional companion API for research data export and server-side Python statistical/ML analysis.

## Base URL (Local Development)
`http://127.0.0.1:8000`

## Implemented Endpoints

### `GET /api/v1/health`
Returns service readiness status.

**Response (`200 OK`):**
```json
{
  "status": "ok",
  "service": "yaadasht-backend",
  "version": "0.1.0"
}
```

## Planned Endpoints (Future Milestones)
- `POST /api/v1/exports/sessions` — Ingest anonymized session feature payloads (no PII).
- `POST /api/v1/analytics/evaluate` — Run Python/Scikit-learn research comparison against documented reference distributions.
