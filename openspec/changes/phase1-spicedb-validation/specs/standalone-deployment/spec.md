# Spec Delta

## Purpose

Provide repeatable local deployment, external configuration, service readiness and ownership-aware removal of the standalone validation environment.

## ADDED Requirements

### Requirement: Compose deployment

The deployment SHALL run standalone SpiceDB and PostgreSQL on a local Linux host using Docker Compose.

#### Scenario: Clean deployment

- **WHEN** deployment runs with valid configuration
- **THEN** both services become ready and SpiceDB uses PostgreSQL

### Requirement: Pinned versions

Deployment SHALL use the pinned images and tool versions defined by the applicable engineering standards and documented configuration.

#### Scenario: Version inspection

- **WHEN** deployment configuration is inspected
- **THEN** no floating image tags or unpinned project-installed tools are present

### Requirement: Prerequisite checks

Deployment SHALL check required tools, supported versions and Docker access before starting services.

#### Scenario: Missing prerequisite

- **WHEN** a required tool is absent or incompatible
- **THEN** deployment reports the prerequisite and does not start services until it is satisfied

#### Scenario: Existing prerequisites

- **WHEN** required tools are already installed and compatible
- **THEN** deployment reuses them without reinstalling them

#### Scenario: Docker access unavailable

- **WHEN** the caller cannot access Docker
- **THEN** deployment reports the failure and does not start services

### Requirement: Migration ordering

SpiceDB SHALL start only after PostgreSQL is ready and datastore migration succeeds.

#### Scenario: Failed migration

- **WHEN** migration exits unsuccessfully
- **THEN** SpiceDB does not start and deployment returns failure

#### Scenario: Successful ordered startup

- **WHEN** PostgreSQL becomes ready and migration succeeds
- **THEN** SpiceDB starts only after both conditions are satisfied

### Requirement: Readiness

Deployment SHALL report success only when required services pass readiness checks within configured timeouts.

#### Scenario: Readiness timeout

- **WHEN** a required service never becomes ready
- **THEN** deployment exits nonzero with a diagnostic

### Requirement: Repeatable deployment

Redeployment SHALL avoid duplicate project resources and satisfy data preservation in `authorization-persistence` and credential preservation in `api-authentication`.

#### Scenario: Repeated deployment

- **WHEN** deployment runs twice with unchanged configuration
- **THEN** the existing data and credentials remain unchanged and no duplicate resources exist

### Requirement: Execution guide

README.md SHALL provide concise configuration and execution instructions for deploy.sh, verify.sh and destroy.sh.

#### Scenario: Documented workflow

- **WHEN** a user follows the README on a supported host
- **THEN** the three entry points can be invoked without manually running internal scripts

### Requirement: External environment file

All entry points SHALL use the same explicitly supplied external .env file through a --env-file argument.

#### Scenario: Missing environment file

- **WHEN** an entry point is invoked without a readable environment file
- **THEN** it exits nonzero before mutating resources

### Requirement: Configuration contract

The tracked `.env.example` SHALL expose every required deployment variable according to `docs/standards/project-structure.md`.

#### Scenario: Contract review

- **WHEN** Compose and scripts are inspected
- **THEN** every configurable deployment parameter is declared in .env.example

### Requirement: Safe configuration parsing

Environment loading SHALL accept only the documented assignment and variable-reference syntax, without executing shell code or accepting duplicate or unknown project keys.

#### Scenario: Executable input

- **WHEN** the environment file contains command substitution or shell commands
- **THEN** loading fails without executing the input

#### Scenario: Duplicate key

- **WHEN** the environment file repeats a project key
- **THEN** loading rejects the file

#### Scenario: Variable references

- **WHEN** a quoted runtime path references HOME or an earlier declared variable
- **THEN** the reference resolves without shell execution

#### Scenario: Unknown key

- **WHEN** the environment file contains an unknown project key
- **THEN** loading rejects the file before mutation

### Requirement: Required values

Required deployment values SHALL be validated before mutation and resolved according to the configuration conventions in `docs/standards/project-structure.md`.

#### Scenario: Invalid configuration

- **WHEN** a required value is absent or a port is invalid
- **THEN** execution fails before creating or changing resources

### Requirement: Runtime directory contract

Deployment SHALL create the configured runtime directories and keep generated artifacts and active configuration outside the repository according to `docs/standards/project-structure.md`.

