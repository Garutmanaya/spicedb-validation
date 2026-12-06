# Proposal

## Why

Validate native SpiceDB authorization in a standalone lab before integrating it into other systems. Establish a reproducible, secure deployment and verify authorization decisions, persistence and revocation using synthetic data.

## What Changes

- Deploy SpiceDB with persistent PostgreSQL and verified TLS.
- Provide deployment, verification and destruction entry points with external runtime configuration and ownership-aware cleanup.
- Validate organization membership, agent access, user permissions and transaction limits, including combined decisions and relationship changes.
- Record security, lifecycle and performance results under a documented workload.
- Provide a minimal execution guide and architecture documentation.

## Capabilities

### New Capabilities

- `deployment`: Reproducible service deployment, migration ordering and readiness.
- `configuration`: Explicit runtime configuration and safe path resolution.
- `transport-security`: Verified TLS, certificate trust and rejection of insecure connections.
- `authentication`: Credential handling, caller authentication and privilege boundaries.
- `datastore`: Persistent authorization data, migration compatibility and revision consistency.
- `agent-authorization`: Organization membership, agent invocation and scoped external grants.
- `user-authorization`: Individual permissions and combined user and agent decisions.
- `contextual-authorization`: Transaction caveats and trusted context.
- `validation`: Repeatable verification, acceptance evidence and performance measurements.
- `lifecycle`: Resource ownership, destruction, recovery and redeployment.

### Modified Capabilities

None — this is the initial change.

## Impact

- **Code:** `compose.yaml`, `config/`, `scripts/`, `schemas/` and `relationships/`.
- **Interfaces:** Native SpiceDB HTTPS and gRPC APIs; private PostgreSQL connections.
- **Runtime:** External `SPICEDB_HOME`, project-owned Docker resources and tracked dependencies.
- **Dependencies:** Docker Compose, SpiceDB, PostgreSQL, PKI and validation tooling. Confirm approved versions before acceptance.
- **Documentation:** `README.md`, `issues.md` and applicable engineering standards under `docs/standards/`.
