# Project Structure

## Repository layout

```text
spicedb-validation/
  AGENTS.md          # coding agent instructions
  README.md          # project usage
  LICENSE
  issues.md          # known issues and exceptions
  .gitignore
  .env.example       # deployment configuration template
  .editorconfig
  .shellcheckrc
  compose.yaml       # service definitions
  docs/
    standards/       # global engineering standards
  openspec/
    config.yaml      # project context and artifact rules
    specs/           # current capability specifications
    changes/         # active changes
      archive/       # completed changes
  config/
    postgres/        # PostgreSQL configuration templates
    spicedb/         # SpiceDB configuration templates
    pki/             # certificate configuration templates
  scripts/
    deploy.sh        # deployment entry point
    verify.sh        # verification entry point
    destroy.sh       # destruction entry point
    lib/             # reusable shell functions
    validation/      # component entry points and validation scripts
  schemas/           # SpiceDB authorization schemas
  relationships/     # synthetic relationship fixtures
  tests/
    fixtures/        # test fixtures
```

## Repository conventions

- Preserve the approved layout. Get explicit approval before adding paths or changing the structure.
- Keep operational entry points under `scripts/`, reusable shell functions under `scripts/lib/`, and component entry points and validation scripts under `scripts/validation/`.
- Keep static service configuration templates under `config/`.
- Follow the native OpenSpec directory structure for specifications, changes and archives.
- Create approved directories and files as needed; the layout includes pending implementation paths.
- Track source, documentation, specifications, static templates and fixtures in Git. Keep active configuration and generated runtime artifacts outside the repository.

## Specification organization

- Organize specifications by persistent, cohesive system capabilities. Each capability represents a distinct feature or observable area of system behavior that can evolve across changes.
- Name capability directories using descriptive kebab-case names, not change names, phases, implementation tasks or technology names alone.
- Use a flat capability layout with one `spec.md` per capability. Obtain approval before introducing nested domain grouping.
- Review current specifications and active changes before declaring a new capability. Reuse the exact existing capability path when modifying its requirements.
- Avoid overlapping capabilities and broad catch-all names. Introduce a new capability only for a distinct area of system behavior.
- Declare capability paths in `proposal.md` and use the same paths under the change's `specs/` directory. Keep accepted specifications under `openspec/specs/`.
- Keep engineering conventions in `docs/standards/`, implementation decisions in `design.md` and implementation activities in `tasks.md`.
- Do not create capability specifications for documentation, tooling or refactoring changes that preserve system behavior. Follow the native OpenSpec workflow for changes without specification deltas.
- Define capability boundaries by observable system behavior, not implementation independence or deployment boundaries.
- Allow dependencies between capabilities. Define implementation sequencing and dependencies in design.md and tasks.md.

## Runtime layout

Example runtime root: `${HOME}/Testing/spicedb-home`.

```text
SPICEDB_HOME/
  config/            # SPICEDB_CONFIG: generated configuration
  certs/             # SPICEDB_CERTS: certificates and keys
  data/              # SPICEDB_DATA: persistent service data
  secrets/           # SPICEDB_SECRETS: credential files
  logs/              # SPICEDB_LOGS: logs
  reports/           # SPICEDB_REPORTS: verification reports
  state/             # SPICEDB_STATE: installation inventory and state
  tmp/               # SPICEDB_TMP: temporary files
```

- Keep generated project filesystem artifacts and active configuration under `SPICEDB_HOME`, outside the repository.
- Resolve each runtime directory from its configured environment variable. Use the layout above as the directory contract.
- Validate required variables and canonical runtime paths before modifying the filesystem. Reject repository-local paths, unsafe roots and escaping symlinks.
- Create runtime directories automatically.
- Track Docker-managed storage and host-installed dependencies as explicit exceptions to the runtime layout.

## Configuration conventions

- Use `.env.example` as the tracked configuration contract and an external active `.env` under `SPICEDB_HOME`.
- Define all project deployment environment variables in the configuration contract. Use underscore-separated names.
- Configure image versions, ports, hostnames, paths, certificate parameters, timeouts and retry settings through `.env`. Never hardcode deployment values or use silent defaults in Compose or scripts.
- Keep fixed protocol identifiers and command syntax in source code.
- Never store secret values in `.env` or commit active configuration to Git.
- Pass the environment file explicitly using `--env-file`. Follow the configuration specification for safe assignment parsing.
