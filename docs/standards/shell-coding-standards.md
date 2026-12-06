# Shell coding standards

- Use Bash, Google Shell Style Guide conventions, ShellCheck and shfmt. Every shell file has a descriptive file header; every function has a header describing purpose, inputs, outputs/return status and side effects where applicable.
- All operational logic resides inside functions. Executable scripts have main() and only minimal bootstrap/entry-point statements outside functions; libraries contain no operational side effects when sourced.
- Use local variables, appropriate quoting, explicit error handling, meaningful exit codes and reusable libraries. Use strict mode in entry points with deliberate handling of expected failures. Never silently ignore errors or expose secrets through tracing.
- Validate inputs and paths, avoid eval and unsafe word splitting, and use cleanup traps where appropriate. All deployment, verification and destruction logic belongs under scripts/.
- All shell scripts must pass ShellCheck and shfmt checks; exceptions require documented approval.


## Engineering review criteria

### Bash conventions Bash conventions

All shell files SHALL use Bash and follow the Google Shell Style Guide.

#### Review: Style review

- WHEN shell files are reviewed
- THEN Bash syntax and documented style conventions are satisfied


### File headers File headers

Every shell file SHALL have a header describing its purpose and usage or library role.

#### Review: Header inspection

- WHEN shell files are enumerated
- THEN each contains the required header


### Function headers Function headers

Every function SHALL have a header describing purpose, inputs, outputs or return status, and applicable side effects.

#### Review: Function inspection

- WHEN all function definitions are reviewed
- THEN each has the required documentation


### Function-oriented execution Function-oriented execution

All operational logic SHALL reside in functions; executable scripts SHALL use main() with only minimal bootstrap and invocation outside functions.

#### Review: Entry point inspection

- WHEN an executable script is reviewed
- THEN no sequential operational commands exist outside functions


### Side-effect-free libraries Side-effect-free libraries

Library scripts SHALL NOT perform operational actions when sourced.

#### Review: Source library

- WHEN a library is sourced in a controlled shell
- THEN no files, services or external resources are modified


### Reusable implementation Reusable implementation

Shared operational logic SHALL be implemented in reusable libraries within the approved scripts directory.

#### Review: Duplication review

- WHEN entry points and libraries are inspected
- THEN shared logic is not independently duplicated across entry points


### Shell safety Shell safety

Scripts SHALL use scoped variables, safe quoting, validated inputs and strict error handling; eval, unsafe word splitting and secret-bearing tracing are prohibited.

#### Review: Input with spaces

- WHEN a valid runtime path contains spaces
- THEN the path is handled as a single argument without unintended expansion
