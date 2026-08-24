# Security Policy

## Supported versions

| Version | Supported |
| ------- | --------- |
| latest `main` | yes |
| tagged releases | last minor series |

## Reporting a vulnerability

**Do not open a public issue.**

Email: `security@your-domain.example` (configure before deploying)
Or use GitHub private vulnerability reporting on this repository.

Include: affected component, reproduction steps, impact assessment, and any
proof-of-concept details. You will receive an acknowledgment within 72 hours.

## Security design invariants

The platform enforces the following by design; reports that show these can be
bypassed are high priority:

1. **Read-only posture** — the platform never mutates monitored systems.
   Discovery scans are pure-TCP, restricted to `SCAN_ALLOWED_CIDRS`, and
   require explicit confirmation per request.
2. **RBAC everywhere** — admin/analyst/viewer roles enforced server-side;
   audit entries are append-only with no update/delete API.
3. **Secrets at rest** — notification channel credentials are Fernet-encrypted
   (HKDF from `ENCRYPTION_KEY`) and are never returned to the browser.
4. **SSRF guard** — outbound webhook/feed URLs are validated; private networks
   are blocked unless explicitly allowed.
5. **No raw Docker exposure** — the socket is only touched server-side;
   container actions require admin role plus a typed confirmation flag.

## Hardening checklist for operators

- Change every generated secret in `.env` before first boot.
- Keep `ENVIRONMENT=production` (disables docs and relaxes nothing).
- Terminate TLS at a reverse proxy; serve API/UI over HTTPS only.
- Restrict Postgres/Redis to the compose network; never expose 5432/6379.
- Set `SCAN_ALLOWED_CIDRS` to the narrowest range you actually operate.
