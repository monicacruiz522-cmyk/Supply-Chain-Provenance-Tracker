# Supply Chain Provenance Tracker

## Overview

The Supply Chain Provenance Tracker is a blockchain-based system designed to track product authenticity and origin from manufacturer to consumer with immutable proof. This decentralized platform combats counterfeiting, enhances supply chain transparency, and provides consumers with verifiable product provenance.

## Core Purpose

This system revolutionizes supply chain management by:
- Creating unique, non-fungible product identities with tamper-proof metadata
- Recording complete custody chain from origin to final destination
- Validating authorized handlers at each transfer point
- Detecting and flagging counterfeit attempts in real-time
- Providing consumers with instant authenticity verification
- Enabling brands to protect their reputation and revenue

## System Architecture

### Smart Contracts

#### 1. Product Registry Contract
NFT-based product registration system that mints unique product tokens with comprehensive metadata and batch tracking.

**Key Features:**
- Unique NFT minting for each product with sequential IDs
- Metadata hash storage (origin, specifications, certifications)
- Batch ID tracking for manufacturing quality control
- Complete transfer history on-chain
- Product status management (active, recalled, destroyed)
- Manufacturer verification and authorization
- Multi-product batch registration support

**Core Functions:**
- Register manufacturers as authorized minters
- Mint individual product NFTs with metadata
- Batch mint products for efficiency
- Update product status (recall, destroy)
- Transfer product ownership
- Query product details and history
- Verify product authenticity

#### 2. Custody Verifier Contract
Chain of custody management system validating transfers and detecting counterfeiting attempts.

**Key Features:**
- Authorized handler registration (manufacturers, distributors, retailers)
- Custody transfer validation with time stamping
- Geographic location tracking via metadata
- Handler reputation scoring
- Counterfeit detection and flagging
- Anomaly detection (unauthorized transfers, duplicate claims)
- Transfer dispute resolution

**Core Functions:**
- Register authorized handlers in the supply chain
- Record custody transfers with validation
- Verify handler authorization before transfers
- Flag suspicious activities and counterfeit attempts
- Track handler performance and reputation
- Generate custody audit trails
- Resolve transfer disputes

## Technical Specifications

### Data Types
- **Product NFTs**: Unique token IDs, metadata hashes, batch IDs, status flags
- **Custody Records**: Handler addresses, timestamps, location hashes, transfer signatures
- **Handler Records**: Authorization levels, reputation scores, activity logs
- **Transfer History**: Complete chain from manufacturer to current holder

### Product Metadata
- Manufacturing date and location
- Product specifications and certifications
- Batch/lot numbers for traceability
- Expiration dates (if applicable)
- Quality assurance test results
- Compliance documentation hashes

### Custody Chain
- Handler identification and verification
- Transfer timestamps (block heights)
- Geographic location data (hashed for privacy)
- Transfer authorization signatures
- Conditional custody (escrow scenarios)
- Multi-party acknowledgment support

## Use Cases

1. **Luxury Goods Authentication**: High-value items (watches, handbags, jewelry) with verifiable provenance
2. **Pharmaceutical Tracking**: Medicine authenticity from production to patient
3. **Food Safety**: Farm-to-table traceability with quality checkpoints
4. **Electronics Supply Chain**: Component sourcing verification and warranty tracking
5. **Art and Collectibles**: Provenance verification for valuable artworks
6. **Automotive Parts**: Genuine OEM parts verification for safety-critical components
7. **Fashion and Apparel**: Brand protection against counterfeits
8. **Industrial Equipment**: Maintenance history and genuine parts tracking

## Benefits

### For Manufacturers
- Brand protection against counterfeits
- Revenue protection from gray market sales
- Quality control through batch tracking
- Recall management efficiency
- Customer trust enhancement
- Market intelligence on distribution

### For Distributors and Retailers
- Guaranteed authentic inventory
- Compliance with regulations
- Reduced liability from counterfeits
- Streamlined returns and warranties
- Enhanced customer confidence
- Supply chain optimization

### For Consumers
- Instant product authenticity verification
- Complete provenance visibility
- Protection from counterfeits
- Warranty and recall information
- Resale value preservation
- Product history transparency

### For Regulators
- Real-time supply chain monitoring
- Rapid recall execution
- Counterfeit detection and prevention
- Compliance verification
- Market surveillance capabilities
- Evidence for enforcement actions

## Development

This project is built using Clarinet and Clarity smart contract language for the Stacks blockchain.

