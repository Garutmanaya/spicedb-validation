# Deployment

## Purpose

Define reproducible local deployment and service readiness.

## ADDED Requirements

### Requirement: DEP-001 Compose deployment

The deployment SHALL run standalone SpiceDB and PostgreSQL on a local Linux host using Docker Compose.

#### Scenario: Clean deployment

- **WHEN** deployment runs with valid configuration
- **THEN** both services become ready and SpiceDB uses PostgreSQL

### Requirement: DEP-002 Pinned versions

All container images and project-installed tool versions SHALL be explicitly pinned and documented with supported prerequisite versions.

#### Scenario: Version inspection

- **WHEN** deployment configuration is inspected
- **THEN** no floating image tags or unpinned project-installed tools are present

### Requirement: DEP-003 Prerequisite checks

Deployment SHALL check required tools, supported versions and Docker access before starting services.

#### Scenario: Missing prerequisite

- **WHEN** a required tool is absent or incompatible
- **THEN** deployment reports the prerequisite and does not start services until it is satisfied

#### Scenario: Existing prerequisites

- **WHEN** required tools are already installed and compatible
- **THEN** deployment reuses them without reinstalling them

### Requirement: DEP-004 Migration ordering

SpiceDB SHALL start only after PostgreSQL is ready and datastore migration succeeds.

#### Scenario: Failed migration

- **WHEN** migration exits unsuccessfully
- **THEN** SpiceDB does not start and deployment returns failure

### Requirement: DEP-005 Readiness

Deployment SHALL report success only when required services pass readiness checks within configured timeouts.

#### Scenario: Readiness timeout

- **WHEN** a required service never becomes ready
- **THEN** deployment exits nonzero with a diagnostic

### Requirement: DEP-006 Repeatable deployment

Redeployment SHALL preserve existing persistent data and credentials and avoid duplicate project resources.

#### Scenario: Repeated deployment

- **WHEN** deployment runs twice with unchanged configuration
- **THEN** the existing data and credentials remain unchanged and no duplicate resources exist

### Requirement: DEP-007 Local network exposure

PostgreSQL SHALL have no published host port; SpiceDB client API ports SHALL be bound to configured loopback addresses.

#### Scenario: Inspect published ports

- **WHEN** the stack is running
- **THEN** only configured loopback API ports are published and PostgreSQL has no host port
