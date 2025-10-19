# IPOEscrow

A multi-signature wallet smart contract for managing IPO proceeds on the Stacks blockchain, requiring approval from three authorized parties: underwriter, company, and regulator.

## Overview

IPOEscrow is a Clarity smart contract that provides secure escrow functionality for Initial Public Offering (IPO) proceeds. The contract implements a multi-signature approval system where all three authorized parties (underwriter, company, and regulator) must approve withdrawal transactions before funds can be released.

## Features

- **Multi-Signature Approval**: Requires unanimous approval from underwriter, company, and regulator
- **Secure Escrow**: Holds STX tokens in escrow until all parties approve withdrawals
- **Transaction Proposals**: Any authorized party can propose withdrawal transactions
- **Role-Based Access Control**: Three distinct roles with specific permissions
- **Transaction Tracking**: Each transaction is assigned a unique ID and tracked with detailed metadata
- **Transparent State**: Read-only functions provide visibility into contract state
- **Initialization Protection**: Contract must be initialized before accepting deposits or proposals

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 3.0
- **Token Type**: STX (native Stacks token)
- **Contract Version**: 1.0.0

### Authorized Roles

1. **Underwriter**: Financial institution managing the IPO
2. **Company**: The organization conducting the IPO
3. **Regulator**: Regulatory authority overseeing compliance

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime packaged as a CLI
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for mainnet deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd IPOEscrow
```

2. Navigate to the contract directory:
```bash
cd IPOEscrow_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Initialize the Contract

The contract must be initialized with the three authorized parties before use:

```clarity
(contract-call? .IPOEscrow initialize
  'ST1UNDERWRITER_ADDRESS
  'ST1COMPANY_ADDRESS
  'ST1REGULATOR_ADDRESS)
```

### Deposit Funds

Any party can deposit STX into the escrow:

```clarity
(contract-call? .IPOEscrow deposit u1000000)
```

### Propose a Withdrawal

Any authorized party can propose a withdrawal transaction:

```clarity
(contract-call? .IPOEscrow propose-withdrawal
  'ST1RECIPIENT_ADDRESS
  u500000
  "Payment for IPO services")
```

Returns a transaction ID (e.g., `u0`, `u1`, etc.)

### Approve as Underwriter

```clarity
(contract-call? .IPOEscrow approve-as-underwriter u0)
```

### Approve as Company

```clarity
(contract-call? .IPOEscrow approve-as-company u0)
```

### Approve as Regulator

```clarity
(contract-call? .IPOEscrow approve-as-regulator u0)
```

### Execute Withdrawal

After all three parties have approved, any authorized party can execute the withdrawal:

```clarity
(contract-call? .IPOEscrow execute-withdrawal u0)
```

### Query Contract State

Check the contract balance:
```clarity
(contract-call? .IPOEscrow get-contract-balance)
```

Get transaction details:
```clarity
(contract-call? .IPOEscrow get-transaction u0)
```

Get current transaction nonce:
```clarity
(contract-call? .IPOEscrow get-transaction-nonce)
```

Check authorized addresses:
```clarity
(contract-call? .IPOEscrow get-underwriter)
(contract-call? .IPOEscrow get-company)
(contract-call? .IPOEscrow get-regulator)
```

## Contract Functions Documentation

### Public Functions

#### `initialize`
```clarity
(define-public (initialize
  (underwriter-address principal)
  (company-address principal)
  (regulator-address principal)))
```
Initializes the contract with three authorized parties. Can only be called once.

**Parameters:**
- `underwriter-address`: Principal address of the underwriter
- `company-address`: Principal address of the company
- `regulator-address`: Principal address of the regulator

**Returns:** `(ok true)` on success

**Errors:**
- `ERR_ALREADY_INITIALIZED (u101)`: Contract already initialized

---

#### `deposit`
```clarity
(define-public (deposit (amount uint)))
```
Deposits STX tokens into the escrow contract.

**Parameters:**
- `amount`: Amount of STX to deposit (in microSTX)