#### Scenario: Runtime initialization

- **WHEN** deployment initializes a fresh runtime home
- **THEN** all configured directories are created outside the repository

#### Scenario: Repository comparison

- **WHEN** deployment and verification complete
- **THEN** no generated files or unauthorized paths appear in the repository

### Requirement: Path containment

Runtime paths SHALL be validated canonically before creation or deletion; unsafe roots, repository paths and escaping symlinks SHALL be rejected.

#### Scenario: Escaping path

- **WHEN** a configured runtime subdirectory resolves outside SPICEDB_HOME
- **THEN** execution fails without modifying the target

#### Scenario: Repository path

- **WHEN** SPICEDB_HOME resolves inside the repository
- **THEN** execution fails before mutation

#### Scenario: Unsafe root

- **WHEN** SPICEDB_HOME resolves to the filesystem root or the user home itself
- **THEN** execution fails before mutation

### Requirement: Consistent variable resolution

Scripts and Compose SHALL use identical resolved deployment values from the selected environment file; inherited environment values SHALL NOT silently override them.

#### Scenario: Conflicting environment

- **WHEN** a shell variable conflicts with the selected file
- **THEN** the file value is used consistently or execution rejects the conflict

### Requirement: Runtime path argument handling

Scripts SHALL handle valid runtime paths containing spaces without unintended argument expansion.

#### Scenario: Input with spaces

- **WHEN** a valid runtime path contains spaces
- **THEN** the path is handled as a single argument without unintended expansion

### Requirement: Ownership inventory

Deployment SHALL record pre-existing resources and project-created resources under SPICEDB_STATE, including Docker resources, runtime paths and installed packages with installation provenance. Ownership records SHALL survive partial deployment failures.

#### Scenario: Partial deployment

- **WHEN** deployment fails after creating resources
- **THEN** the inventory identifies resources created before failure

### Requirement: Destruction confirmation

destroy.sh SHALL validate paths and ownership and present the cleanup scope before requiring explicit confirmation. Missing confirmation SHALL prevent destructive changes.

#### Scenario: Declined cleanup

- **WHEN** confirmation is declined or unavailable
- **THEN** no destructive action occurs

### Requirement: Docker cleanup

Destruction SHALL remove project-owned containers, networks, volumes and exclusively owned images without global pruning or removal of shared resources.

#### Scenario: Shared image

- **WHEN** an image is used by another project
- **THEN** cleanup retains the image and reports the reason

#### Scenario: Owned resources

- **WHEN** confirmed cleanup runs with exclusively owned Docker resources
- **THEN** owned containers, networks, volumes and exclusively owned images are removed without global pruning

### Requirement: Runtime cleanup

Destruction SHALL remove owned generated files and persistent data subject to the Path containment requirement, preserving source files, unrelated files and external user-provided configuration. Inventory SHALL be removed only after cleanup succeeds.

#### Scenario: Unsafe path

- **WHEN** a target escapes the approved runtime root
- **THEN** cleanup rejects the target

#### Scenario: Owned runtime

- **WHEN** confirmed cleanup succeeds
- **THEN** owned runtime artifacts are absent and unrelated files remain

### Requirement: Dependency cleanup

Destruction SHALL remove packages installed exclusively by the project only when ownership and dependency safety are established. Pre-existing or shared packages SHALL be retained and reported.

#### Scenario: Package ownership

- **WHEN** cleanup encounters a pre-existing or shared package
- **THEN** the package remains installed

#### Scenario: Exclusive package

- **WHEN** a project-installed package is proven safe to remove
- **THEN** the package is removed

### Requirement: Failure recovery

Cleanup SHALL report failures and retained resources, return nonzero for incomplete mandatory cleanup and retain ownership evidence for retry.

#### Scenario: Removal failure

- **WHEN** a resource cannot be removed
- **THEN** cleanup reports the failure and preserves retry information

### Requirement: Repeatable lifecycle

Deployment and destruction SHALL support repeated execution; clean redeployment SHALL succeed after destruction. Credential and authorization data preservation SHALL follow `api-authentication` and `authorization-persistence`.

#### Scenario: Repeat destruction

- **WHEN** cleanup is repeated after successful destruction
- **THEN** no unrelated resource is modified

#### Scenario: Redeployment

- **WHEN** a clean deployment follows successful destruction
- **THEN** readiness and acceptance checks succeed
