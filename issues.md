# Implementation issues

| ID | Issue | Resolution / status |
|---|---|---|
| ISS-001 | Database password delivery | Workaround validated in local Step 5 deployment: password-free DSN and `PGPASSFILE` for migration and server operation. |
| ISS-002 | API key file loading | OVR-001 approved for file-to-process-environment delivery using `SPICEDB_GRPC_PRESHARED_KEY`. Local deployment and HTTPS authentication verification passed; direct gRPC authentication validation remains pending. |
| ISS-003 | API privilege separation | Shared privileged lab key only; no account-level key management. Verify actual API privileges. Open. |
| ISS-004 | Administration UI | CLI/API for lab; no production UI implemented. Deferred. |
| ISS-005 | Database role | Existing initialization user is superuser; restricted role remains pending. Open. |
| ISS-006 | Incorrect HTTP authentication test expectation | Resolved. SpiceDB v1.57.0 returns HTTP 403 for an invalid preshared key, with gRPC status `PermissionDenied` (code 7) and message `invalid preshared key: invalid token`. The verification assertion was corrected from HTTP 401 to HTTP 403. Local verification passed after correction. |

## Security considerations

Process-local credentials remain visible to privileged process inspection. The implementation is designed to keep credentials out of Compose configuration and command arguments. The debug image and host UID/GID mapping were used in the successful local deployment; independent credential-exposure and container-permission audits remain pending.

## Step 5 validation status

Local deployment and current verification tests passed, as reported by the operator. PostgreSQL verified TLS connectivity, plaintext rejection, hostname mismatch, missing CA and invalid password tests passed. SpiceDB HTTPS authentication and hostname rejection verification passed after the HTTP status assertion correction.

Direct gRPC authentication and TLS tests, restricted datastore privileges, persistence and restart tests, comprehensive negative security tests, quality gates and specification reconciliation remain pending. Passing the current verification suite does not establish full specification compliance.
