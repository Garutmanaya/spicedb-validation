# Design: Secure standalone SpiceDB validation

## Context

This design is governed by `openspec/config.yaml` and the accompanying proposal. It describes the intended architecture, not an implemented deployment. Detailed normative requirements belong to the eleven capability specifications. Technical mechanisms that have not been verified for pinned versions remain provisional.

## Goals / Non-Goals

**Goals:** understand SpiceDB's evaluation and datastore architecture; establish verified transport security and file-based credentials; validate native authorization semantics and lifecycle reproducibility.

**Non-Goals:** AuthZEN, AgentNebula, OAuth/OIDC integration, real transactions, distributed SpiceDB clusters and production certification.

## Decisions

### D1 — Single-instance deployment with persistent PostgreSQL

```text
 Linux host: scripts and validation clients
       | HTTPS / gRPC TLS + caller credential
       v
 +---------------- Docker project network ----------------+
 | SpiceDB                                                |
 | API/authentication -> permission evaluation/dispatch   |
 |                         -> cache/datastore interface   |
 |                                     |                  |
 | Migration job ----------------------+                  |
 |                                     | PostgreSQL TLS   |
 |                                     | verify-full      |
 |                                     v                  |
 |                                PostgreSQL              |
 +-------------------------------------|------------------+
                                       v
                        SPICEDB_DATA/postgres
```

This is a logical component diagram, not a claim about exact internal package boundaries. The migration job is a separate one-shot service; it connects directly to PostgreSQL before the serving instance starts. PostgreSQL is not published to the host. SpiceDB APIs are restricted to local access. Docker networking is not a substitute for TLS.

PostgreSQL stores schema definitions, relationship tuples, caveat information and datastore revision metadata. SpiceDB interprets the schema and computes permissions; PostgreSQL is not the authorization policy engine. Persistent storage allows restart and revocation consistency testing. In-memory storage is rejected for this lab because it cannot demonstrate durability. A single instance avoids introducing cluster dispatch and its additional trust boundaries.

Owners: deployment, datastore, transport-security.

### D2 — Authorization evaluation and consistency

```text
 CheckPermission(subject, resource, permission, context)
       -> authenticate API caller
       -> select datastore revision according to consistency request
       -> resolve schema and permission expression
       -> evaluate relationship graph and applicable caveats
          (cache and datastore reads as needed)
       -> permission result and evaluation revision token
```

This is a conceptual flow; actual internal execution may be parallel or cached. A relationship write changes the authorization graph, while a schema write changes its interpretation. Revision tokens (ZedTokens) allow callers to request consistency relative to a known write. The lab will distinguish ordinary cached reads from checks requiring at least the write revision or fully consistent evaluation. Revocation tests must not assume every default-consistency read immediately sees a write. Exact API semantics will be verified in the datastore specification.

Example relationship graph:

```text
 hotel-agent -- organization --> travel
 travel     -- member -------> airline-agent
 travel     -- member -------> hotel-agent
```

A permission on hotel-agent can traverse its organization and evaluate whether airline-agent is a member. Cross-organization grants require explicit modeled relationships. This graph is illustrative, not the approved schema.

Owners: datastore, agent-authorization.

### D3 — User and contextual authorization

Travel Mobility and Inventory Replenishment are synthetic organizations. User A can purchase above USD 5000, User B can purchase up to USD 5000, User C cannot purchase. Amounts use integer cents and trusted fixture data. Search permission is separate from purchase permission.

```text
 Synthetic caller identity + acting user + resource + amount
                 |
          Validation client
            |             |
       Agent check     User purchase check
            |             | (including caveat)
            +------AND----+
                   |
              Final decision
```

The validation client is the enforcement point for this combined scenario, not a new service. An authenticated SpiceDB API caller is not automatically the user or agent represented in a relationship. No real identity provider is involved. Both checks must grant access; missing caveat context, errors or denial cannot grant access. The exact schema, input validation, revision coordination and combined check semantics are deferred to Iteration 5. Organization isolation is a modeled authorization property, not proof of administrative or physical tenant isolation.

Owners: agent-authorization, user-authorization, contextual-authorization.

### D4 — Trust boundaries and local PKI

| Path | Intended security | Verification |
|---|---|---|
| Client to SpiceDB HTTP | HTTPS and caller credential | Trusted CA and hostname |
| Client to SpiceDB gRPC | TLS and caller credential | Trusted CA and hostname |
| SpiceDB to PostgreSQL | TLS and database authentication | verify-full |
| Migration to PostgreSQL | TLS and database authentication | verify-full |
| Health/metrics/internal network paths | Verified TLS or disabled | Listener and connection audit |

Local CA signs separate server certificates with SANs matching actual connection names. Only public CA trust and required service-specific keys are provided to service containers; the CA signing key stays outside them. PostgreSQL must reject plaintext network connections, not merely rely on clients requesting TLS. Local Unix sockets are not network paths; their access must still be restricted. No insecure client flags or plaintext fallback are permitted. Negative tests intentionally attempt invalid connections without changing the security configuration.

