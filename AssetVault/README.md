# AssetVault - Decentralized Digital Asset Storage Platform

A blockchain-based vault system for storing and managing tokenized digital assets built on the Stacks blockchain using Clarity smart contracts.

## Overview

AssetVault provides a secure, transparent platform for storing digital assets with blockchain-verified custody. The system enables asset owners to deposit valuables across multiple security tiers while trusted custodians maintain fee schedules and ensure proper asset management.

## Features

### For Vault Custodians
- **Custodian Registration**: Register as an active vault custodian
- **Fee Schedule Management**: Submit fee schedules for three storage tiers (bronze, silver, gold)
- **Asset Tracking**: Monitor the number of assets under management
- **Security Assessment**: Include security ratings (0-100) with each fee schedule

### For Depositors
- **Tiered Storage**: Store assets across three security levels (basic, standard, premium)
- **Preference Configuration**: Set allocation limits, enable auto-deposits, and choose storage tiers
- **Asset Management**: Deposit and secure assets with complete on-chain records
- **Transparent Pricing**: Access real-time fee schedules for all storage tiers

### For Administrators
- **Fee Management**: Update base storage fees as market conditions evolve
- **Security Controls**: Adjust security premium multipliers
- **Access Control**: Deactivate custodians when necessary

## Storage Tiers

1. **Basic (Bronze)**: Standard security storage for digital assets
2. **Standard (Silver)**: Enhanced security storage (2x base fee)
3. **Premium (Gold)**: Maximum security vault storage (3x base fee)

## Smart Contract Functions

### Read-Only Functions

- `get-current-fee-schedule`: Retrieve current fees across all storage tiers
- `get-fee-by-tier`: Get fee for a specific storage tier
- `get-depositor-preferences`: View depositor settings and preferences
- `calculate-total-storage-cost`: Calculate total cost for given quantity and tier
- `get-security-rating`: Get the current security rating
- `check-custodian-status`: Verify if an address is an active custodian

### Public Functions

- `register-as-custodian`: Register as a vault custodian
- `submit-fee-schedule`: Submit fee schedule and security rating (custodians only)
- `configure-depositor-options`: Set up depositor preferences
- `deposit-asset`: Deposit a new digital asset to vault
- `secure-asset`: Finalize and secure a deposited asset

### Admin Functions

- `update-base-storage-fee`: Update the base storage fee
- `update-security-premium`: Adjust security premium multiplier
- `deactivate-custodian`: Remove custodian active status

## Getting Started

### Prerequisites
- Stacks wallet
- STX tokens for transaction fees
- Clarity CLI (for development/testing)

### Deployment

1. Deploy the contract to Stacks blockchain:
```bash
clarinet contract deploy asset-vault
```

2. Initialize as vault administrator (automatic upon deployment - deployer becomes administrator)

### Usage Examples

**Register as a Custodian:**
```clarity
(contract-call? .asset-vault register-as-custodian)
```

**Configure Depositor Options:**
```clarity
(contract-call? .asset-vault configure-depositor-options u5000000 true "premium")
```

**Deposit an Asset:**
```clarity
(contract-call? .asset-vault deposit-asset 0x1234... "standard")
```

**Secure an Asset:**
```clarity
(contract-call? .asset-vault secure-asset 0x1234...)
```

## Security Considerations

- Only active custodians can submit fee schedules
- Custodians must submit fees in ascending order (bronze < silver < gold)
- Security ratings are capped at 100
- Only asset owners can secure their own assets
- Admin functions are restricted to contract deployer
- Prevention of duplicate custodian registrations

## Development

### Testing

Run the test suite:
```bash
clarinet test
```

### Local Development

Start a local Stacks node:
```bash
clarinet integrate
```

## Error Codes

- `u800`: Administrator-only function called by non-administrator
- `u801`: Invalid storage amount provided
- `u802`: Invalid security rating (must be ≤ 100)
- `u803`: Permission denied - unauthorized attempt
- `u804`: Already registered as custodian
- `u805`: Custodian not registered

## Use Cases

### Digital Art Storage
- Secure storage for NFT collections
- Tiered protection based on asset value
- Immutable custody records

### Financial Assets
- Store tokenized securities
- Manage digital investment portfolios
- Blockchain-verified asset ownership

### Intellectual Property
- Secure storage for digital patents
- Protect copyright materials
- Timestamp proof of ownership

### Gaming Assets
- Store rare in-game items
- Secure trading card collections
- Cross-platform asset portability

## Architecture

### Data Structure
- **Fee Schedules**: Block-height indexed pricing snapshots
- **Vault Custodians**: Registry of active asset managers
- **Depositor Preferences**: Customizable depositor settings
- **Asset Records**: Complete history of deposited assets

### Access Control
- **Vault Administrator**: Full administrative control
- **Custodians**: Fee schedule submission rights
- **Depositors**: Asset deposit and security rights

### Storage Model
```
Asset Lifecycle:
1. Depositor deposits asset → Asset record created (secured: false)
2. Depositor secures asset → Asset record updated (secured: true)
3. Asset remains in vault with immutable ownership record
```

## Security Features

- Role-based access control
- Ascending fee validation
- Owner-only asset operations
- Duplicate registration prevention
- Block-height timestamping
- Immutable audit trail

## API Integration

### Query Asset Information
```clarity
;; Check if asset is secured
(map-get? asset-records { asset-id: 0x1234... })

;; Returns: { owner, storage-units, tier-classification, deposit-block, secured }
```

### Monitor Fee Changes
```clarity
;; Get historical fee schedule
(map-get? fee-schedules { schedule-block: u12345 })

;; Returns: { bronze-tier, silver-tier, gold-tier, security-rating, timestamp }
```

## Performance Metrics

- Average deposit confirmation: 1 block (~10 minutes)
- Maximum assets per depositor: Unlimited
- Fee schedule updates: Real-time
- Query latency: <100ms (read-only functions)
