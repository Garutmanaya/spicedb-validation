# Tasks

## 1. Baseline and configuration

- [ ] 1.1 Verify the working baseline, candidate versions and approved exceptions; obtain approval for any new exception.
- [ ] 1.2 Complete and verify the environment contract, safe parsing and runtime path checks in `scripts/lib/environment.sh`.

## 2. Shell and prerequisites

- [ ] 2.1 Complete shared libraries and deployment, verification and destruction entry points against the shell coding standards.
- [ ] 2.2 Verify prerequisite checks, resource ownership inventory and partial failure handling.

## 3. Secure deployment

- [ ] 3.1 Verify PKI and TLS configuration, including trusted and rejected connections.
- [ ] 3.2 Complete credential handling and authentication checks, including isolation and leakage audits.
- [ ] 3.3 Verify `compose.yaml`, migration ordering, readiness, local exposure and repeated deployment.
- [ ] 3.4 Verify datastore access, failure handling, revision consistency and revocation.

## 4. Authorization

- [ ] 4.1 Verify agent schemas and fixtures in `schemas/` and `relationships/` against organization and external grant scenarios.
- [ ] 4.2 Verify user permissions, resource scope and combined agent/user checks.
- [ ] 4.3 Verify transaction caveats, boundary values, trusted context and dynamic limit updates.

## 5. Validation and lifecycle

- [ ] 5.1 Complete verification orchestration and reports; run security and authorization suites.
- [ ] 5.2 Implement the configurable benchmark and record latency and throughput under a documented workload.
- [ ] 5.3 Complete confirmed ownership-aware cleanup and retry handling.
- [ ] 5.4 Verify isolated destruction, persistence, restart and redeployment.

## 6. Documentation and acceptance

- [ ] 6.1 Reconcile the README execution guide and run ShellCheck and shfmt.
- [ ] 6.2 Audit requirements, applicable global standards, evidence and approved exceptions; accept only after mandatory checks pass.
