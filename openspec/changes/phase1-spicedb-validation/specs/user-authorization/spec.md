# Spec Delta

## Purpose

Define user authorization behavior for the standalone SpiceDB validation deployment.

## ADDED Requirements

### Requirement: User identity

The schema SHALL represent individual users separately from agents and API caller credentials.

#### Scenario: Identity separation

- **WHEN** an agent or unknown user is checked against a user-only permission
- **THEN** no user permission is granted

### Requirement: Search permission

Search permission SHALL be independent of purchase permission; Users A, B and C SHALL be authorized to search the travel service.

#### Scenario: Search

- **WHEN** each of Users A, B and C requests search
- **THEN** permission is granted

### Requirement: Purchase entitlement

User A SHALL have unrestricted purchase entitlement within valid transaction inputs; User B SHALL have a limited entitlement governed by the conditional purchase limit in `contextual-authorization`; User C SHALL have no purchase entitlement.

#### Scenario: No entitlement

- **WHEN** User C or an unknown user requests a valid purchase
- **THEN** permission is denied

#### Scenario: Entitled users

- **WHEN** Users A and B request a valid purchase below the limit
- **THEN** permission is granted

### Requirement: Resource scope

User permissions SHALL apply only to explicitly authorized service resources.

#### Scenario: Unrelated resource

- **WHEN** a travel user requests purchase on an unrelated service without a grant
- **THEN** permission is denied

### Requirement: Combined authorization

The validation client SHALL require both the acting agent invocation permission and the user purchase permission for the same intended service. Both checks SHALL use a common valid snapshot for combined evaluation.

#### Scenario: Both granted

- **WHEN** the agent and user checks both grant permission
- **THEN** the simulated operation is allowed

#### Scenario: Agent denied

- **WHEN** the agent check denies while the user check grants
- **THEN** the operation is denied

#### Scenario: User denied

- **WHEN** the user check denies while the agent check grants
- **THEN** the operation is denied

#### Scenario: Evaluation failure

- **WHEN** either check fails or returns a conditional result
- **THEN** the operation is denied and the failure is recorded

#### Scenario: Common snapshot

- **WHEN** the agent and user checks are evaluated for a combined purchase
- **THEN** both checks use the same valid snapshot revision and execution is denied if that common revision cannot be established

### Requirement: User revocation

User entitlements SHALL be revocable without restart using the consistency requirements in `authorization-consistency`.

#### Scenario: Revoke entitlement

- **WHEN** the sole purchase entitlement is deleted
- **THEN** a freshness-sensitive purchase check denies access
