# Shell Coding Standards

## Language and tooling

- Use Bash and follow the Google Shell Style Guide.
- Use two-space indentation, consistent with the project shfmt configuration.

## Conventions

- Include a file header describing the script purpose and usage or library role.
- Document every function: purpose, inputs, outputs or return status, and applicable side effects.
- Keep operational logic inside functions. Use `main()` for executable scripts, with only minimal bootstrap and invocation outside functions.
- Keep libraries free of operational side effects when sourced.
- Reuse existing library functions rather than duplicating logic across entry points.
- Declare function-local variables with `local`. Quote expansions and preserve paths containing spaces as single arguments.
- Validate inputs and paths before use. Avoid `eval` and unsafe word splitting.
- Use `set -euo pipefail` in entry points and handle expected failures explicitly. Return meaningful exit statuses; never silently ignore errors.
- Use cleanup traps where appropriate. Never expose secrets through shell tracing.
- Follow `project-structure.md` for script placement and configuration conventions.

## Quality gates

- Run `bash -n`, ShellCheck and shfmt checks on all shell scripts using the project verification tooling.
- Use the configured ShellCheck and shfmt versions. Document and obtain approval for exceptions.
