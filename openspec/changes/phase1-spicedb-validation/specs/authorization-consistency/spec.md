# Spec Delta

## Purpose

Ensure authorization decisions respect required datastore revisions, reflect relationship revocations and fail closed when consistency cannot be established.

## ADDED Requirements

### Requirement: Explicit consistency

Authorization validation SHALL select consistency explicitly. Freshness-sensitive checks SHALL use fully_consistent or at_least_as_fresh with the relevant write ZedToken.

#### Scenario: Read after write

- **WHEN** a relationship is written and a check requests at least its returned revision
- **THEN** the check reflects that write or a newer revision

#### Scenario: Fully consistent check

- **WHEN** a relationship write completes before a check explicitly requests `fully_consistent`
- **THEN** the check reflects the completed write or a newer revision

### Requirement: Revocation consistency

Revocation tests SHALL use a check started after successful deletion with fully_consistent or at_least_as_fresh using the deletion token; cached minimum-latency reads SHALL NOT establish immediate revocation.

#### Scenario: Revoked relationship

- **WHEN** the sole granting relationship is deleted and a freshness-sensitive check is issued
- **THEN** the permission is denied

### Requirement: Datastore failure

Datastore errors and unavailable freshness guarantees SHALL NOT be interpreted as authorization grants.

#### Scenario: Database unavailable

- **WHEN** a freshness-sensitive check cannot obtain required datastore state
- **THEN** the validation client records failure and denies execution

### Requirement: Revision handling

Revision retention and supported consistency modes SHALL be documented for pinned versions; expired snapshot requests SHALL be handled as errors, not grants.

#### Scenario: Expired snapshot

- **WHEN** a check requests a revision outside retention
- **THEN** the error is recorded and no authorization grant is produced
