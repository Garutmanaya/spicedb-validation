# Design

## Context

The existing Linux lab uses Docker Compose, PostgreSQL, SpiceDB and native API validation scripts. Deployment and authorization checks are partially implemented; final security, lifecycle and performance acceptance remains pending. Follow the engineering standards under `docs/standards/`.

## Goals / Non-Goals

**Goals:**
- Deploy a persistent, TLS-protected SpiceDB instance.
- Validate agent, user and contextual authorization with explicit consistency controls.
- Verify repeatable deployment, ownership-aware cleanup and performance under a documented workload.

**Non-Goals:**
- Distributed clusters, real transactions or production certification.

## Decisions

### 1. Persistent datastore and ordered startup

**Decision:** Use private PostgreSQL with bind-mounted data and a version-matched migration job before SpiceDB startup.

**Rationale:** Preserve authorization data across restarts and prevent startup against an incompatible datastore.

**Alternative considered:** In-memory storage — unsuitable for persistence validation.

### 2. Native TLS and external configuration

**Decision:** Use local CA trust, native HTTPS and gRPC TLS, and PostgreSQL `verify-full`. Resolve runtime configuration through the explicit `--env-file` contract and keep generated files outside the repository.

**Rationale:** Verify service identity and keep deployment inputs reproducible without relying on inherited environment overrides.

### 3. Credential delivery

**Decision:** Keep secret files authoritative. Use `PGPASSFILE` with a password-free datastore URI and the approved process-local API key environment exception. Follow `docs/standards/security-standards.md`.

**Rationale:** Support the existing migration and server interfaces without persisting secret values in configuration or exposing them in command arguments.

### 4. Relationship-based authorization

**Decision:** Model organization membership and directional external grants as relationships. Model individual purchase entitlements with native caveats and integer USD cents. Require both agent and user checks at a common valid snapshot; deny conditional or failed checks.

**Rationale:** Keep agent access and individual entitlements independent while evaluating the same transaction context.

### 5. Revision consistency

**Decision:** Use write/delete ZedTokens for freshness-sensitive checks and an exact snapshot for combined checks.

**Rationale:** Avoid treating latency-optimized reads as evidence of immediate revocation.

### 6. Lifecycle and verification

**Decision:** Reuse shell libraries, track ownership before mutation, isolate destructive tests and record performance without arbitrary thresholds.

**Rationale:** Make the lab repeatable without removing shared resources or overstating local performance.

## Risks / Trade-offs

- **Credential exposure:** The approved process-local exception permits privileged process inspection. Restrict access and complete the independent leakage audit.
- **Shared API key:** Direct access may confer administrative privileges. Restrict it to trusted lab clients and verify actual privileges.
- **Transport coverage:** Verify auxiliary listeners, mTLS and certificate rotation; unsupported required TLS paths remain blockers.
- **Datastore access:** Verify database authentication and least privilege; the restricted role remains pending.
- **Resource ownership:** Bind mounts and dependency cleanup require ownership checks and safe failure recovery.
- **Version compatibility:** Confirm candidate versions (SpiceDB 1.57.0, PostgreSQL 17.12, Zed 1.2.1, OpenSpec 2.3.0) and image availability.
- **Validation scope:** Verify exact snapshot behavior, select a benchmark workload and confirm a safe dependency ownership mechanism before acceptance.
