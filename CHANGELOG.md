# Changelog

All notable changes to this project are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and this project adheres to [Semantic Versioning](https://semver.org/).

## [1.0.0] — 2026-08-24

### Added

#### Core platform
- FastAPI application with JWT auth (access + rotating refresh tokens,
  denylist revocation), bcrypt password hashing, account lockout, and
  login rate limiting.
- RBAC with three roles (admin / analyst / viewer) enforced server-side on
  every route; append-only audit trail of security-relevant actions.

#### Detection & pipeline
- Log ingestion pipeline: multi-format parsing (syslog RFC3164/5424, JSON,
  Docker json-file, nginx/Apache combined, key=value), normalization with
  field synonyms, severity coercion, and MITRE ATT&CK mapping via
  signature-based classification.
- Data-driven detection engine: threshold / distinct-count / group-by rules
  with time windows and per-fingerprint cooldowns; impossible-travel
  geovelocity rule included (disabled until enrichment is configured).
- Composite risk scoring 0–100 with threat-intelligence boosts.
- Immediate-alert event types for EDR-style signals (malware, C2,
  exfiltration, intrusion).

#### Infrastructure visibility
- Host metrics ingestion API for agents (`X-Agent-Key`), threshold alerts
  with cooldowns, latest/series queries.
- Docker monitoring: snapshot refresh, per-container stats, capped log
  retrieval, admin-only actions requiring typed confirmation.
- Authorized network discovery: pure-TCP connect scans restricted to
  `SCAN_ALLOWED_CIDRS`, per-request confirmation flag, banner grabbing,
  findings persisted per scan.

#### Threat intelligence & notifications
- Threat indicator store with inline/URL JSON feed import, deduplication,
  lookups wired into alert scoring.
- Notification channels (Discord webhook, generic webhook, SMTP email) with
  encrypted credentials at rest, SSRF-guarded delivery URLs, per-channel
  severity routing, once-per-alert deduplication, and test dispatch.

#### AI layer
- Provider abstraction (Ollama, OpenAI-compatible) that degrades to a fully
  deterministic analyst assistant when no LLM is configured.
- Strict read-only tool set over live platform data; grounded prompt format
  (Confirmed Facts / Observations / Possible Explanations / Recommendations).
- Alert triage summaries and incident report generation with non-AI fallbacks.
- RAG knowledge base: PDF/TXT/MD upload, hashing, chunking, embeddings,
  in-process cosine semantic search, retrieval-augmented chat context.

#### Frontend
- Next.js 14 dark SOC dashboard: overview KPIs and charts, alert triage view
  with AI summary, incident management with timeline and linked evidence,
  event explorer, host inventory with metric bars, container monitor with
  log viewer, discovery scan console, threat intel manager, AI assistant
  chat, RAG knowledge base, rule editor, user administration, audit viewer,
  notification channel settings.

#### Operations
- docker-compose deployment (Postgres, Redis, optional Ollama, API,
  Celery worker + beat, web); production Dockerfiles as non-root.
- Alembic migration baseline; bootstrap admin seeding; built-in rule seeds.
- Make targets for the full developer workflow; CI (lint + tests + build),
  GHCR image workflow, Dependabot, issue templates.
