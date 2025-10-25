# PropertyLedger Smart Contract

A decentralized real estate asset management system built on Stacks blockchain, secured by Bitcoin's consensus mechanism.

## Overview

PropertyLedger provides a transparent, immutable property ownership tracking solution that enables property owners, real estate agents, title companies, and buyers to manage real estate transactions with complete transparency. Every phase change and ownership transfer is permanently recorded on the blockchain, ensuring authenticity and preventing fraud throughout the property lifecycle.

## Features

- **Property Registration**: Record real estate assets with deed references and property details
- **Phase Management**: Track properties through multiple transaction stages (Listed, Under Contract, In Escrow, Transferred)
- **Ownership Transfer**: Securely transfer property ownership between parties with complete audit trails
- **Agent Authorization**: Property owners can authorize trusted real estate agents to manage their listings
- **Complete Transaction History**: Every property maintains a full chronological record of all transactions
- **Decentralized Trust**: All data is stored immutably on the Stacks blockchain

## Property Phase Flow

```
PHASE-LISTED (0) → PHASE-UNDER-CONTRACT (1) → PHASE-IN-ESCROW (2) → PHASE-TRANSFERRED (3)
```

## Core Functions

### Register Property
```clarity
(register-property (deed-reference (string-ascii 100)) 
                   (property-address (string-ascii 100)) 
                   (property-category (string-ascii 100)))
```
Creates a new property entry with deed reference and returns the unique property ID.

### Update Phase
```clarity
(update-property-phase (property-id uint) 
                       (new-phase uint) 
                       (location-detail (string-ascii 100)) 
                       (notes (string-ascii 256)))
```
Updates a property's transaction phase. Only the active owner or authorized agents can perform this action.

### Transfer Ownership
```clarity
(transfer-ownership (property-id uint) 
                    (new-owner principal) 
                    (location-detail (string-ascii 100)) 
                    (notes (string-ascii 256)))
```
Transfers property ownership to a new owner and automatically sets phase to IN-ESCROW for processing.

### Agent Management
```clarity
(authorize-agent (agent principal))
(revoke-agent (agent principal))
```
Property owners can authorize or revoke real estate agent permissions for managing their properties.

## Read-Only Functions

- `get-property`: Retrieve complete property information
- `get-transaction`: Fetch specific transaction record details
- `get-transaction-count`: Get total number of transactions for a property
- `is-agent-authorized`: Check if an agent is authorized by a property owner

## Data Structure

### Property Record
- `deed-reference`: Legal deed or title reference number
- `original-owner`: Principal who registered the property
- `active-owner`: Principal who currently owns the property
- `phase`: Current transaction phase (0-3)
- `registered-at`: Block height when property was registered
- `modified-at`: Block height of last modification
- `property-address`: Full property address
- `property-category`: Type of property (residential, commercial, land, etc.)

### Transaction Record
- `participant`: Principal who performed the transaction
- `phase`: Phase at time of transaction
- `location-detail`: Property location or relevant detail
- `recorded-at`: Block height when transaction occurred
- `notes`: Additional context or transaction details

## Use Cases

- **Real Estate Transactions**: Track property sales from listing to closing
- **Title Management**: Maintain immutable records of property ownership
- **Property Investment**: Monitor portfolio properties and transaction history
- **Real Estate Agencies**: Manage client properties with authorized agent access
- **Legal Documentation**: Provide blockchain-verified property transaction records
- **Fraud Prevention**: Ensure authenticity of property ownership claims

## Error Codes

- `u100`: Administrator-only operation attempted by non-administrator
- `u101`: Property not found
- `u102`: Unauthorized action - user lacks permission
- `u103`: Property already exists
- `u104`: Invalid phase code provided

## Security Features

- Deed reference verification for authenticity
- Permission verification for all state-changing operations
- Authorization system for real estate agent access
- Immutable audit trail of all property transactions
- Blockchain-secured ownership records

## Integration Examples

### For Property Owners
1. Register property with deed reference and address
2. Authorize real estate agents to manage listings
3. Monitor transaction history and phase changes
4. Transfer ownership upon sale completion

### For Real Estate Agents
1. Request authorization from property owners
2. Update property phases as transactions progress
3. Facilitate ownership transfers during closing
4. Maintain transparent transaction records for clients

### For Title Companies
1. Verify property ownership on blockchain
2. Validate transaction history and deed references
3. Process ownership transfers with blockchain verification
4. Provide immutable proof of property transfers

### For Buyers
1. Verify property ownership before purchase
2. Review complete transaction history
3. Receive ownership transfer on blockchain
4. Maintain permanent record of property acquisition

## Benefits

- **Transparency**: All parties can verify property ownership and transaction history
- **Security**: Bitcoin-secured records prevent fraud and tampering
- **Efficiency**: Streamlined property transfers with automated record-keeping
- **Accessibility**: 24/7 access to property information and transaction records
- **Trust**: Decentralized system eliminates need for intermediary trust

## Contributing

Contributions are welcome! Please submit issues and pull requests for any improvements or bug fixes.