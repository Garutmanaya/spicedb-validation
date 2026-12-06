# SpiceDB Validation

A standalone SpiceDB validation project using PostgreSQL and Docker Compose. Validate native authorization APIs with synthetic agents, users and relationships. Develop and maintain the project using OpenSpec.

## Features

- Deploy PostgreSQL and SpiceDB with TLS and API authentication.
- Verify agent, user and contextual authorization, including purchase limits and revocation.
- Run transport security, authentication and shell quality checks.

## Getting started

### Prerequisites

- Linux, Bash, Docker and Docker Compose.
- OpenSSL, curl and jq.
- OpenSpec CLI for specification development.
- Python with grpcio for security probes; ShellCheck and shfmt for shell quality checks.

See `.env.example` for configured versions and [engineering standards](docs/standards/) for project conventions.

### Configure and deploy

From the repository root, create an external configuration file if one does not already exist:

```bash
mkdir -p "$HOME/Testing/spicedb-home"
cp -n .env.example "$HOME/Testing/spicedb-home/.env"
```

Review the configuration before deployment.

```bash
bash scripts/deploy.sh --env-file "$HOME/Testing/spicedb-home/.env"
```

### Verify

```bash
bash scripts/verify.sh --env-file "$HOME/Testing/spicedb-home/.env"
bash scripts/validation/verify-agent-authorization.sh --env-file "$HOME/Testing/spicedb-home/.env"
bash scripts/validation/verify-user-authorization.sh --env-file "$HOME/Testing/spicedb-home/.env"
bash scripts/validation/verify-security.sh --env-file "$HOME/Testing/spicedb-home/.env"
bash scripts/validation/verify-quality.sh --env-file "$HOME/Testing/spicedb-home/.env"
```

Run authorization checks only against the dedicated validation deployment; they write schemas and synthetic relationships. The verification entry point does not run every component check. See [known issues](issues.md) for outstanding limitations.

## Spec-driven development

Read [AGENTS.md](AGENTS.md) before making changes. Global engineering standards live in `docs/standards/`; OpenSpec context and artifact rules live in `openspec/config.yaml`.

- `openspec/specs/`: accepted capability requirements.
- `openspec/changes/`: proposed changes, designs, delta specifications and tasks.
- `openspec/changes/archive/`: completed changes.

Review the proposal, specifications and design before implementation. Verify completed tasks before synchronizing specifications and archiving the change.

```bash
openspec status --change phase1-spicedb-validation
openspec validate phase1-spicedb-validation --strict
openspec instructions apply --change phase1-spicedb-validation --json
```

The initial change remains active. Planning artifact completion does not establish implementation compliance.
