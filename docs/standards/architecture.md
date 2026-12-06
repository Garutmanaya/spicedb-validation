# Architecture

- Repository: spicedb-validation. The project validates standalone SpiceDB with PostgreSQL using Docker Compose on a local Linux host.
- Explain architecture, internal working details, component interactions, datastore behavior and security boundaries before implementation.
- Validate organization membership, agent-to-agent access, explicit cross-organization access, individual user permissions, transaction caveats, combined user/agent decisions, dynamic updates, revocation, persistence, tenant isolation and performance.
- Use representative Travel Mobility and Inventory Replenishment identities; no real user data or transactions.


## Deployment and datastore

- Pin container image versions; no latest tags. Document prerequisites and supported versions. Deployment must be reproducible and idempotent.
- PostgreSQL is the persistent datastore; use project-owned bind-mounted data under SPICEDB_DATA. Initialize migrations successfully before SpiceDB starts. Verify readiness and persistence across restart.
- Track project-owned Docker resources and dependencies installed by the project. Do not modify global Docker storage or unrelated host resources.
