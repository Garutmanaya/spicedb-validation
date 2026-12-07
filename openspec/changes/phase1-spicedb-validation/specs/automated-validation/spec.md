# Spec Delta

## Purpose

Provide repeatable verification of the standalone environment, authorization behavior and security controls, with recorded evidence and configurable performance measurements.

## ADDED Requirements

### Requirement: Verification entry point

`verify.sh` SHALL execute applicable acceptance scenarios through the approved validation scripts and propagate failures as specified in Failure propagation.

#### Scenario: Complete run

- **WHEN** verification completes
- **THEN** each applicable scenario has a recorded result

#### Scenario: Failed check

- **WHEN** a mandatory scenario fails or is blocked
- **THEN** verification returns nonzero

### Requirement: Requirement coverage

Verification reports SHALL expose coverage and unresolved checks according to `docs/standards/testing-standards.md`.

#### Scenario: Coverage audit

- **WHEN** the acceptance report is reviewed
- **THEN** every mandatory requirement has evidence or an explicit unresolved status

### Requirement: Security verification

Verification SHALL cover secure-communication and api-authentication requirements, including negative certificate, plaintext, authentication and secret exposure checks, without weakening the active deployment.

#### Scenario: Negative checks

- **WHEN** invalid connections and credentials are tested
- **THEN** the expected rejection is recorded and normal security settings remain unchanged

### Requirement: Authorization fixtures

Verification SHALL use synthetic fixtures and cover agent, user, contextual authorization and authorization-consistency scenarios without modifying unrelated relationships.

#### Scenario: Authorization matrix

- **WHEN** the fixture suite runs
- **THEN** allow, deny, boundary, missing-context and revocation outcomes match their specifications

#### Scenario: Tenant isolation

- **WHEN** unrelated organization identities are evaluated
- **THEN** unauthorized cross-organization access is denied

### Requirement: Evidence

Verification SHALL produce reports under `SPICEDB_REPORTS` using the evidence contract in `docs/standards/testing-standards.md`.

#### Scenario: Report inspection

- **WHEN** verification finishes
- **THEN** the report contains reproducible evidence and no credential values

### Requirement: Performance baseline

Verification SHALL measure permission-check latency and throughput using an environment-configured workload, recording dataset size, concurrency, consistency mode, warmup, duration, hardware, error rate and latency percentiles. No numerical acceptance threshold is implied until approved.

#### Scenario: Benchmark

- **WHEN** the configured workload completes
- **THEN** throughput, p50, p95, p99 latency and errors are recorded with workload conditions

#### Scenario: Invalid workload

- **WHEN** benchmark configuration is missing or invalid
- **THEN** the benchmark fails explicitly rather than using silent defaults

### Requirement: Test isolation

Verification SHALL reject overlapping test instances and preserve the active deployment according to the isolation conventions in `docs/standards/testing-standards.md`.

#### Scenario: Isolation failure

- **WHEN** a test instance overlaps active resources
- **THEN** the destructive test is rejected before mutation

#### Scenario: Isolated run

- **WHEN** lifecycle verification completes
- **THEN** the active deployment remains intact and test-owned resources are removed

### Requirement: Final acceptance

Verification SHALL report acceptance status according to the acceptance criteria in `docs/standards/testing-standards.md`.

#### Scenario: Blocked acceptance

- **WHEN** a mandatory check is unresolved or a deviation lacks approval
- **THEN** final acceptance is withheld

### Requirement: Failure propagation

Verification SHALL propagate required operation failures and record expected negative-test outcomes in accordance with the applicable shell and testing standards.

#### Scenario: Command failure

- **WHEN** a required operation fails
- **THEN** the script reports failure and does not continue dependent operations

#### Scenario: Expected negative test

- **WHEN** a validation scenario expects a command to fail
- **THEN** the failure is handled explicitly and the scenario records its result

### Requirement: Quality gates

Verification evidence SHALL include quality-gate results and approved exceptions according to `docs/standards/testing-standards.md`.

#### Scenario: Quality validation

- **WHEN** the complete shell source tree is checked
- **THEN** both checks pass or an approved exception is recorded