**Returns:** `(ok true)` on success

**Errors:**
- `ERR_NOT_INITIALIZED (u102)`: Contract not initialized
- `ERR_INVALID_AMOUNT (u106)`: Amount must be greater than 0

---

#### `propose-withdrawal`
```clarity
(define-public (propose-withdrawal
  (recipient principal)
  (amount uint)
  (memo (string-ascii 256))))
```
Creates a new withdrawal proposal. Only authorized parties can propose.

**Parameters:**
- `recipient`: Principal address to receive the funds
- `amount`: Amount to withdraw (in microSTX)
- `memo`: Description of the withdrawal (max 256 characters)

**Returns:** `(ok tx-id)` - The transaction ID

**Errors:**
- `ERR_NOT_INITIALIZED (u102)`: Contract not initialized
- `ERR_UNAUTHORIZED (u100)`: Caller is not authorized
- `ERR_INVALID_AMOUNT (u106)`: Amount must be greater than 0

---

#### `approve-as-underwriter`
```clarity
(define-public (approve-as-underwriter (tx-id uint)))
```
Approves a withdrawal transaction as the underwriter.

**Parameters:**
- `tx-id`: Transaction ID to approve

**Returns:** `(ok true)` on success

**Errors:**
- `ERR_NOT_INITIALIZED (u102)`: Contract not initialized
- `ERR_UNAUTHORIZED (u100)`: Caller is not the underwriter
- `ERR_TRANSACTION_NOT_FOUND (u108)`: Transaction does not exist
- `ERR_ALREADY_APPROVED (u103)`: Underwriter already approved
- `ERR_ALREADY_EXECUTED (u107)`: Transaction already executed

---

#### `approve-as-company`
```clarity
(define-public (approve-as-company (tx-id uint)))
```
Approves a withdrawal transaction as the company.

**Parameters:**
- `tx-id`: Transaction ID to approve

**Returns:** `(ok true)` on success

**Errors:**
- `ERR_NOT_INITIALIZED (u102)`: Contract not initialized
- `ERR_UNAUTHORIZED (u100)`: Caller is not the company
- `ERR_TRANSACTION_NOT_FOUND (u108)`: Transaction does not exist
- `ERR_ALREADY_APPROVED (u103)`: Company already approved
- `ERR_ALREADY_EXECUTED (u107)`: Transaction already executed

---

#### `approve-as-regulator`
```clarity
(define-public (approve-as-regulator (tx-id uint)))
```
Approves a withdrawal transaction as the regulator.

**Parameters:**
- `tx-id`: Transaction ID to approve

**Returns:** `(ok true)` on success

**Errors:**
- `ERR_NOT_INITIALIZED (u102)`: Contract not initialized
- `ERR_UNAUTHORIZED (u100)`: Caller is not the regulator
- `ERR_TRANSACTION_NOT_FOUND (u108)`: Transaction does not exist
- `ERR_ALREADY_APPROVED (u103)`: Regulator already approved
- `ERR_ALREADY_EXECUTED (u107)`: Transaction already executed

---

#### `execute-withdrawal`
```clarity
(define-public (execute-withdrawal (tx-id uint)))
```
Executes a withdrawal transaction after all parties have approved.

**Parameters:**
- `tx-id`: Transaction ID to execute

**Returns:** `(ok true)` on success

**Errors:**
- `ERR_NOT_INITIALIZED (u102)`: Contract not initialized
- `ERR_UNAUTHORIZED (u100)`: Caller is not authorized
- `ERR_TRANSACTION_NOT_FOUND (u108)`: Transaction does not exist
- `ERR_INSUFFICIENT_APPROVALS (u104)`: Not all parties have approved
- `ERR_ALREADY_EXECUTED (u107)`: Transaction already executed
- `ERR_INSUFFICIENT_BALANCE (u105)`: Contract balance too low

---

### Read-Only Functions

#### `get-underwriter`
```clarity
(define-read-only (get-underwriter))
```
Returns the underwriter's principal address.

---

