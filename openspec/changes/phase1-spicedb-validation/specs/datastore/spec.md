## Purpose

Persist authorization state and define consistency guarantees.

## ADDED Requirements

### Requirement: Persistent PostgreSQL Persistent PostgreSQL

SpiceDB SHALL use PostgreSQL with project-owned bind-mounted storage under SPICEDB_DATA; in-memory fallback SHALL NOT be permitted.

#### Scenario: Storage inspection

- **WHEN** the deployment is running
- **THEN** the configured datastore is PostgreSQL and its data mount matches the runtime contract


### Requirement: Migration compatibility Migration compatibility

Datastore migrations SHALL match the pinned SpiceDB server version and complete before server startup as required by DEP migration ordering.

#### Scenario: Migration failure

- **WHEN** initialization fails
- **THEN** SpiceDB does not become ready


### Requirement: Database access Database access

PostgreSQL SHALL use dedicated authenticated database access with privileges limited to required runtime and migration operations; Database transport and File-based credentials apply.

#### Scenario: Access review

- **WHEN** database roles and authentication rules are inspected
- **THEN** required privileges are documented and unrelated access is denied


### Requirement: Persistence Persistence

Schema and relationship data SHALL survive service and database restarts without reinitialization or silent overwrite.

#### Scenario: Restart

- **WHEN** known authorization data is written and services restart
- **THEN** the same schema, relationships and expected decisions remain available


### Requirement: Explicit consistency Explicit consistency

Authorization validation SHALL select consistency explicitly. Freshness-sensitive checks SHALL use fully_consistent or at_least_as_fresh with the relevant write ZedToken.

#### Scenario: Read after write

- **WHEN** a relationship is written and a check requests at least its returned revision
- **THEN** the check reflects that write or a newer revision


### Requirement: Revocation consistency Revocation consistency

Revocation tests SHALL use a check started after successful deletion with fully_consistent or at_least_as_fresh using the deletion token; cached minimum-latency reads SHALL NOT establish immediate revocation.

#### Scenario: Revoked relationship

- **WHEN** the sole granting relationship is deleted and a freshness-sensitive check is issued
- **THEN** the permission is denied


### Requirement: Datastore failure Datastore failure

Datastore errors and unavailable freshness guarantees SHALL NOT be interpreted as authorization grants.

#### Scenario: Database unavailable

- **WHEN** a freshness-sensitive check cannot obtain required datastore state
- **THEN** the validation client records failure and denies execution


### Requirement: Revision handling Revision handling

Revision retention and supported consistency modes SHALL be documented for pinned versions; expired snapshot requests SHALL be handled as errors, not grants.

#### Scenario: Expired snapshot

- **WHEN** a check requests a revision outside retention
- **THEN** the error is recorded and no authorization grant is produced
