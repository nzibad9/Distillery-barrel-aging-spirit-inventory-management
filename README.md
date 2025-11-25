# Distillery Barrel Aging Spirit Inventory Management

A craft spirits platform built on the Stacks blockchain for tracking barrel locations, monitoring aging periods, and managing production batches with complete transparency and traceability.

## Overview

This smart contract system enables distilleries to manage barrel inventory, track aging processes, coordinate warehouse operations, and optimize spirit maturation through decentralized record-keeping.

## Features

### Barrel Inventory Tracking
- Comprehensive barrel registration with unique identifiers
- Location tracking across multiple warehouse zones
- Barrel capacity and current fill level monitoring
- Barrel type classification (bourbon, sherry, wine casks, etc.)
- Acquisition date and provenance documentation

### Aging Duration Management
- Start date recording for aging periods
- Real-time age calculation based on block height
- Target maturation milestones and alerts
- Aging profile documentation
- Temperature and humidity condition tracking

### Warehouse Location Management
- Multi-warehouse facility support
- Zone and rack position tracking
- Movement history and relocation records
- Capacity planning and optimization
- Environmental monitoring by location

### Tasting Coordination
- Scheduled tasting sessions for quality control
- Tasting notes and sensory evaluation records
- Blender and master distiller assessments
- Flavor profile development tracking
- Decision logging for bottling vs. continued aging

### Spirit Maturation Optimization
- Data-driven aging recommendations
- Barrel usage lifecycle management
- Yield prediction and waste minimization
- Batch consistency tracking
- Quality assurance protocols

## Smart Contracts

### barrel-aging-coordinator
The core contract managing barrel inventory, aging tracking, warehouse locations, tasting records, and maturation optimization for distillery operations.

## Technology Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for testnet/mainnet deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/nzibad9/Distillery-barrel-aging-spirit-inventory-management.git

# Navigate to project directory
cd Distillery-barrel-aging-spirit-inventory-management

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Development

```bash
# Start Clarinet console
clarinet console

# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Contract Architecture

The system uses a modular design with the following key components:

1. **Barrel Registry**: Stores barrel metadata, specifications, and unique identifiers
2. **Aging Tracker**: Monitors maturation periods and calculates current age
3. **Location Manager**: Handles warehouse zones and barrel positioning
4. **Tasting Records**: Documents quality control evaluations
5. **Optimization Engine**: Analyzes data for production improvements

## Use Cases

- **Craft Distilleries**: Complete barrel inventory and aging management
- **Large-Scale Operations**: Multi-warehouse coordination and optimization
- **Quality Control**: Systematic tasting schedules and assessments
- **Regulatory Compliance**: Transparent age statements and provenance
- **Investment Tracking**: Barrel ownership and valuation for investors

## Data Privacy

All distillery data is stored on-chain with privacy considerations:
- Proprietary recipes and blending formulas can be hashed
- Public transparency for age statements and authenticity
- Access controls for sensitive production information
- Tamper-proof records for regulatory compliance

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with clear description

## Testing

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/barrel-aging-coordinator_test.ts

# Check contract syntax
clarinet check
```

## Security

- All contracts undergo thorough testing before deployment
- Production-critical functions include validation checks
- Access controls protect barrel ownership and modifications
- Immutable aging records prevent tampering
- Regular security audits recommended for production use

## License

MIT License - see LICENSE file for details

## Support

For questions, issues, or feature requests:
- Open an issue on GitHub
- Contact the development team
- Review documentation in `/docs`

## Roadmap

- [ ] IoT sensor integration for environmental monitoring
- [ ] NFT representations for barrel ownership
- [ ] Auction platform for aged spirits
- [ ] Predictive analytics for optimal bottling times
- [ ] Integration with bottling line systems
- [ ] Secondary market for barrel trading

## Acknowledgments

Built with Clarity on the Stacks blockchain to bring transparency and efficiency to craft spirits production management.

---

**Crafted for Distillers, Aged with Care** 🥃