#### `get-company`
```clarity
(define-read-only (get-company))
```
Returns the company's principal address.

---

#### `get-regulator`
```clarity
(define-read-only (get-regulator))
```
Returns the regulator's principal address.

---

#### `get-contract-balance`
```clarity
(define-read-only (get-contract-balance))
```
Returns the current STX balance held by the contract.

---

#### `get-transaction`
```clarity
(define-read-only (get-transaction (tx-id uint)))
```
Returns transaction details for a given transaction ID.

**Returns:**
```clarity
{
  recipient: principal,
  amount: uint,
  underwriter-approved: bool,
  company-approved: bool,
  regulator-approved: bool,
  executed: bool,
  memo: (string-ascii 256)
}
```

---

#### `get-transaction-nonce`
```clarity
(define-read-only (get-transaction-nonce))
```
Returns the next transaction ID that will be assigned.

---

#### `is-contract-initialized`
```clarity
(define-read-only (is-contract-initialized))
```
Returns whether the contract has been initialized.

---

## Error Codes

| Error Code | Constant | Description |
|------------|----------|-------------|
| u100 | ERR_UNAUTHORIZED | Caller is not authorized for this action |
| u101 | ERR_ALREADY_INITIALIZED | Contract has already been initialized |
| u102 | ERR_NOT_INITIALIZED | Contract has not been initialized |
| u103 | ERR_ALREADY_APPROVED | Party has already approved this transaction |
| u104 | ERR_INSUFFICIENT_APPROVALS | Not all required approvals received |
| u105 | ERR_INSUFFICIENT_BALANCE | Contract has insufficient balance |
| u106 | ERR_INVALID_AMOUNT | Amount must be greater than zero |
| u107 | ERR_ALREADY_EXECUTED | Transaction has already been executed |
| u108 | ERR_TRANSACTION_NOT_FOUND | Transaction ID does not exist |

## Deployment Guide

### Devnet Deployment

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy and initialize:
```clarity
(contract-call? .IPOEscrow initialize
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Initialize the contract with testnet addresses

### Mainnet Deployment

1. Review and audit the contract thoroughly

2. Configure mainnet settings in `settings/Mainnet.toml`

3. Ensure you have sufficient STX for deployment fees

4. Deploy using Clarinet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

5. Initialize with production addresses immediately after deployment

## Security Notes

### Best Practices

1. **Initialization**: Initialize the contract immediately after deployment to prevent unauthorized parties from setting themselves as authorized signers.

2. **Address Verification**: Carefully verify all three principal addresses during initialization. These cannot be changed after initialization.

3. **Transaction Review**: All authorized parties should independently verify transaction details before approving.

4. **Balance Monitoring**: Regularly check contract balance to ensure it matches expected deposits.

5. **Transaction IDs**: Transaction IDs increment sequentially starting from 0. Track these carefully.

### Security Considerations

- **Immutable Roles**: Once initialized, the three authorized parties cannot be changed. Choose addresses carefully.

- **Unanimous Approval**: All three parties must approve before any withdrawal can be executed. One uncooperative party can block withdrawals.

- **No Time Locks**: Transactions do not expire. Proposed transactions remain pending indefinitely.

- **Single Execution**: Each transaction can only be executed once, even if approved.

- **No Reversal**: Executed transactions cannot be reversed. Verify all details before execution.

- **Contract Control**: The contract holds funds directly. Ensure proper access control to authorized wallets.

### Audit Recommendations

Before mainnet deployment:

1. Conduct a professional smart contract audit
2. Perform extensive testing on devnet and testnet
3. Test all error conditions and edge cases
4. Verify gas costs for all operations
5. Test with realistic transaction volumes
6. Implement monitoring and alerting for mainnet deployment

## License

Please refer to the LICENSE file in the repository.

## Support

For issues, questions, or contributions, please open an issue in the project repository.

## Version History

- **1.0.0** - Initial release
  - Multi-signature escrow functionality
  - Three-party approval system
  - STX token support
  - Transaction proposal and execution system
