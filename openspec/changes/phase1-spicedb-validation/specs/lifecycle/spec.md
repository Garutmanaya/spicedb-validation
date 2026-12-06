## Purpose

Define safe deployment ownership and cleanup.

## ADDED Requirements

### Requirement: Ownership inventory Ownership inventory

Deployment SHALL record pre-existing resources and project-created resources under SPICEDB_STATE, including Docker resources, runtime paths and installed packages with installation provenance. Ownership records SHALL survive partial deployment failures.

#### Scenario: Partial deployment

- **WHEN** deployment fails after creating resources
- **THEN** the inventory identifies resources created before failure


### Requirement: Destruction confirmation Destruction confirmation

destroy.sh SHALL validate paths and ownership and present the cleanup scope before requiring explicit confirmation. Missing confirmation SHALL prevent destructive changes.

#### Scenario: Declined cleanup

- **WHEN** confirmation is declined or unavailable
- **THEN** no destructive action occurs


### Requirement: Docker cleanup Docker cleanup

Destruction SHALL remove project-owned containers, networks, volumes and exclusively owned images without global pruning or removal of shared resources.

#### Scenario: Shared image

- **WHEN** an image is used by another project
- **THEN** cleanup retains the image and reports the reason


### Requirement: Runtime cleanup Runtime cleanup

Destruction SHALL remove owned generated files and persistent data under validated SPICEDB_HOME paths, preserving source files, unrelated files and external user-provided configuration. Inventory SHALL be removed only after cleanup succeeds.

#### Scenario: Unsafe path

- **WHEN** a target escapes the approved runtime root
- **THEN** cleanup rejects the target

#### Scenario: Owned runtime

- **WHEN** confirmed cleanup succeeds
- **THEN** owned runtime artifacts are absent and unrelated files remain


### Requirement: Dependency cleanup Dependency cleanup

Destruction SHALL remove packages installed exclusively by the project only when ownership and dependency safety are established. Pre-existing or shared packages SHALL be retained and reported.

#### Scenario: Package ownership

- **WHEN** cleanup encounters a pre-existing or shared package
- **THEN** the package remains installed

#### Scenario: Exclusive package

- **WHEN** a project-installed package is proven safe to remove
- **THEN** the package is removed


### Requirement: Failure recovery Failure recovery

Cleanup SHALL report failures and retained resources, return nonzero for incomplete mandatory cleanup and retain ownership evidence for retry.

#### Scenario: Removal failure

- **WHEN** a resource cannot be removed
- **THEN** cleanup reports the failure and preserves retry information


### Requirement: Repeatable lifecycle Repeatable lifecycle

Deployment and destruction SHALL support repeated execution; restart SHALL preserve data and credentials, and clean redeployment SHALL succeed after destruction.

#### Scenario: Repeat destruction

- **WHEN** cleanup is repeated after successful destruction
- **THEN** no unrelated resource is modified

#### Scenario: Redeployment

- **WHEN** a clean deployment follows successful destruction
- **THEN** readiness and acceptance checks succeed
