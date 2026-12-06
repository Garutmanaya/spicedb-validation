# Testing and specification governance

- Provide a simple README execution guide centered on deploy.sh, verify.sh and destroy.sh. Internal steps are orchestrated by functions.
- Validate positive and negative cases for TLS (including plaintext, untrusted CA, hostname mismatch and expired certificates), authentication, secret handling, persistence, authorization and cleanup. Negative tests may intentionally attempt invalid connections without weakening deployed security.
- Test purchase boundaries below, at and above USD 5000 using integer cents, missing caveat context, unauthorized agents/users, explicit cross-organization access and revocation under a documented consistency model.
- Record reproducible test results, requirement names, versions, and latency/throughput measurements without secrets. Record configured workload and measurements; no numerical threshold is imposed.
- Destroy must remove project-owned containers, networks, storage, generated files and project-exclusive installed dependencies safely. Preserve pre-existing packages, shared images/resources, source files and unrelated data. Track ownership before installation; do not use indiscriminate pruning or recursive deletion of unchecked paths.
- Require explicit confirmation for destructive cleanup; support repeated deployment/destruction and verify clean redeployment. Report failures and retained resources. Remove lifecycle inventory only after cleanup succeeds.
- Final acceptance occurs only after mandatory tests pass, evidence is recorded and no unapproved deviations remain.

## Specification governance

- Use OpenSpec spec-driven artifacts maintained manually with ChatGPT. No external coding agent is required.
- Review changes against the approved global standards and existing capabilities.
- Implement against the working baseline; revise affected specifications with explicit approval when validation identifies necessary changes.
- Use SHALL/MUST for mandatory requirements, SHOULD for recommendations and MAY for options; use descriptive requirement names and measurable acceptance scenarios.
- Assign each detailed requirement one owning capability specification; reference rather than duplicate requirements across artifacts.
- Verify technical claims against official documentation for selected versions. Record unresolved capabilities and decisions explicitly; do not invent support or silently weaken requirements.
- Trace requirements to implementation tasks and validation evidence. Any deviation from approved specifications or layout requires explicit approval.
- Archive the completed change and synchronize baseline specifications only after successful implementation and validation.


- Changes affecting global standards must identify the affected documents in the design and include their updates in tasks. Obtain approval before implementation.

## Existing validation labels

The unchanged scripts may emit legacy identifiers. These are evidence labels, not OpenSpec requirement identifiers. Use this mapping when reviewing existing output.

| Legacy label | Requirement or standard |
|---|---|
| CFG-001 | External environment file |
| CFG-002 | Configuration contract |
| CFG-003 | Safe configuration parsing |
| CFG-004 | Required values |
| CFG-005 | Runtime directory contract |
| CFG-006 | Path containment |
| CFG-007 | Repository integrity |
| CFG-008 | File references |
| CFG-009 | Consistent variable resolution |
| LIFE-001 | Ownership inventory |
| LIFE-002 | Destruction confirmation |
| LIFE-003 | Docker cleanup |
| LIFE-004 | Runtime cleanup |
| LIFE-005 | Dependency cleanup |
| LIFE-006 | Failure recovery |
| LIFE-007 | Repeatable lifecycle |
| SH-001 | Bash conventions |
| SH-002 | File headers |
| SH-003 | Function headers |
| SH-004 | Function-oriented execution |
| SH-005 | Side-effect-free libraries |
| SH-006 | Reusable implementation |
| SH-007 | Shell safety / Runtime path argument handling |
| SH-008 | Failure propagation |
| SH-009 | Quality gates |
| SH-010 | Execution guide |
| DS-001 | Persistent PostgreSQL |
| DS-002 | Migration compatibility |
| DS-003 | Database access |
| DS-004 | Persistence |
| DS-005 | Explicit consistency |
| DS-006 | Revocation consistency |
| DS-007 | Datastore failure |
| DS-008 | Revision handling |
| SEC-001 | Secret generation |
| SEC-002 | File-based credentials |
| SEC-003 | Secret access |
| SEC-004 | API authentication |
| SEC-005 | Administrative access |
| SEC-006 | Secret leakage prevention |
| SEC-007 | Security capability verification |
| DEP-001 | Compose deployment |
| DEP-002 | Pinned versions |
| DEP-003 | Prerequisite checks |
| DEP-004 | Migration ordering |
| DEP-005 | Readiness |
| DEP-006 | Repeatable deployment |
| DEP-007 | Local network exposure |
| VAL-001 | Verification entry point |
| VAL-002 | Requirement coverage |
| VAL-003 | Security verification |
| VAL-004 | Authorization fixtures |
| VAL-005 | Evidence |
| VAL-006 | Performance baseline |
| VAL-007 | Test isolation |
| VAL-008 | Final acceptance |
| CT-001 | Transaction input |
| CT-002 | Conditional purchase limit |
| CT-003 | Unrestricted entitlement |
| CT-004 | Trusted limit context |
| CT-005 | Conditional results |
| CT-006 | Dynamic limit updates |
| UA-001 | User identity |
| UA-002 | Search permission |
| UA-003 | Purchase entitlement |
| UA-004 | Resource scope |
| UA-005 | Combined authorization |
| UA-006 | User revocation |
| TLS-001 | Native API TLS |
| TLS-002 | Local PKI |
| TLS-003 | Database transport |
| TLS-004 | Certificate rejection |
| TLS-005 | Auxiliary communications |
| TLS-006 | Key isolation |
| TLS-007 | Certificate lifecycle |
| AG-001 | Organization membership |
| AG-002 | Same-organization invocation |
| AG-003 | Default cross-organization denial |
| AG-004 | Explicit external access |
| AG-005 | Dynamic relationships |
| AG-006 | Organization isolation |
