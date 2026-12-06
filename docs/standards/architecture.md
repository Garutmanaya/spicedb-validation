# Architecture

## Project

Standalone SpiceDB validation on a local Linux host. Use synthetic Travel Mobility and Inventory Replenishment identities to exercise native authorization behavior.

## Tech stack

- SpiceDB: native authorization APIs, relationship schemas and caveats.
- PostgreSQL: persistent authorization datastore.
- Docker Compose: local service deployment and lifecycle management.
- Bash: deployment and verification entry points and shared libraries.
- Python: gRPC security probes.

## Components

- `postgres`: private datastore service with project-owned persistent storage under `SPICEDB_DATA`.
- `spicedb-migrate`: one-shot datastore migration using the same SpiceDB version as the server.
- `spicedb`: authorization server exposing native HTTPS and gRPC APIs.
- Validation clients: load synthetic schemas and relationships, exercise native APIs and verify authorization outcomes.

## Conventions

- Keep PostgreSQL on the deployment network; do not publish its port to the host.
- Verify PostgreSQL readiness and complete datastore migrations before starting SpiceDB.
- Use native SpiceDB APIs for authorization operations; keep datastore access within SpiceDB except for datastore administration and validation.
- Model organization membership, directional cross-organization grants and individual user permissions using relationships. Use native caveats for contextual purchase limits expressed in integer USD cents.
- Keep agent and user authorization independent. Require both decisions at a common valid snapshot for combined checks; do not treat conditional decisions as permission grants.
- Use ZedTokens for freshness-sensitive checks and exact snapshots for combined checks.
- Pin container image versions; never use `latest`. Document supported versions and prerequisites.
- Keep deployment reproducible and idempotent. Preserve persistent data across restart.
- Track project-owned resources and dependencies before modifying them. Preserve unrelated host resources and global Docker storage.
- Follow the repository layout in `project-structure.md` and the security boundaries in `security-standards.md`.
- Document component interactions and architectural changes in the applicable OpenSpec design before implementation.

## Non-goals

- Distributed SpiceDB clusters.
- Real user data or transactions.
- Production certification.
