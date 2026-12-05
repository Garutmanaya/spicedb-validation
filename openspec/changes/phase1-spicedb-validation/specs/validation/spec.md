# Validation

## Purpose

Define automated acceptance checks and evidence.

## ADDED Requirements

### Requirement: VAL-001 Verification entry point

verify.sh SHALL execute the applicable acceptance scenarios through the approved validation scripts and report failures with a nonzero exit status.

#### Scenario: Complete run

- **WHEN** verification completes
- **THEN** each applicable scenario has a recorded result

#### Scenario: Failed check

- **WHEN** a mandatory scenario fails
- **THEN** verification returns nonzero

### Requirement: VAL-002 Requirement coverage

Every mandatory requirement SHALL map to an automated test or documented inspection. Skipped or blocked mandatory checks SHALL prevent final acceptance.

#### Scenario: Coverage audit

- **WHEN** the acceptance report is reviewed
- **THEN** every mandatory requirement has evidence or an explicit unresolved status

### Requirement: VAL-003 Security verification

Verification SHALL cover TLS and SEC requirements, including negative certificate, plaintext, authentication and secret exposure checks, without weakening the active deployment.

#### Scenario: Negative checks

- **WHEN** invalid connections and credentials are tested
- **THEN** the expected rejection is recorded and normal security settings remain unchanged

### Requirement: VAL-004 Authorization fixtures

Verification SHALL use synthetic fixtures and cover AG, UA, CT and DS authorization and consistency scenarios without modifying unrelated relationships.

#### Scenario: Authorization matrix

- **WHEN** the fixture suite runs
- **THEN** allow, deny, boundary, missing-context and revocation outcomes match their specifications

#### Scenario: Tenant isolation

- **WHEN** unrelated organization identities are evaluated
- **THEN** unauthorized cross-organization access is denied

### Requirement: VAL-005 Evidence

Reports SHALL reside under SPICEDB_REPORTS and record requirement IDs, scenario names, expected and actual outcomes, status, timestamps and component versions without secrets.

#### Scenario: Report inspection

- **WHEN** verification finishes
- **THEN** the report contains reproducible evidence and no credential values

### Requirement: VAL-006 Performance baseline

Verification SHALL measure permission-check latency and throughput using an environment-configured workload, recording dataset size, concurrency, consistency mode, warmup, duration, hardware, error rate and latency percentiles. No numerical acceptance threshold is implied until approved.

#### Scenario: Benchmark

- **WHEN** the configured workload completes
- **THEN** throughput, p50, p95, p99 latency and errors are recorded with workload conditions

#### Scenario: Invalid workload

- **WHEN** benchmark configuration is missing or invalid
- **THEN** the benchmark fails explicitly rather than using silent defaults

### Requirement: VAL-007 Test isolation

Destructive lifecycle and disruptive security tests SHALL use an explicitly isolated project instance with distinct runtime paths, Compose identity and ports. Verification SHALL preserve the active deployment.

#### Scenario: Isolation failure

- **WHEN** a test instance overlaps active resources
- **THEN** the destructive test is rejected before mutation

#### Scenario: Isolated run

- **WHEN** lifecycle verification completes
- **THEN** the active deployment remains intact and test-owned resources are removed

### Requirement: VAL-008 Final acceptance

Acceptance SHALL require successful mandatory scenarios, SH-009 quality gates, complete traceability and no unapproved deviations.

#### Scenario: Blocked acceptance

- **WHEN** a mandatory check is unresolved or a deviation lacks approval
- **THEN** final acceptance is withheld
