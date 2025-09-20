# ConservationChoice

ConservationChoice is a community-driven system for natural resource protection and wildlife management built on the Stacks blockchain. This smart contract enables communities to create, fund, and govern conservation projects while ensuring transparent resource allocation and democratic decision-making.

## Overview

The ConservationChoice smart contract facilitates decentralized conservation efforts by allowing community members to propose conservation projects, contribute STX tokens for funding, and participate in governance through voting mechanisms. The platform is designed to support wildlife protection initiatives, habitat preservation, and sustainable resource management.

## Features

- **Project Creation**: Community members can create conservation projects with detailed descriptions, funding targets, and timelines
- **Crowdfunding**: STX-based funding mechanism for conservation projects
- **Community Governance**: Democratic voting system for project approval and oversight
- **Transparent Tracking**: Real-time monitoring of project funding progress and contributor statistics
- **Creator Withdrawals**: Secure fund withdrawal system for project creators once funding goals are met
- **Emergency Controls**: Administrative pause/resume functionality for contract security

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5

## Project Structure

```
ConservationChoice_contract/
├── contracts/
│   └── ConservationChoice.clar     # Main smart contract
├── settings/
│   ├── Devnet.toml                 # Development network settings
│   ├── Testnet.toml                # Test network settings
│   └── Mainnet.toml                # Main network settings
├── tests/                          # Contract tests
├── Clarinet.toml                   # Project configuration
└── package.json                    # Node.js dependencies
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development tool
- [Node.js](https://nodejs.org/) (v16 or later)
- [Stacks Wallet](https://wallet.hiro.so/) for interacting with the contract

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ConservationChoice
```

2. Install dependencies:
```bash
cd ConservationChoice_contract
npm install
```

3. Verify contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Creating a Conservation Project

```clarity
(contract-call? .ConservationChoice create-project
  "Wildlife Corridor Protection"
  "Establish protected corridors for endangered species migration in the Pacific Northwest"
  u50000000 ;; Target amount in microSTX (50 STX)
  u144000   ;; Duration in blocks (~100 days)
  "Pacific Northwest, USA"
  "Endangered salmon, wolves, bears"
)
```

### Contributing to a Project

```clarity
(contract-call? .ConservationChoice contribute-to-project
  u1        ;; Project ID
  u5000000  ;; Contribution amount in microSTX (5 STX)
)
```

### Voting on a Project

```clarity
(contract-call? .ConservationChoice vote-on-project
  u1    ;; Project ID
  true  ;; Vote (true for yes, false for no)
)
```

### Withdrawing Project Funds

```clarity
;; Only available to project creators when funding goal is met
(contract-call? .ConservationChoice withdraw-project-funds u1)
```

## Contract Functions

### Public Functions

#### `create-project`
Creates a new conservation project.

**Parameters:**
- `title` (string-ascii 100): Project title
- `description` (string-ascii 500): Detailed project description
- `target-amount` (uint): Funding goal in microSTX
- `duration-blocks` (uint): Project duration in blockchain blocks
- `location` (string-ascii 100): Geographic location
- `wildlife-species` (string-ascii 200): Species involved in conservation

**Returns:** `(response uint uint)` - Project ID on success

#### `contribute-to-project`
Contribute STX tokens to fund a conservation project.

**Parameters:**
- `project-id` (uint): Target project identifier
- `amount` (uint): Contribution amount in microSTX

**Returns:** `(response bool uint)` - Success confirmation

#### `vote-on-project`
Cast a governance vote on a conservation project.

**Parameters:**
- `project-id` (uint): Target project identifier
- `vote` (bool): Vote choice (true = yes, false = no)

**Returns:** `(response bool uint)` - Success confirmation

#### `withdraw-project-funds`
Withdraw funds from a successfully funded project (creator only).

**Parameters:**
- `project-id` (uint): Project identifier

**Returns:** `(response uint uint)` - Withdrawal amount on success

#### Emergency Functions
- `emergency-pause-contract`: Pause contract operations (owner only)
- `emergency-resume-contract`: Resume contract operations (owner only)

### Read-Only Functions

#### `get-project`
Retrieve complete project information.

**Parameters:**
- `project-id` (uint): Project identifier

**Returns:** Project details including title, description, funding status, and metadata

#### `get-contribution`
Get contribution details for a specific contributor and project.

**Parameters:**
- `project-id` (uint): Project identifier
- `contributor` (principal): Contributor address

**Returns:** Contribution amount and block height

#### `get-member-stats`
Retrieve total contribution statistics for a community member.

**Parameters:**
- `member` (principal): Member address

**Returns:** Total contribution amount and number of projects supported

#### `get-project-votes`
Get vote counts for a specific project.

**Parameters:**
- `project-id` (uint): Project identifier

**Returns:** Yes and no vote counts

#### `get-user-vote`
Check a user's vote on a specific project.

**Parameters:**
- `project-id` (uint): Project identifier
- `voter` (principal): Voter address

**Returns:** Vote choice and block height

#### Additional Read Functions
- `get-next-project-id`: Get the next available project ID
- `is-contract-active`: Check if contract is currently active
- `get-contract-info`: Get contract metadata and status

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract locally:
```clarity
::deploy_contracts
```

3. Test contract functions interactively in the console

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy to testnet:
```bash
clarinet integrate
```

### Mainnet Deployment

1. Update `settings/Mainnet.toml` with production parameters
2. Deploy using Clarinet or Stacks CLI with proper keys and configuration

## Security Notes

### Access Controls
- **Project Creation**: Open to all users
- **Fund Withdrawal**: Restricted to project creators only
- **Emergency Functions**: Contract owner only
- **Voting**: One vote per user per project

### Safety Mechanisms
- Contract pause functionality for emergency situations
- Funding goal validation before withdrawal
- Project timeline enforcement
- Input validation for all parameters

### Best Practices
- Always verify project details before contributing
- Monitor project progress and voting outcomes
- Keep private keys secure when interacting with the contract
- Verify contract address before transactions

### Known Considerations
- Projects cannot be modified once created
- Contributions are non-refundable once made
- Contract owner has emergency pause authority
- Voting is permanent and cannot be changed

## Testing

The project includes comprehensive test coverage using Vitest and Clarinet SDK:

```bash
# Run all tests
npm test

# Run tests with coverage report
npm run test:report

# Watch mode for continuous testing
npm run test:watch
```

## Contributing

This project supports community-driven conservation efforts. When contributing:

1. Ensure all tests pass
2. Follow Clarity best practices
3. Document any new functionality
4. Consider security implications of changes

## License

ISC License - see project repository for full license details.

## Support

For questions about contract functionality, deployment, or conservation project creation, please refer to the Stacks documentation and Clarinet resources.