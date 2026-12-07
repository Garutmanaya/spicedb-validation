# Tasks

## 1. Baseline and configuration

- [ ] 1.1 Verify the working baseline, candidate versions, image availability and approved exceptions; obtain approval for deviations.
- [ ] 1.2 Complete the external environment contract and `.env.example`; verify safe parsing, required values, unknown and duplicate keys, inherited overrides and paths containing spaces.
- [ ] 1.3 Verify runtime directory creation, repository isolation and canonical path containment before mutation.

## 2. Shared tooling and prerequisites

- [ ] 2.1 Complete shared shell libraries and deployment, verification and destruction entry points against the shell coding standards.
- [ ] 2.2 Verify prerequisite versions, Docker access, resource ownership inventory and partial failure handling.
- [ ] 2.3 Manage Python validation dependencies with uv, `pyproject.toml` and a lockfile; verify the external virtual environment and probe error handling.

## 3. Secure deployment and persistence

- [ ] 3.1 Verify local PKI, native API TLS, PostgreSQL `verify-full`, key isolation, certificate preservation and rejection of invalid certificates and plaintext connections.
- [ ] 3.2 Verify loopback API exposure, private PostgreSQL access and auxiliary listeners and internal connections; investigate certificate rotation and reload support.
- [ ] 3.3 Complete credential initialization, preservation, delivery and isolation; verify valid, missing and invalid API credentials and audit credential leakage, including approved OVR-001 and `PGPASSFILE` handling.
- [ ] 3.4 Investigate native credential-file loading, client mTLS, credential rotation and administrative versus evaluation privileges; record actual support and obtain approval for alternatives to unsupported mandatory mechanisms.
- [ ] 3.5 Verify `compose.yaml`, pinned persistent storage, version-matched migration, ordered startup, readiness timeouts and repeated deployment.
- [ ] 3.6 Configure dedicated database access with privileges limited to required migration and runtime operations; verify required operations succeed and unauthorized operations fail.

## 4. Authorization

- [ ] 4.1 Verify agent schemas and synthetic fixtures in `schemas/` and `relationships/` against membership, same-organization access, default denial, directional scoped grants, non-transitive access and dynamic relationship updates.
- [ ] 4.2 Verify individual user identity, search and purchase entitlements, resource scope, entitlement revocation and combined agent/user checks at a common valid snapshot.
- [ ] 4.3 Verify native transaction caveats, positive integer USD cents, invalid inputs, inclusive purchase limits, trusted context, conditional denial and dynamic limit updates.
- [ ] 4.4 Verify explicit consistency modes, write and deletion ZedTokens, freshness-sensitive revocation, expired snapshots and fail-closed datastore errors; document supported modes and revision retention.

## 5. Validation and lifecycle

- [ ] 5.1 Complete ownership-aware destruction, confirmation, dependency safety and retry handling; verify preservation of unrelated resources and ownership evidence on failure.
- [ ] 5.2 Verify isolated destructive and disruptive tests, overlap rejection, persistence across service and database restarts, repeated deployment and clean redeployment after destruction.
- [ ] 5.3 Complete `verify.sh` orchestration and component checks; verify failure propagation, synthetic fixture cleanup and preservation of unrelated relationships.
- [ ] 5.4 Generate reports under `SPICEDB_REPORTS` with requirement and scenario coverage, expected and actual outcomes, versions, timestamps, unresolved checks and acceptance status without secrets.
- [ ] 5.5 Implement the environment-configured benchmark; reject missing or invalid workload parameters and record dataset size, concurrency, consistency mode, warmup, duration, hardware, throughput, p50/p95/p99 latency and errors without unapproved thresholds.

## 6. Documentation and acceptance

- [ ] 6.1 Reconcile the README execution guide, architecture documentation and `issues.md` with verified behavior and outstanding investigations.
- [ ] 6.2 Run ShellCheck, shfmt and applicable engineering quality gates; record results and approved exceptions.
- [ ] 6.3 Run OpenSpec strict validation and reconcile all nine capability specifications with the proposal, design and tasks.
- [ ] 6.4 Audit mandatory requirements, scenario evidence and applicable global standards; resolve blockers and unapproved deviations before acceptance.
