# Phase 1: Secure SpiceDB deployment and validation

## Why

Validate standalone SpiceDB authorization semantics and secure, reproducible PostgreSQL-backed deployment.

## What Changes

- Establish a Docker Compose deployment of SpiceDB backed by persistent PostgreSQL on Linux.
- Establish local PKI, verified TLS on every service network path, and file-based secret management.
- Separate tracked source and templates from external runtime state using the directory contract in `openspec/config.yaml`.
- Provide function-oriented Bash deployment, verification and destruction entry points, with ownership-aware cleanup and automated quality checks.
- Validate organization membership, agent communication, explicit cross-organization access, user permissions, transaction caveats, combined decisions, relationship updates, revocation, persistence and tenant isolation.
- Record latency and throughput under a documented workload; do not claim production capacity from local measurements.
- Provide architecture explanations and a minimal execution guide.

## Capabilities

### New Capabilities

- `deployment`: reproducible pinned container deployment and readiness.
- `configuration`: external environment and runtime paths, static templates and generated configuration.
- `transport-security`: local CA, verified HTTPS, gRPC TLS and PostgreSQL TLS.
- `authentication`: file-based credentials, caller authentication and privilege boundaries.
- `datastore`: migrations, persistence and revision consistency.
- `agent-authorization`: organization membership, agent access and explicit cross-organization grants.
- `user-authorization`: individual permissions and combined user/agent decisions.
- `contextual-authorization`: caveats and trusted transaction context.
- `scripting`: Bash engineering standards and quality gates.
- `validation`: reproducible acceptance evidence and performance measurements.
- `lifecycle`: idempotency, ownership tracking, destruction and redeployment.

### Modified Capabilities

None. This is the initial change; no established capability specifications are assumed.

## Impact

- Repository: preserve the exact approved layout in `openspec/config.yaml`.
- Runtime: external `SPICEDB_HOME`, project-owned Docker resources and tracked host dependencies.
- Interfaces: native SpiceDB HTTPS and gRPC APIs; PostgreSQL remains private to the deployment.
- Dependencies: Docker Compose, PostgreSQL, SpiceDB, local PKI tooling and validation tooling; versions and installation policy require subsequent approval.
- Security: local CA trust, verified service connections, restricted credential access and fail-closed authorization handling.
