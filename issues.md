# Known issues

## Open

- **API privilege separation:** The lab uses a shared privileged API key. Account-level key management is unavailable; API privileges still require verification.
- **Datastore role:** PostgreSQL initialization uses a superuser. A restricted datastore role remains pending.
- **Credential exposure:** Process-local credentials are visible to privileged inspection. Independent credential-exposure and container-permission audits remain pending.
- **Validation coverage:** Persistence, restart, comprehensive negative security checks, quality gates and specification reconciliation remain incomplete. Direct gRPC verification was pending in the original issue record; confirm its current evidence before closing.

## Deferred

- **Administration UI:** Use native CLI and API interfaces for the lab. A production administration UI is outside the current implementation.

## Resolved

- **Database password delivery:** Local deployment validated a password-free DSN with `PGPASSFILE` for migration and server operation.
- **API key delivery:** The approved exception permits loading the key from a private file into `SPICEDB_GRPC_PRESHARED_KEY` at process startup. Local deployment and HTTPS authentication checks passed. See the security standards for the exception constraints.
- **Invalid API key response:** SpiceDB v1.57.0 returns HTTP 403 and gRPC `PermissionDenied` (code 7), rather than HTTP 401. The corrected HTTP assertion passed locally.

## Validation evidence

The operator reported successful PostgreSQL TLS connectivity and rejection of plaintext, hostname mismatch, missing CA and invalid password. SpiceDB HTTPS authentication and hostname rejection checks also passed. These results do not establish full specification compliance.