Server TLS does not establish client mTLS or per-operation privileges. Native mTLS, credential scope, certificate rotation, HTTP-to-gRPC internal paths and auxiliary listeners require version-specific investigation. Unsupported mandatory requirements block approval rather than being silently relaxed.

Owners: transport-security, authentication.

### D5 — File-based configuration and secrets

```text
 Git: static templates + .env.example + scripts
                   |
            deploy functions
                   v
 External SPICEDB_HOME
   .env          -> non-secret values and file paths
   config/       -> generated configuration referencing files
   secrets/      -> dedicated credential files
   certs/        -> CA and service certificate/key files
   data/         -> PostgreSQL persistent state
   logs/ reports/ state/ tmp/ -> operational artifacts
```

The complete repository layout and runtime variables remain exactly as defined in `openspec/config.yaml`. Runtime data is not generated in Git. Docker-managed storage and host dependencies are tracked exceptions. The environment file discovery mechanism is unresolved; a common explicit env-file argument is a candidate, not an approved decision. Configuration must not embed secret values, including password-bearing DSNs. Secret-file support for both services and migrations must be verified before selecting a mechanism. No secret values in command arguments or silent environment-value fallback. Existing credentials are preserved on redeployment.

Owners: configuration, authentication, transport-security.

### D6 — Script orchestration and lifecycle

```text
 deploy.sh  -> prerequisites -> runtime initialization -> PKI/secrets
            -> configuration -> database -> migration -> SpiceDB readiness
 verify.sh  -> quality/security/deployment/authorization tests -> reports
 destroy.sh -> ownership and path checks -> confirmation -> stop/remove
            -> owned runtime and dependency cleanup -> final status
```

These are logical function responsibilities, not shell commands or implementation. All operational logic resides in functions, with documented file/function headers and reusable libraries in the approved paths. The three entry points share environment validation and error handling. ShellCheck and shfmt are quality gates. Deployment must preserve existing data and credentials. Verification uses controlled fixtures and must not accidentally destroy the active deployment; destructive lifecycle testing requires a separately controlled test context. Cleanup must preserve unrelated packages, shared resources and source files, and retain ownership evidence until cleanup succeeds. Package inventory format and safe dependency removal remain open.

Owners: scripting, deployment, validation, lifecycle.

## Risks / Trade-offs

- Native credential-file support may be insufficient: investigate before choosing any runtime loading mechanism; do not weaken the global secret contract.
- Auxiliary or internal listeners may lack required TLS: verify all network paths and disable unnecessary listeners; unresolved mandatory paths block approval.
- Shared API credentials may allow schema and relationship mutation: document actual privilege separation and local trust limits; no production readiness claim.
- Cached authorization may delay visibility of revocation: test explicit consistency semantics and record revision evidence.
- Bind mounts introduce filesystem ownership constraints: validate service UID/GID and permissions before startup; never broadly relax private key permissions.
- Host package removal can affect other workloads: track ownership and dependencies; preserve shared or pre-existing resources.
- Local performance results depend on workload and hardware: record conditions and avoid extrapolation.

## Migration Plan

No existing deployment migration is assumed. After baseline approval, initialize external runtime paths, generate PKI and credentials, start PostgreSQL, complete datastore migration, start SpiceDB and verify readiness. Load synthetic authorization fixtures only after security checks. Failed initialization stops dependent startup and preserves diagnostic evidence without secrets. Redeployment preserves persistent state; destructive cleanup is a separate confirmed operation. Version upgrades and rollback of datastore migrations are not assumed safe and require a separate approved change.

## Open Questions

| Question | Resolution iteration |
|---|---|
| Environment bootstrap, parsing, image/tool versions and configuration contract | 3 |
| Native secret-file support, database authentication and migration credentials | 4 |
| API privilege separation, mTLS, rotation, internal and auxiliary TLS paths | 4 |
| Datastore revision and consistency API details | 4 |
| Exact relationship schema, cross-organization grants and combined check semantics | 5 |
| Performance workload, acceptance thresholds, lifecycle test isolation and cleanup inventory | 6 |

## Technical reference register

These are official documentation entry points for subsequent version-specific verification; they are not evidence of a completed technical audit in this iteration.

- SpiceDB architecture and concepts: https://authzed.com/docs/spicedb/concepts/overview
- SpiceDB schema: https://authzed.com/docs/spicedb/concepts/schema
- SpiceDB commands: https://authzed.com/docs/spicedb/concepts/commands
- SpiceDB consistency: https://authzed.com/docs/spicedb/concepts/consistency
- PostgreSQL client TLS: https://www.postgresql.org/docs/current/libpq-ssl.html
- PostgreSQL server TLS: https://www.postgresql.org/docs/current/ssl-tcp.html
- OpenSpec: https://github.com/Fission-AI/OpenSpec

## Review status

Iteration 2 draft. No code or deployment generated. All decisions remain subject to user review and final baseline approval. Later iterations refine this design with verified version-specific evidence; changes to approved constraints require explicit approval.
