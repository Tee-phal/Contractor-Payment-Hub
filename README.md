# Contractor Payment Hub - Smart Contract Documentation

## Overview

The Contractor Payment Hub is a Clarity smart contract built for the Stacks blockchain that facilitates secure freelance payments through a dual approval system. This contract ensures that payments are only released when both the project manager and client have signed off on the completed work.

## Contract Purpose

This smart contract solves the common challenge in freelance work where multiple stakeholders need to verify work completion before payment is released. By requiring approval from both a project manager and a client, it provides an additional layer of security and accountability in the payment process.

## How It Works

### Project Lifecycle

1. **Project Creation**: A project payment request is created with details including contractor address, payment amount, and description
2. **Manager Approval**: The designated project manager reviews and approves the work
3. **Client Approval**: The client reviews and provides their approval
4. **Payment Release**: Once both approvals are received, the payment can be released to the contractor

### Key Participants

- **Contractor**: The freelancer who will receive payment upon completion
- **Project Manager**: Technical or project lead who verifies work quality
- **Client**: The party funding the project who provides final approval
- **Payment Initiator**: Anyone can release payment once both approvals are obtained (typically the client)

## Contract Functions

### Public Functions

#### create-project
Creates a new payment request for a freelance project.

**Parameters:**
- `contractor` (principal): Address of the freelancer
- `project-manager` (principal): Address of the project manager
- `client` (principal): Address of the client
- `amount` (uint): Payment amount in microSTX
- `description` (string-ascii 256): Project description

**Returns:** Project ID (uint)

**Example:**
```clarity
(contract-call? .contractor-payment-hub create-project
  'ST1CONTRACTOR...
  'ST1MANAGER...
  'ST1CLIENT...
  u1000000
  "Website development project")
```

#### manager-approve
Project manager approves the completed work.

**Parameters:**
- `project-id` (uint): The ID of the project to approve

**Returns:** true on success

**Authorization:** Must be called by the project manager

#### client-approve
Client approves the completed work.

**Parameters:**
- `project-id` (uint): The ID of the project to approve

**Returns:** true on success

**Authorization:** Must be called by the client

#### release-payment
Releases payment to the contractor after both approvals are obtained.

**Parameters:**
- `project-id` (uint): The ID of the project

**Returns:** true on success

**Requirements:**
- Both manager and client must have approved
- Payment must not have been previously released
- Caller must have sufficient STX balance

#### revoke-manager-approval
Allows project manager to revoke their approval before payment is released.

**Parameters:**
- `project-id` (uint): The ID of the project

**Returns:** true on success

**Authorization:** Must be called by the project manager

#### revoke-client-approval
Allows client to revoke their approval before payment is released.

**Parameters:**
- `project-id` (uint): The ID of the project

**Returns:** true on success

**Authorization:** Must be called by the client

### Read-Only Functions

#### get-project
Retrieves complete project information.

**Parameters:**
- `project-id` (uint): The ID of the project

**Returns:** Project object or none

#### get-project-nonce
Returns the next available project ID.

**Returns:** uint

#### is-fully-approved
Checks if both manager and client have approved the project.

**Parameters:**
- `project-id` (uint): The ID of the project

**Returns:** boolean

## Error Codes

The contract uses the following error codes:

- `u100` - Not authorized: Caller is not permitted to perform this action
- `u101` - Project not found: The specified project ID does not exist
- `u102` - Already approved: The caller has already approved this project
- `u103` - Not fully approved: Both approvals are required before payment
- `u104` - Already paid: Payment has already been released for this project
- `u105` - Insufficient funds: Caller does not have enough STX for payment

## Usage Example

### Complete Workflow

```clarity
;; Step 1: Create a project (can be done by anyone)
(contract-call? .contractor-payment-hub create-project
  'ST1CONTRACTOR123
  'ST1MANAGER456
  'ST1CLIENT789
  u5000000
  "Mobile app development")
;; Returns: (ok u0) - Project ID is 0

;; Step 2: Project manager approves
(contract-call? .contractor-payment-hub manager-approve u0)
;; Returns: (ok true)

;; Step 3: Client approves
(contract-call? .contractor-payment-hub client-approve u0)
;; Returns: (ok true)

;; Step 4: Release payment (client or any party with funds)
(contract-call? .contractor-payment-hub release-payment u0)
;; Returns: (ok true) - STX transferred to contractor
```

## Security Features

### Authorization Checks
- Only designated project managers can approve as manager
- Only designated clients can approve as client
- Only authorized parties can revoke their own approvals

### Payment Safety
- Prevents double payments through paid status tracking
- Prevents double approvals from the same party
- Requires both approvals before payment release
- Allows approval revocation before payment

### Immutable Records
- All project details are stored on-chain
- Payment history is permanently recorded
- Approval status is transparent and verifiable

## Best Practices

### For Project Creators
- Ensure all addresses are correct before creating a project
- Use clear, descriptive project descriptions
- Verify the payment amount is in microSTX (1 STX = 1,000,000 microSTX)

### For Project Managers and Clients
- Review work thoroughly before approving
- Communicate off-chain if work needs revision
- Use revoke functions if circumstances change before payment

### For Payment Release
- Ensure you have sufficient STX balance when calling release-payment
- Verify both approvals are in place before attempting payment
- Transaction fees will apply in addition to the payment amount

## Deployment

To deploy this contract on the Stacks blockchain:

1. Install Clarinet for local testing
2. Test the contract thoroughly in a local environment
3. Deploy to testnet for integration testing
4. Deploy to mainnet after thorough validation

## Technical Specifications

- **Language**: Clarity
- **Blockchain**: Stacks
- **Token**: STX (native Stacks token)
- **String Limit**: 256 ASCII characters for descriptions
- **Project ID**: Sequential unsigned integers starting from 0

## Limitations

- Project descriptions limited to 256 ASCII characters
- No built-in dispute resolution mechanism
- Cannot modify project details after creation
- Payment must be made in STX only

## Future Enhancements

Potential improvements for future versions:

- Multi-milestone payment support
- Dispute resolution with arbitrator role
- Support for SIP-010 fungible tokens
- Time-locked payment releases
- Partial payment capabilities
- Project amendment functionality

## License

This smart contract is provided as-is for use on the Stacks blockchain.
