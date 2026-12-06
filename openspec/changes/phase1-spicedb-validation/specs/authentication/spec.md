## Purpose

Authenticate API callers and protect credentials.

## ADDED Requirements

### Requirement: Secret generation Secret generation

Scripts SHALL generate cryptographically secure credentials into dedicated files under SPICEDB_SECRETS with restrictive permissions and preserve existing credentials.

#### Scenario: Fresh deployment

- **WHEN** credentials do not exist
- **THEN** secure files are created

#### Scenario: Redeployment

- **WHEN** valid credentials exist
- **THEN** their contents remain unchanged


### Requirement: File-based credentials File-based credentials

Services SHALL prefer file-based credentials. OVR-001 permits approved process-local environment delivery of the SpiceDB API key from a secret file. PostgreSQL password delivery SHALL use PGPASSFILE, subject to runtime verification. File references applies to persisted configuration; secret-bearing command arguments and persisted DSNs remain prohibited.

#### Scenario: Credential inspection

- **WHEN** deployment and client invocation are inspected
- **THEN** no secret values appear in arguments or configuration

#### Scenario: Unsupported mechanism

- **WHEN** the selected version cannot consume credentials under these constraints
- **THEN** implementation is blocked until OVR-001 is verified and explicitly approved

#### Scenario: Approved exception

- **WHEN** OVR-001 is approved and native file loading is unavailable
- **THEN** credentials originate in dedicated files and no secret values appear in persisted configuration, arguments or retained output


### Requirement: Secret access Secret access

Only required secret files SHALL be accessible to each service or client; mounts SHALL be read-only where applicable.

#### Scenario: Access inspection

- **WHEN** file permissions and mounts are inspected
- **THEN** unnecessary credentials are inaccessible


### Requirement: API authentication API authentication

Protected REST and gRPC operations SHALL require valid API credentials independently of the subject represented in an authorization request.

#### Scenario: Valid credential

- **WHEN** a trusted client supplies a valid credential
- **THEN** the protected API accepts authentication

#### Scenario: Invalid credential

- **WHEN** a protected operation is called with missing or incorrect credentials
- **THEN** the request is rejected


### Requirement: Administrative access Administrative access

Direct API access SHALL be limited to trusted lab clients. Administrative and evaluation privilege separation SHALL be verified; a shared privileged credential SHALL NOT be represented as evaluation-only.

#### Scenario: Privilege assessment

- **WHEN** schema writes, relationship writes and permission checks are tested with configured credentials
- **THEN** actual privileges are recorded and unsupported separation is identified


### Requirement: Secret leakage prevention Secret leakage prevention

Secrets SHALL NOT appear in logs, reports, tracing, version control or shell tracing.

#### Scenario: Evidence inspection

- **WHEN** deployment and validation complete
- **THEN** credential values are absent from retained output


### Requirement: Security capability verification Security capability verification

Native credential-file support, client mTLS and credential rotation SHALL be verified for pinned versions; unsupported mandatory capabilities SHALL block approval.

#### Scenario: Capability review

- **WHEN** version-specific documentation and tests are reviewed
- **THEN** supported mechanisms and unresolved constraints are recorded without claiming unsupported features