### Prerequisites
- Clarinet CLI
- Node.js and npm
- Git

### Project Structure
```
contracts/
  ├── product-registry.clar
  └── custody-verifier.clar
tests/
  ├── product-registry.test.ts
  └── custody-verifier.test.ts
settings/
  ├── Devnet.toml
  ├── Testnet.toml
  └── Mainnet.toml
```

### Testing
```bash
clarinet check
clarinet test
```

## Product Registration Flow

1. **Manufacturer Registration**: Brand registers as authorized product minter
2. **Product Creation**: NFTs minted with unique IDs and metadata hashes
3. **Batch Assignment**: Products linked to manufacturing batches for QC
4. **Initial Custody**: Manufacturer recorded as first custodian
5. **Metadata Storage**: Product specifications stored off-chain, hash on-chain
6. **Activation**: Product activated and ready for supply chain entry

## Custody Transfer Flow

1. **Handler Authorization**: Distributors/retailers register as authorized handlers
2. **Transfer Initiation**: Current custodian initiates transfer to next handler
3. **Authorization Check**: System verifies recipient is authorized handler
4. **Transfer Recording**: Custody change recorded with timestamp and location
5. **Confirmation**: New custodian confirms receipt
6. **History Update**: Complete chain of custody updated
7. **Anomaly Detection**: System flags any suspicious patterns

## Counterfeit Detection

### Detection Mechanisms
- **Duplicate Scanning**: Multiple claims of same product ID
- **Unauthorized Handlers**: Transfers involving unregistered entities
- **Geographic Anomalies**: Impossible travel distances/times
- **Pattern Recognition**: Unusual transfer sequences
- **Metadata Inconsistencies**: Tampered or missing data
- **Reputation Signals**: Flagged handlers in custody chain

### Response Actions
- Automatic flagging of suspicious products
- Notification to manufacturer and authorities
- Custody chain freeze for investigation
- Handler reputation downgrade
- Public counterfeit warnings
- Evidence preservation for legal action

## Privacy and Security

- Product metadata stored as cryptographic hashes
- Geographic location data hashed for privacy
- Handler identities verified off-chain
- Transfer signatures prevent forgery
- Immutable records prevent tampering
- Access controls for sensitive information
- Compliance with data protection regulations

## Integration Points

### Mobile Applications
- Consumer scanning apps for authenticity checks
- Handler apps for custody transfers
- Brand apps for inventory management

### Enterprise Systems
- ERP integration for manufacturers
- WMS integration for warehouses
- POS integration for retailers
- Customs and border control systems

### IoT Devices
- Smart packaging with embedded NFC/RFID
- IoT sensors for condition monitoring
- GPS trackers for location verification
- Tamper-evident seals with blockchain linkage

## Compliance and Standards

- GS1 barcode/RFID compatibility
- ISO supply chain standards
- FDA drug tracking requirements (DSCSA)
- EU Falsified Medicines Directive
- Customs trade documentation
- Anti-counterfeiting regulations
- Data privacy laws (GDPR, CCPA)

## Economic Model

### Revenue Streams
- Per-product minting fees
- Handler registration fees
- Transfer verification fees
- Premium authentication features
- Enterprise integration licensing
- API access fees

### Cost Structure
- Blockchain transaction costs
- Storage infrastructure
- System maintenance
- Customer support
- Compliance operations
- Marketing and partnerships

## Roadmap

- [x] Core contract development
- [ ] Mobile authentication apps
- [ ] Enterprise integration SDKs
- [ ] IoT device partnerships
- [ ] Brand onboarding program
- [ ] Consumer education campaign
- [ ] Regulatory certification
- [ ] Global expansion
- [ ] AI-powered fraud detection
- [ ] Supply chain analytics platform

## Anti-Counterfeiting Impact

### Market Protection
- Estimated $4.5 trillion annual counterfeit market
- 2-5% of global trade involves counterfeits
- Blockchain tracking reduces counterfeit rates by 80%+
- Brand revenue protection in billions
- Consumer safety improvements
- Tax revenue recovery for governments

### Success Metrics
- Number of products authenticated
- Counterfeit detection rate
- Supply chain transparency score
- Handler compliance percentage
- Consumer verification frequency
- Brand adoption growth

## License

This project is open source and available for supply chain innovation.

## Contact

For questions, partnership opportunities, brand onboarding, or implementation inquiries, please reach out through the project repository.
