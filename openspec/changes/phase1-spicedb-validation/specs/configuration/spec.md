## Purpose

Define external configuration and runtime filesystem boundaries.

## ADDED Requirements

### Requirement: External environment file External environment file

All entry points SHALL use the same explicitly supplied external .env file through a --env-file argument.

#### Scenario: Missing environment file

- **WHEN** an entry point is invoked without a readable environment file
- **THEN** it exits nonzero before mutating resources


### Requirement: Configuration contract Configuration contract

The tracked .env.example SHALL document every required deployment variable, including versions, addresses, ports, paths, certificate parameters, timeouts and retries.

#### Scenario: Contract review

- **WHEN** Compose and scripts are inspected
- **THEN** every configurable deployment parameter is declared in .env.example


### Requirement: Safe configuration parsing Safe configuration parsing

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


### Requirement: Required values Required values

Required deployment values SHALL be validated before mutation, without hardcoded values or silent defaults in scripts or Compose.

#### Scenario: Invalid configuration

- **WHEN** a required value is absent or a port is invalid
- **THEN** execution fails before creating or changing resources


### Requirement: Runtime directory contract Runtime directory contract

All generated project filesystem artifacts SHALL reside outside Git under SPICEDB_HOME, using SPICEDB_CONFIG, SPICEDB_CERTS, SPICEDB_DATA, SPICEDB_SECRETS, SPICEDB_LOGS, SPICEDB_REPORTS, SPICEDB_STATE and SPICEDB_TMP as defined in `docs/standards/project-structure.md`.

#### Scenario: Runtime initialization

- **WHEN** deployment initializes a fresh runtime home
- **THEN** all configured directories are created outside the repository


### Requirement: Path containment Path containment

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


### Requirement: Repository integrity Repository integrity

The approved repository layout SHALL remain unchanged without approval; generated files and active configuration SHALL not be written into it.

#### Scenario: Repository comparison

- **WHEN** deployment and verification complete
- **THEN** no generated files or unauthorized paths appear in the repository


### Requirement: File references File references

Environment files and persisted generated configuration SHALL reference credential and certificate filenames rather than embed secret contents. Only the explicitly approved runtime exception in File-based credentials may apply.

#### Scenario: Configuration inspection

- **WHEN** runtime configuration is generated
- **THEN** no secret values occur in configuration, environment files or generated DSNs

#### Scenario: Tracked template

- **WHEN** the tracked environment example is inspected
- **THEN** it contains only nonsecret values and file references


### Requirement: Consistent variable resolution Consistent variable resolution

Scripts and Compose SHALL use identical resolved deployment values from the selected environment file; inherited environment values SHALL NOT silently override them.

#### Scenario: Conflicting environment

- **WHEN** a shell variable conflicts with the selected file
- **THEN** the file value is used consistently or execution rejects the conflict

### Requirement: Runtime path argument handling

Scripts SHALL handle valid runtime paths containing spaces without unintended argument expansion.

#### Scenario: Input with spaces

- **WHEN** a valid runtime path contains spaces
- **THEN** the path is handled as a single argument without unintended expansion
