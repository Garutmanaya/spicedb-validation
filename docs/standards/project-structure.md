# Project structure

Approved layout (includes pending paths; presence does not imply implementation).

- Preserve the following layout. New paths or structural changes require explicit approval. Empty directories may be represented in the design until needed.
  spicedb-validation/
    AGENTS.md
    issues.md
    docs/standards/
    README.md
    LICENSE
    .gitignore
    .env.example
    .shellcheckrc
    .editorconfig
    compose.yaml
    openspec/
      config.yaml
      specs/
      changes/
        archive/
        phase1-spicedb-validation/
          .openspec.yaml
          proposal.md
          design.md
          tasks.md
          specs/
            deployment/spec.md
            configuration/spec.md
            transport-security/spec.md
            authentication/spec.md
            datastore/spec.md
            agent-authorization/spec.md
            user-authorization/spec.md
            contextual-authorization/spec.md
            validation/spec.md
            lifecycle/spec.md
    config/
      postgres/
      spicedb/
      pki/
    scripts/
      deploy.sh
      verify.sh
      destroy.sh
      lib/
        common.sh
        environment.sh
        logging.sh
        prerequisites.sh
        certificates.sh
        postgres.sh
        spicedb.sh
        cleanup.sh
      validation/
        postgres-entrypoint.sh
        spicedb-entrypoint.sh
        security-probes.py
        verify-postgres-container.sh
        verify-security.sh
        verify-quality.sh
        verify-deployment.sh
        verify-tls.sh
        verify-authentication.sh
        verify-datastore.sh
        verify-agent-authorization.sh
        verify-user-authorization.sh
        verify-contextual-authorization.sh
        verify-lifecycle.sh
    schemas/
    relationships/
    tests/fixtures/


## Runtime and configuration

- Keep only source, specifications, static templates and fixtures in Git. All generated project filesystem artifacts and active configuration reside outside the repository under SPICEDB_HOME. Docker-managed storage and host-installed dependencies are explicit exceptions and must be tracked.
- Use .env.example as the tracked configuration contract and an external active .env. Define all project deployment environment variables there; never store secret values there.
- Runtime directory contract (example home: ${HOME}/Testing/spicedb-home):
  SPICEDB_HOME
  SPICEDB_CONFIG=${SPICEDB_HOME}/config
  SPICEDB_CERTS=${SPICEDB_HOME}/certs
  SPICEDB_DATA=${SPICEDB_HOME}/data
  SPICEDB_SECRETS=${SPICEDB_HOME}/secrets
  SPICEDB_LOGS=${SPICEDB_HOME}/logs
  SPICEDB_REPORTS=${SPICEDB_HOME}/reports
  SPICEDB_STATE=${SPICEDB_HOME}/state
  SPICEDB_TMP=${SPICEDB_HOME}/tmp
- Use underscore-separated environment names. Define configurable image versions, ports, hostnames, paths, certificate parameters, timeouts and retry settings in .env; no hardcoded deployment values or silent defaults in Compose or scripts. Fixed protocol identifiers and command syntax are not deployment parameters.
- Validate required variables and canonical runtime paths before mutation; reject paths inside the repository, unsafe roots, and escaping symlinks. Create runtime directories automatically. Keep generated logs, reports, temporary files, installation inventory and generated configurations outside Git.
- Use explicit --env-file and safe assignment parsing as defined by External environment file and Safe configuration parsing.
