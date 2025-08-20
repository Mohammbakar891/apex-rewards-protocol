# Apex Rewards Protocol

> **Professional Dividend Distribution System for Stacks Blockchain**

## Overview

Apex Rewards Protocol is an enterprise-grade smart contract designed for transparent and efficient reward distribution on the Stacks blockchain. The protocol provides a robust foundation for distributing dividends, rewards, and returns to stakeholders with mathematical precision and complete transparency.

## Key Features

### 💼 Professional Architecture
- Clean, enterprise-ready codebase with comprehensive error handling
- Transparent reward calculation and distribution mechanism
- Real-time balance tracking and automatic stake updates

### 📊 Precise Reward Distribution
- Mathematical accuracy in reward calculations
- Proportional distribution based on participant stakes
- Automated reward rate adjustments

### 🔒 Security & Governance
- Admin-controlled reward deposits and system management
- Cooldown period protection for unclaimed rewards
- Comprehensive validation and error management

### ⚡ Efficient Operations
- Gas-optimized claiming mechanism
- Real-time reward queries and balance checks
- Streamlined participant interaction flows

## Architecture

```
┌─────────────────────────────────────────┐
│         Apex Rewards Protocol           │
├─────────────────────────────────────────┤
│  Administration Layer                   │
│  ├── Protocol Admin Controls            │
│  └── Reward Deposit Management          │
├─────────────────────────────────────────┤
│  Distribution Engine                    │
│  ├── Reward Rate Calculator             │
│  ├── Total Rewards Pool                 │
│  └── Claim Processing                   │
├─────────────────────────────────────────┤
│  Participant Management                 │
│  ├── Stake Balance Tracking             │
│  ├── Claimed Rewards Registry           │
│  └── Balance Synchronization            │
└─────────────────────────────────────────┘
```

## Core Functions

### Administrative Functions
- `deposit-rewards`: Add rewards to the protocol pool (Admin only)
- `refresh-total-stakes`: Synchronize total participant stakes (Admin only)
- `withdraw-unclaimed-rewards`: Recover unclaimed rewards after cooldown period (Admin only)

### Participant Functions
- `claim-rewards`: Claim available reward distributions
- `update-participant-balance`: Sync individual participant stake balance

### Query Functions
- `get-current-reward-rate`: View current reward distribution rate
- `get-claimable-rewards`: Calculate available rewards for any participant
- `get-protocol-balance`: View protocol's STX treasury balance

## Protocol Parameters

| Parameter | Value | Description |
|-----------|-------|-------------|
| `REWARD-COOLDOWN-BLOCKS` | 10,000 blocks | Minimum blocks before unclaimed reward recovery |
| `PROTOCOL-ADMIN` | Contract deployer | Address with administrative privileges |

## Error Codes

| Code | Error | Description |
|------|--------|-------------|
| u300 | `ERR-ADMIN-ONLY` | Function restricted to protocol administrator |
| u301 | `ERR-INSUFFICIENT-REWARDS` | No rewards available for claiming |
| u302 | `ERR-TRANSFER-FAILED` | STX transfer operation failed |
| u303 | `ERR-INVALID-AMOUNT` | Amount must be greater than zero |
| u304 | `ERR-BALANCE-UPDATE-FAILED` | Failed to update participant balance |
| u305 | `ERR-COOLDOWN-PERIOD-ACTIVE` | Cooldown period has not expired |
| u306 | `ERR-NO-UNCLAIMED-REWARDS` | No unclaimed rewards available |

## Deployment

### Prerequisites
- Stacks CLI installed and configured
- STX tokens for contract deployment
- Clarinet for local testing (recommended)

### Deployment Steps

1. Clone the repository:
```bash
git clone https://github.com/Mohammbakar891/apex-rewards-protocol
cd apex-rewards-protocol
```

2. Deploy to Stacks network:
```bash
stx deploy_contract apex-rewards-protocol ./contracts/rewards.clar --testnet
```

## Usage Examples

### For Administrators
```clarity
;; Deposit 5000 STX as rewards
(contract-call? .apex-rewards-protocol deposit-rewards u5000000000)

;; Refresh total stakes after significant balance changes
(contract-call? .apex-rewards-protocol refresh-total-stakes)
```

### For Participants
```clarity
;; Check available rewards
(contract-call? .apex-rewards-protocol get-claimable-rewards 'SP1PARTICIPANT...)

;; Claim available rewards
(contract-call? .apex-rewards-protocol claim-rewards)
```

## Integration Guide

### For DApps
```javascript
// Example integration with Stacks.js
import { callReadOnlyFunction, makeContractCall } from '@stacks/transactions';

// Query claimable rewards
const claimableRewards = await callReadOnlyFunction({
  contractAddress: 'SP...',
  contractName: 'apex-rewards-protocol',
  functionName: 'get-claimable-rewards',
  functionArgs: [principalCV(userAddress)],
  network
});

// Claim rewards
const claimTx = await makeContractCall({
  contractAddress: 'SP...',
  contractName: 'apex-rewards-protocol',
  functionName: 'claim-rewards',
  functionArgs: [],
  network,
  senderKey: privateKey
});
```

## Security Features

- **Access Control**: Administrative functions restricted to contract deployer
- **Cooldown Protection**: Prevents immediate withdrawal of unclaimed rewards
- **Balance Validation**: Automatic participant balance synchronization
- **Transfer Safety**: Comprehensive error handling for all STX transfers
- **State Consistency**: Maintains accurate protocol state across all operations

## Testing

Run the test suite using Clarinet:

```bash
clarinet test
```

Key test scenarios covered:
- Reward deposit and distribution accuracy
- Participant claim validation
- Admin function access control
- Error condition handling
- Balance synchronization

## Best Practices

### For Protocol Administrators
- Regular monitoring of unclaimed rewards
- Periodic stake total refreshes for accuracy
- Proper timing of reward distributions

### For Participants
- Regular balance updates before claiming
- Monitor reward accrual through query functions
- Claim rewards promptly to maintain protocol efficiency

## Contributing

We welcome contributions to improve the Apex Rewards Protocol:

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request

## Roadmap

- [ ] Multi-token reward support
- [ ] Time-weighted reward calculations
- [ ] Delegation and proxy claiming
- [ ] Integration with Stacks DeFi ecosystem
- [ ] Advanced analytics and reporting

## Support

For support and questions:
- Create an issue on GitHub

**Professional DeFi infrastructure for the Stacks ecosystem**