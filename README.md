# CyberOps AI

Self-hosted, AI-powered cybersecurity operations platform. Ingest logs from
any source, detect attacks with data-driven rules, score and triage alerts,
run **authorized-only** network discovery, monitor hosts and Docker
workloads, enrich with threat intelligence, notify your team, and investigate
with a grounded AI assistant — entirely on your own infrastructure.

```
┌────────────┐   logs    ┌──────────────────────────────────────────┐
│  agents    │──────────▶│  FastAPI API                             │
│  syslog/   │           │  auth · RBAC · audit · rate limits       │
│  json/edr  │           │   ├─ parse → classify → store            │
└────────────┘           │   ├─ detection engine (rules+cooldowns)  │
┌────────────┐  metrics  │   ├─ risk scoring + threat intel boost   │
│ host agent │──────────▶│   └─ immediate alerts (EDR-style)        │
└────────────┘           └───────┬───────────────┬──────────────────┘
┌────────────┐  docker socket    │               │  notifications
│ docker host│◀──────────────────┤               ▼
└────────────┘   read-only       │        Discord / webhook / SMTP
┌────────────┐  tcp scans         │
│  network   │◀──────────────┐    │     ┌───────────────────────────┐
└────────────┘ allow-list only │    ├───▶ │ Celery workers + beat     │
                               │    │     │ detection · retention ·   │
┌────────────┐                 ▼    ▼     │ notifications · RAG · AI  │
│ Postgres   │◀──── state ──┬─────────────┤ (Ollama or OpenAI-compat) │
│ Redis      │◀──── queue ──┤             └───────────────────────────┘
└────────────┘              │    Next.js 14 dark SOC dashboard
                            └──▶ (alerts, incidents, events, hosts,
                                  containers, discovery, TI, rules,
                                  assistant, KB, users, audit)
```

**Security posture by design**

- The platform is *read-only* with respect to monitored systems.
- Discovery scans are pure-TCP, restricted to `SCAN_ALLOWED_CIDRS`, and every
  request must carry `confirmed: true`.
- Channel secrets are encrypted at rest and never returned to the browser.
- Full RBAC plus an append-only audit trail; no update/delete on audit data.
- AI answers are grounded in tool results over live data with a deterministic
  fallback when no LLM provider is configured — never fabricated.

## Quick start

```bash
cp .env.example .env            # then fill generated secrets:
make secrets                    # prints JWT_SECRET / ENCRYPTION_KEY values
docker compose up -d --build    # postgres, redis, api, worker, beat, web
docker compose exec api python -m app.db.init_db   # admin + built-in rules
# UI: http://localhost:3000  → login with ADMIN_USERNAME / ADMIN_PASSWORD
```

Local development without Docker:

```bash
make api      # uvicorn on :8000
make web      # next dev on :3000 (proxies /backend to the API)
make worker   # celery worker + beat
make test     # backend pytest suite (55 tests)
```

See [docs/](docs/) for configuration reference, deployment guide,
detection-rule authoring, AI setup, and the security model.

## Repository layout

| Path | Purpose |
| --- | --- |
| `apps/api` | FastAPI backend, engines, services, Celery tasks, tests |
| `apps/web` | Next.js SOC dashboard |
| `packages/shared` | Shared TypeScript types |
| `infrastructure/docker` | Production Dockerfiles |
| `.github` | CI, image publishing, templates, Dependabot |
| `docs` | Architecture & operations documentation |

## License

[MIT](LICENSE)
