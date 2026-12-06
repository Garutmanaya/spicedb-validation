# Design

## Context

Single-instance SpiceDB lab on Linux. Engineering constraints and paths are defined in `docs/standards/`; behavior is defined in the capability specs.

## Goals / Non-Goals

**Goals:** Secure deployment, native authorization validation, reproducible lifecycle and measured performance.

**Non-Goals:** Distributed clusters, real transactions, production certification.

## Decisions

- **Deployment:** Docker Compose with private PostgreSQL, bind-mounted persistent data and a version-matched migration job before SpiceDB startup. Prefer persistent storage over in-memory operation.
- **Transport:** Local CA; native HTTPS and gRPC TLS; PostgreSQL `verify-full` for all network clients. Disable unused listeners. Keep CA private key outside containers.
- **Configuration:** Explicit `--env-file`; safe assignment parsing; external runtime paths; no silent inherited overrides. Use the approved layout.
- **Authorization:** Model organization membership and explicit directional grants as relationships. Model individual purchase entitlements with native caveats and integer USD cents. The validation client requires both user and agent checks at a common valid snapshot; conditional or failed checks do not grant execution.
- **Consistency:** Use write/delete ZedTokens for freshness-sensitive checks; use an exact snapshot for combined checks. Do not infer immediate revocation from latency-optimized reads.
- **Lifecycle:** Function-oriented Bash entry points and shared libraries; track resource ownership before mutation. Isolate destructive tests. Record performance without arbitrary thresholds.
- **Credential exception (OVR-001, approved):** Prefer native file loading. Use approved process-local environment delivery of the SpiceDB API key from its secret file. Use PGPASSFILE with a password-free datastore URI for migrations and server operation. Dedicated files remain the source of truth. No secret values in persisted configuration, command arguments or evidence. Local deployment evidence is recorded in issues.md; independent leakage audit remains pending.

## Risks / Trade-offs

- OVR-001 permits runtime environment exposure to privileged process inspection; restrict host/container access and verify no persistent leakage.
- A shared API key may confer administrative privileges; restrict direct access to trusted lab clients and record actual privileges.
- Unsupported TLS paths remain blockers; no transport exception is proposed.
- Bind mounts require correct ownership; cleanup must preserve shared resources.

## Open Questions

- Candidate versions: SpiceDB 1.57.0, PostgreSQL 17.12, Zed 1.2.1, OpenSpec 2.3.0. Verify image availability and compatibility before confirming pins.
- Verify credential delivery, database authentication, API privileges, mTLS, rotation and auxiliary listeners.
- Verify credential leakage and exact snapshot behavior during implementation.
- Select benchmark workload and safe dependency ownership mechanism.
