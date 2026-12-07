# Spec Delta

## Purpose

Preserve authorization schemas and relationships across service restarts and redeployment using a persistent, compatible and access-controlled datastore.

## ADDED Requirements

### Requirement: Persistent authorization storage

SpiceDB SHALL use PostgreSQL with project-owned bind-mounted storage under `SPICEDB_DATA`. In-memory fallback SHALL NOT be permitted.

#### Scenario: Storage inspection

- **WHEN** the deployment is running
- **THEN** the configured datastore is PostgreSQL and its data mount matches the runtime contract

### Requirement: Migration compatibility

Datastore migrations SHALL use the same pinned SpiceDB version as the authorization server. Startup ordering SHALL follow the standalone-deployment specification.

#### Scenario: Migration version inspection

- **WHEN** the migration and server configurations are inspected
- **THEN** both use the same pinned SpiceDB version

### Requirement: Restricted database access

PostgreSQL SHALL require dedicated authenticated database access with privileges limited to required runtime and migration operations. Transport and credential handling SHALL follow the secure-communication and api-authentication specifications.

#### Scenario: Access review

- **WHEN** database roles and authentication rules are inspected
- **THEN** required privileges are documented and unrelated access is denied

#### Scenario: Unauthorized database operation

- **WHEN** the configured runtime role attempts a database operation outside its required privileges
- **THEN** PostgreSQL rejects the operation

### Requirement: Authorization data preservation

Authorization schemas and relationships SHALL survive service and database restarts and repeated deployment without reinitialization or silent overwrite.

#### Scenario: Service and database restart

- **WHEN** known authorization data is written and the services and database restart
- **THEN** the same schema, relationships and expected authorization decisions remain available

#### Scenario: Repeated deployment

- **WHEN** deployment runs again with unchanged configuration and existing authorization data
- **THEN** the existing schema and relationships remain unchanged
