# Transport Security

## Purpose

Protect all service network connections.

## ADDED Requirements

### Requirement: TLS-001 Native API TLS

SpiceDB SHALL expose HTTPS and gRPC over native TLS; clients SHALL verify the CA chain and endpoint identity.

#### Scenario: Trusted endpoints

- **WHEN** a client uses the trusted CA and matching hostname on either API
- **THEN** the authenticated request succeeds

#### Scenario: Plaintext

- **WHEN** a client attempts plaintext HTTP or gRPC
- **THEN** the connection fails

### Requirement: TLS-002 Local PKI

Deployment SHALL generate a local CA and separate service certificates with SANs matching configured connection names; certificate validity and paths SHALL be configurable.

#### Scenario: Certificate inspection

- **WHEN** certificates are generated
- **THEN** their chains, SANs and validity match the configuration

### Requirement: TLS-003 Database transport

All network database clients, including migration and readiness clients, SHALL use sslmode=verify-full with the local CA; PostgreSQL SHALL reject non-TLS network connections.

#### Scenario: Verified connection

- **WHEN** each database client connects
- **THEN** TLS is active and chain and hostname verification are configured

#### Scenario: Plaintext database

- **WHEN** a client attempts a non-TLS network connection
- **THEN** PostgreSQL rejects it

### Requirement: TLS-004 Certificate rejection

Clients SHALL reject untrusted, expired or hostname-mismatched server certificates without fallback.

#### Scenario: Invalid peer

- **WHEN** each invalid certificate case is tested against each applicable API and database client
- **THEN** the connection fails before application authentication

### Requirement: TLS-005 Auxiliary communications

All auxiliary network listeners and internal service connections SHALL use verified TLS or be disabled; unused dispatch, metrics and telemetry SHALL be disabled where supported.

#### Scenario: Listener inventory

- **WHEN** the deployment is inspected and probed
- **THEN** no plaintext service listener or internal network connection remains

### Requirement: TLS-006 Key isolation

Private keys SHALL have restrictive ownership and permissions; service containers SHALL receive only required keys and trust certificates, never the CA private key.

#### Scenario: Mount inspection

- **WHEN** service mounts and permissions are inspected
- **THEN** only required files are accessible and the CA key is absent

### Requirement: TLS-007 Certificate lifecycle

Redeployment SHALL preserve valid certificates; expired or invalid certificates SHALL block readiness. Rotation and reload behavior SHALL be documented for the pinned versions.

#### Scenario: Repeated deployment

- **WHEN** valid certificates already exist
- **THEN** their fingerprints remain unchanged

#### Scenario: Invalid certificate

- **WHEN** a required certificate is expired
- **THEN** deployment fails or requires an explicitly approved renewal operation
