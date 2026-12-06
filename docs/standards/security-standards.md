# Security standards

## Network security

- Use TLS for all service network communications. Verify the server certificate chain and hostname against the trusted CA.
- Enable native HTTPS and gRPC TLS for SpiceDB. Use `sslmode=verify-full` for PostgreSQL server and migration connections.
- Reject plaintext network connections. Protect auxiliary endpoints with TLS or disable them. Never bypass certificate verification during normal operation.
- Keep PostgreSQL ports unpublished and restrict local API exposure.

## Certificate management

- Use a local CA for local deployments. Store certificates and private keys under `SPICEDB_CERTS`.
- Use appropriate subject alternative names, certificate validity periods and restrictive private key permissions.
- Never mount CA private keys into service containers.

## Credential management

- Generate credentials using cryptographically secure mechanisms. Store them in dedicated files under `SPICEDB_SECRETS`.
- Reference credential filenames in configuration and `.env`, not secret values. Keep secrets out of DSNs, Compose files, scripts, configuration files and command arguments.
- Mount only required secret files, read-only where applicable. Restrict access through ownership and permissions.
- Preserve existing credentials during redeployment. Never silently overwrite them or expose them through logs, reports, tracing or version control.
- Use `PGPASSFILE` with a password-free PostgreSQL DSN.
- Limit the approved `OVR-001` exception to SpiceDB API key delivery from a secret file into the server process environment. See `issues.md` and the authentication specification.
- Verify native credential-loading support before changing delivery mechanisms. Document unsupported mechanisms and obtain approval for alternatives. Never silently fall back to environment values.

## Authorization

- Distinguish authenticated callers from user and agent identities in the authorization graph.
- Fail closed on missing authorization context and backend errors.
- Do not assume administrative and evaluation privileges are separated. Verify API privileges before claiming separation.
- Track unresolved security investigations, including auxiliary listeners, health checks, credential loading, mTLS and certificate rotation, in the active change artifacts. Do not claim production readiness without verification evidence.
