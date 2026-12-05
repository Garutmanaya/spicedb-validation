# Scripting

## Purpose

Define maintainable shell automation and its quality gates.

## ADDED Requirements

### Requirement: SH-001 Bash conventions

All shell files SHALL use Bash and follow the Google Shell Style Guide.

#### Scenario: Style review

- **WHEN** shell files are reviewed
- **THEN** Bash syntax and documented style conventions are satisfied

### Requirement: SH-002 File headers

Every shell file SHALL have a header describing its purpose and usage or library role.

#### Scenario: Header inspection

- **WHEN** shell files are enumerated
- **THEN** each contains the required header

### Requirement: SH-003 Function headers

Every function SHALL have a header describing purpose, inputs, outputs or return status, and applicable side effects.

#### Scenario: Function inspection

- **WHEN** all function definitions are reviewed
- **THEN** each has the required documentation

### Requirement: SH-004 Function-oriented execution

All operational logic SHALL reside in functions; executable scripts SHALL use main() with only minimal bootstrap and invocation outside functions.

#### Scenario: Entry point inspection

- **WHEN** an executable script is reviewed
- **THEN** no sequential operational commands exist outside functions

### Requirement: SH-005 Side-effect-free libraries

Library scripts SHALL NOT perform operational actions when sourced.

#### Scenario: Source library

- **WHEN** a library is sourced in a controlled shell
- **THEN** no files, services or external resources are modified

### Requirement: SH-006 Reusable implementation

Shared operational logic SHALL be implemented in reusable libraries within the approved scripts directory.

#### Scenario: Duplication review

- **WHEN** entry points and libraries are inspected
- **THEN** shared logic is not independently duplicated across entry points

### Requirement: SH-007 Shell safety

Scripts SHALL use scoped variables, safe quoting, validated inputs and strict error handling; eval, unsafe word splitting and secret-bearing tracing are prohibited.

#### Scenario: Input with spaces

- **WHEN** a valid runtime path contains spaces
- **THEN** the path is handled as a single argument without unintended expansion

### Requirement: SH-008 Failure propagation

Scripts SHALL report failures with meaningful exit codes, handle expected failures explicitly and use cleanup traps where needed.

#### Scenario: Command failure

- **WHEN** a required operation fails
- **THEN** the script reports failure and does not continue dependent operations

#### Scenario: Expected negative test

- **WHEN** a validation scenario expects a command to fail
- **THEN** the failure is handled explicitly and the scenario records its result

### Requirement: SH-009 Quality gates

Every shell file SHALL pass ShellCheck and shfmt checks unless an explicit exception is approved.

#### Scenario: Quality validation

- **WHEN** the complete shell source tree is checked
- **THEN** both checks pass or an approved exception is recorded

### Requirement: SH-010 Execution guide

README.md SHALL provide concise configuration and execution instructions for deploy.sh, verify.sh and destroy.sh.

#### Scenario: Documented workflow

- **WHEN** a user follows the README on a supported host
- **THEN** the three entry points can be invoked without manually running internal scripts
