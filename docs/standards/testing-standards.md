# Testing Standards

## Conventions

- Use `verify.sh` as the verification entry point. Keep component-specific checks under `scripts/validation/`.
- Cover every mandatory requirement with an automated test or documented inspection.
- Test positive and negative outcomes, boundary conditions, persistence and failure recovery against the applicable capability specifications.
- Use synthetic authorization fixtures. Remove test-owned relationships after verification and preserve unrelated data.
- Run destructive and disruptive tests against isolated instances with distinct runtime paths, Compose identities and ports.
- Reject overlapping test resources before making changes. Never weaken deployed security to run negative tests.
- Handle expected failures explicitly. Return a nonzero exit status when mandatory checks fail or are blocked.
- Keep the README execution guide consistent with the deployment, verification and destruction entry points.

## Quality gates

- Run the checks defined in `shell-coding-standards.md` and applicable project engineering standards.
- Use configured tool versions. Record and obtain approval for exceptions.
- Distinguish passed, failed and blocked checks. Do not treat skipped mandatory checks as successful.

## Test evidence

- Store reports under `SPICEDB_REPORTS`.
- Use descriptive check names and reference the applicable requirement and scenario names.
- Record expected and actual outcomes, status, timestamps and component versions. Never include secrets.
- Record workload configuration, hardware, latency, throughput and errors for performance tests. Use the measurements defined in the validation specification; do not invent acceptance thresholds or silent workload defaults.

## Acceptance

- Review test coverage against the approved specifications and global standards.
- Record unresolved checks and deviations explicitly. Obtain approval before changing requirements or standards.
- Accept a change only after mandatory checks and quality gates pass, evidence is recorded and no unapproved deviations remain.
- Synchronize specifications and archive completed changes only after successful implementation and validation.
