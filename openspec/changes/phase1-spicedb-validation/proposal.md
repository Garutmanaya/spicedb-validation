# Phase 1: Secure SpiceDB deployment and validation

## Why

Evaluate SpiceDB as a standalone relationship-based authorization engine before selecting an AuthZEN integration strategy. Establish a reproducible, secure local deployment and understand its architecture and authorization semantics through measurable tests, rather than merely demonstrating installation.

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

## Scope exclusions

AuthZEN adapter discovery, gateway development, AgentNebula integration, OIDC and OAuth delegation are Phase 2 work. No real users, payments or bookings. No production readiness claim, distributed cluster deployment or production capacity certification.

## Completion criteria

All approved capability requirements have traceable implementation and test evidence. Mandatory positive, negative and boundary tests pass, including TLS verification, authentication, authorization, persistence and cleanup. Deployment and destruction can be repeated without affecting unrelated resources. Performance measurements are recorded against the approved workload and criteria. The final specification audit resolves all mandatory security blockers and unapproved deviations before implementation; successful implementation and validation precede archiving and baseline synchronization.

## Open decisions

Environment bootstrap and parsing (Iteration 3); native secret-file support, PostgreSQL credential loading, administrative privilege separation, mTLS, certificate rotation and auxiliary listeners (Iteration 4); exact authorization schema and combined decision contract (Iteration 5); performance criteria and cleanup inventory mechanism (Iteration 6). Versions must be selected and verified before baseline approval. No implementation is authorized by this proposal alone.
