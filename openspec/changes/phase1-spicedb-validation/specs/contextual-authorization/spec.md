## Purpose

Define contextual authorization behavior for the standalone SpiceDB validation deployment.

## ADDED Requirements

### Requirement: Transaction input Transaction input

Purchase amounts SHALL be positive integer USD cents from trusted synthetic fixtures. Missing, malformed, negative, zero or unsupported-currency inputs SHALL be rejected before combined purchase authorization.

#### Scenario: Invalid input

- **WHEN** a purchase amount is missing, fractional, nonpositive or not denominated in USD
- **THEN** the validation client denies the operation


### Requirement: Conditional purchase limit Conditional purchase limit

User B purchase entitlement SHALL use a native SpiceDB caveat with a relationship-bound limit of 500000 USD cents and request-supplied amount; the limit SHALL be inclusive.

#### Scenario: Below limit

- **WHEN** User B requests 499999 cents
- **THEN** permission is granted

#### Scenario: At limit

- **WHEN** User B requests 500000 cents
- **THEN** permission is granted

#### Scenario: Above limit

- **WHEN** User B requests 500001 cents
- **THEN** permission is denied


### Requirement: Unrestricted entitlement Unrestricted entitlement

User A SHALL be permitted to purchase above 500000 cents with valid transaction inputs; User C SHALL remain denied regardless of amount.

#### Scenario: Above limit

- **WHEN** User A requests 600000 cents
- **THEN** permission is granted

#### Scenario: No entitlement

- **WHEN** User C requests 499999, 500000 or 500001 cents
- **THEN** permission is denied


### Requirement: Trusted limit context Trusted limit context

The caller SHALL NOT control the relationship-bound purchase limit; request context SHALL contain only approved transaction attributes.

#### Scenario: Limit override

- **WHEN** a request attempts to supply a higher limit
- **THEN** the validation client rejects the request


### Requirement: Conditional results Conditional results

A conditional permission result caused by missing caveat context SHALL NOT authorize an operation.

#### Scenario: Missing caveat input

- **WHEN** a native permission check for User B omits the amount
- **THEN** a conditional result is observed and the validation client denies execution


### Requirement: Dynamic limit updates Dynamic limit updates

The relationship-bound limit SHALL be updateable without schema or service restart; checks SHALL follow Explicit consistency.

#### Scenario: Changed limit

- **WHEN** User B limit is changed to 400000 cents and a freshness-sensitive check requests 450000 cents
- **THEN** permission is denied
