# Design

## Context

The existing Linux lab uses Docker Compose, PostgreSQL, SpiceDB and native API validation scripts. Deployment and authorization checks are partially implemented; final security, lifecycle and performance acceptance remains pending. Follow the engineering standards under `docs/standards/`.

## Goals / Non-Goals

**Goals:**
- Deploy a persistent, TLS-protected SpiceDB instance.
- Validate agent, user and contextual authorization with explicit consistency controls.
- Verify repeatable deployment, ownership-aware cleanup and performance under a documented workload.

**Non-Goals:**
- Distributed clusters, real transactions, production certification or integration with external authorization platforms.

## Decisions

### 1. Persistent datastore and ordered startup

**Decision:** Use private PostgreSQL with bind-mounted data and a version-matched migration job before SpiceDB startup. Document the database privileges required by migration and runtime operations; configure dedicated authenticated access limited to those privileges. Verify rejection of operations outside the runtime role’s privileges before acceptance.

**Rationale:** Preserve authorization data across restarts and prevent startup against an incompatible datastore.

**Alternative considered:** In-memory storage — unsuitable for persistence validation.

### 2. Native TLS and external configuration

**Decision:** Use local CA trust, native HTTPS and gRPC TLS, and PostgreSQL `verify-full`. Resolve runtime configuration through the explicit `--env-file` contract and keep generated files outside the repository.

**Rationale:** Verify service identity and keep deployment inputs reproducible without relying on inherited environment overrides.

### 3. Credential delivery

**Decision:** Keep secret files authoritative. Use `PGPASSFILE` with a password-free datastore URI and the approved process-local API key environment exception (OVR-001). Follow `docs/standards/security-standards.md`.

**Rationale:** Support the existing migration and server interfaces without persisting secret values in configuration or exposing them in command arguments.

### 4. Relationship-based authorization

**Decision:** Model organization membership and directional external grants as relationships. Model individual purchase entitlements with native caveats and integer USD cents. Require both agent and user checks at a common valid snapshot; deny conditional or failed checks. Validate positive integer USD cents from trusted synthetic fixtures before evaluation. Bind User B’s limit to the relationship and reject request context attempting to override it. Keep User A unrestricted for valid amounts and User C without purchase entitlement.

**Rationale:** Keep agent access and individual entitlements independent while evaluating the same transaction context.

### 5. Revision consistency

**Decision:** Use `fully_consistent` or `at_least_as_fresh` with the relevant write/delete ZedToken for freshness-sensitive checks and `at_exact_snapshot` for both checks in combined authorization. Record supported modes and revision retention for the pinned version. Treat expired snapshots, datastore failures and unavailable freshness guarantees as errors, never grants.

**Rationale:** Avoid treating latency-optimized reads as evidence of immediate revocation.

### 6. Lifecycle and verification

**Decision:** Reuse shell libraries and track ownership before mutation. Preserve ownership records on partial failures for retry. Run destructive and disruptive tests with separate runtime paths, Compose identities and ports; reject overlap before mutation.

**Rationale:** Make the lab repeatable without removing shared resources or overstating local performance.

### 7. Verification orchestration and evidence

**Decision:** Use `verify.sh` to orchestrate component checks under `scripts/validation/`. Use Python for native API probes where needed, with uv-managed dependencies, `pyproject.toml`, a lockfile and a virtual environment under `SPICEDB_HOME`. Record scenario results and quality-gate evidence under `SPICEDB_REPORTS` according to the testing standards. Distinguish expected negative outcomes from unexpected failures; failed or blocked mandatory checks return nonzero.

**Rationale:** Keep validation repeatable, traceable and independent of globally installed Python dependencies.

### 8. Performance measurements

**Decision:** Read benchmark workload parameters from the external environment configuration. Reject missing or invalid parameters. Measure permission-check throughput, p50, p95 and p99 latency and errors; record dataset size, concurrency, consistency mode, warmup, duration and hardware. Do not introduce numerical acceptance thresholds without approval.

**Rationale:** Make local performance results reproducible without implying production capacity.

## Risks / Trade-offs

- **Credential exposure:** The approved process-local exception permits privileged process inspection. Restrict access and complete the independent leakage audit.
- **Authentication mechanisms:** Investigate native credential-file loading and credential rotation for the pinned versions. Record supported, unsupported or unresolved mechanisms with evidence; unsupported mandatory mechanisms require an approved alternative.
- **Shared API key:** Direct access may confer administrative privileges. Restrict it to trusted lab clients and verify actual privileges.
- **Transport coverage:** Verify auxiliary listeners, client mTLS, certificate rotation and reload. Disable unused listeners where supported. Unsupported mandatory TLS paths remain blockers.
- **Datastore access:** Verify database authentication and least privilege; the restricted role remains pending.
- **Resource ownership:** Bind mounts and dependency cleanup require ownership checks and safe failure recovery.
- **Version compatibility:** Confirm candidate versions (SpiceDB 1.57.0, PostgreSQL 17.12, Zed 1.2.1, OpenSpec 2.3.0) and image availability.
- **Validation scope:** Verify exact snapshot behavior, verify the configured benchmark workload and confirm a safe dependency ownership mechanism before acceptance.
