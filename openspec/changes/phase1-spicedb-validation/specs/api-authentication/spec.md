# Spec Delta

## Purpose

Authenticate API callers, protect credentials and verify the privileges granted to authenticated clients.

## ADDED Requirements

### Requirement: Credential initialization

Deployment SHALL generate and preserve credentials according to `docs/standards/security-standards.md`.

#### Scenario: Fresh deployment

- **WHEN** required credentials do not exist
- **THEN** cryptographically secure credentials are created in dedicated files under `SPICEDB_SECRETS` with restrictive permissions

#### Scenario: Redeployment

- **WHEN** valid credentials already exist
- **THEN** their contents remain unchanged

### Requirement: Credential delivery

Services SHALL use file-based credentials or the explicitly approved delivery mechanisms defined in the security standards. Persisted configuration SHALL reference credential files rather than secret values.

#### Scenario: Configuration inspection

- **WHEN** environment files, the tracked template, generated configuration, DSNs and command arguments are inspected
- **THEN** no secret values are present

#### Scenario: Approved API key delivery

- **WHEN** native credential-file loading is unavailable and the approved OVR-001 exception is used
- **THEN** the SpiceDB API key is loaded from its dedicated file into the server process environment without exposure in persisted configuration, arguments or retained output

#### Scenario: Database credential delivery

- **WHEN** PostgreSQL migration and server clients connect using the configured password file
- **THEN** authentication succeeds using `PGPASSFILE` and a password-free DSN

#### Scenario: Unsupported credential mechanism

- **WHEN** a required credential mechanism is unsupported by the selected version and no approved alternative exists
- **THEN** implementation is blocked pending explicit approval

### Requirement: Credential isolation

Services and clients SHALL have access only to required credential files, with read-only mounts where applicable.

#### Scenario: Access inspection

- **WHEN** file permissions and service mounts are inspected
- **THEN** unnecessary credentials are inaccessible

### Requirement: API caller authentication

Protected REST and gRPC operations SHALL require valid API credentials independently of the agent or user identity represented in an authorization request.

#### Scenario: Valid credential

- **WHEN** a trusted client supplies a valid API credential
- **THEN** API authentication succeeds

#### Scenario: Missing credential

- **WHEN** a protected operation is called without credentials
- **THEN** the request is rejected

#### Scenario: Invalid credential

- **WHEN** a protected operation is called with incorrect credentials
- **THEN** the request is rejected

### Requirement: API privilege verification

Direct API access SHALL be restricted to trusted lab clients. Administrative and evaluation privileges SHALL be verified without representing a shared privileged credential as evaluation-only.

#### Scenario: Privilege assessment

- **WHEN** schema writes, relationship writes and permission checks are tested with configured credentials
- **THEN** actual privileges and unsupported privilege separation are recorded

### Requirement: Credential leakage prevention

Credential values SHALL NOT appear in logs, reports, tracing, version control or shell tracing.

#### Scenario: Evidence inspection

- **WHEN** deployment and validation output and retained artifacts are inspected
- **THEN** credential values are absent

### Requirement: Authentication capability verification

Validation SHALL report the actual support for native credential-file loading, client mTLS and credential rotation for the pinned versions. Unsupported mandatory mechanisms SHALL block acceptance unless an alternative is explicitly approved.

#### Scenario: Capability review

- **WHEN** version-specific documentation and validation evidence are reviewed
- **THEN** each mechanism is recorded as supported, unsupported or unresolved, with evidence; unsupported mandatory mechanisms without an approved alternative block acceptance
