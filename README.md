A decentralized blockchain-based land registry system built on the Stacks blockchain using Clarity smart contracts. This system provides transparent, immutable, and secure title ownership records for real estate properties.

## Overview

LandFi Registry revolutionizes property ownership management by leveraging blockchain technology to create an unalterable record of land titles, transfers, and ownership history. The system eliminates intermediaries, reduces fraud, and provides instant verification of property ownership.

## Core Features

- **Property Registration**: Register new land parcels with detailed metadata including location, size, and zoning information
- **Ownership Transfer**: Secure transfer mechanism requiring approval from both current owner and new buyer
- **Title Verification**: Instant verification of property ownership and authenticity
- **Ownership History**: Complete, immutable audit trail of all ownership changes
- **Dispute Management**: Built-in dispute flagging and resolution system
- **Price Discovery**: Track historical sale prices and market valuations
- **Access Control**: Role-based permissions for registrars, owners, and public viewers

## Smart Contract Architecture

The LandFi Registry smart contract implements:

- **Property Records**: Comprehensive data structure storing property details, ownership, and status
- **Transfer Mechanism**: Two-step transfer process with buyer approval and seller confirmation
- **Registrar Authority**: Designated registrars can register new properties and resolve disputes
- **Public Queries**: Anyone can verify ownership and view property information
- **Event Logging**: All significant actions are logged for transparency

## Technical Specifications

- **Language**: Clarity
- **Platform**: Stacks Blockchain
- **Development Tool**: Clarinet CLI
- **Testing Framework**: Clarinet Test Suite

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js and npm

### Installation

```bash
cd landfi-registry
clarinet check
```

### Running Tests

```bash
clarinet test
```

## Contract Functions

### Administrative Functions
- `initialize-registrar`: Set up authorized registrars
- `register-property`: Create new property records
- `resolve-dispute`: Handle ownership disputes

### Owner Functions
- `initiate-transfer`: Begin property transfer process
- `approve-transfer`: Buyer accepts transfer terms
- `cancel-transfer`: Abort pending transfer
- `flag-dispute`: Report ownership issues

### Public Functions
- `get-property-info`: Retrieve property details
- `get-ownership-history`: View complete transfer history
- `verify-owner`: Confirm current ownership
- `get-property-count`: Total registered properties

## Security Considerations

- Only authorized registrars can register new properties
- Transfers require explicit approval from both parties
- Dispute flags prevent transfers until resolved
- All sensitive operations include ownership verification
- Immutable history prevents record tampering

## Use Cases

1. **Government Land Offices**: Modernize land registry systems
2. **Real Estate Transactions**: Streamline property transfers
3. **Title Insurance**: Instant verification reduces risk
4. **Property Development**: Clear ownership chain for development projects
5. **Legal Disputes**: Transparent history for resolving conflicts

## Future Enhancements

- Integration with geospatial mapping systems
- Multi-signature approval for high-value properties
- Automated property tax calculation
- Lien and mortgage recording
- Cross-border property registration

## License

MIT License

## Contributing

Contributions welcome. Please submit pull requests with clear descriptions of changes.

## Support

For issues or questions, please open a GitHub issue.
