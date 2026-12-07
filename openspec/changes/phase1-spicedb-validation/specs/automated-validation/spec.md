# Spec Delta

## Purpose

Provide repeatable verification of the standalone environment, authorization behavior and security controls, with recorded evidence and configurable performance measurements.

## ADDED Requirements

### Requirement: Verification entry point

verify.sh SHALL execute the applicable acceptance scenarios through the approved validation scripts and report failures with a nonzero exit status.

#### Scenario: Complete run

- **WHEN** verification completes
- **THEN** each applicable scenario has a recorded result

#### Scenario: Failed check

- **WHEN** a mandatory scenario fails or is blocked
- **THEN** verification returns nonzero

### Requirement: Requirement coverage

Every mandatory requirement SHALL map to an automated test or documented inspection. Skipped or blocked mandatory checks SHALL prevent final acceptance.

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

Reports SHALL reside under SPICEDB_REPORTS and record requirement names, scenario names, expected and actual outcomes, status, timestamps and component versions without secrets.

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

Destructive lifecycle and disruptive security tests SHALL use an explicitly isolated project instance with distinct runtime paths, Compose identity and ports. Verification SHALL preserve the active deployment.

#### Scenario: Isolation failure

- **WHEN** a test instance overlaps active resources
- **THEN** the destructive test is rejected before mutation

#### Scenario: Isolated run

- **WHEN** lifecycle verification completes
- **THEN** the active deployment remains intact and test-owned resources are removed

### Requirement: Final acceptance

Acceptance SHALL require successful mandatory scenarios, quality gates, complete traceability and no unapproved deviations.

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

Verification evidence SHALL record the outcome of the shell quality gates defined in `docs/standards/shell-coding-standards.md`, including any approved exceptions.

#### Scenario: Quality validation

- **WHEN** the complete shell source tree is checked
- **THEN** both checks pass or an approved exception is recorded
