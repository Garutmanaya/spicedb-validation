# Agent Authorization

## ADDED Requirements

### Requirement: AG-001 Organization membership

The schema SHALL represent organizations and agents with explicit membership and resource ownership relationships.

#### Scenario: Membership

- **WHEN** synthetic organizations and agents are loaded
- **THEN** membership and ownership match the fixture definitions

### Requirement: AG-002 Same-organization invocation

Agents SHALL be permitted to invoke agents owned by their organization.

#### Scenario: Internal invocation

- **WHEN** travel-orchestrator invokes airline-agent or hotel-agent
- **THEN** permission is granted

#### Scenario: Inventory invocation

- **WHEN** inventory-orchestrator invokes supplier-agent
- **THEN** permission is granted

### Requirement: AG-003 Default cross-organization denial

Cross-organization invocation SHALL be denied unless explicitly granted.

#### Scenario: External invocation

- **WHEN** travel-orchestrator invokes supplier-agent without a grant
- **THEN** permission is denied

#### Scenario: Unknown agent

- **WHEN** an unregistered agent requests invocation
- **THEN** permission is denied

### Requirement: AG-004 Explicit external access

Cross-organization grants SHALL identify the permitted source and destination scope and SHALL NOT imply reciprocal or transitive access.

#### Scenario: Scoped grant

- **WHEN** travel-orchestrator receives an explicit grant to supplier-agent
- **THEN** that invocation is permitted

#### Scenario: Unrelated access

- **WHEN** another travel agent or the reverse direction is checked without a grant
- **THEN** permission is denied

### Requirement: AG-005 Dynamic relationships

Membership and external grants SHALL be updateable without service restart; freshness-sensitive checks SHALL follow DS-005 and DS-006.

#### Scenario: Grant and revoke

- **WHEN** the sole external grant is added and subsequently deleted
- **THEN** freshness-sensitive checks grant and then deny access without restart

### Requirement: AG-006 Organization isolation

Authorization fixtures SHALL demonstrate logical isolation between Travel Mobility and Inventory Replenishment without claiming physical or administrative isolation.

#### Scenario: Isolation

- **WHEN** an agent requests access to an unrelated organization resource without a grant
- **THEN** permission is denied
