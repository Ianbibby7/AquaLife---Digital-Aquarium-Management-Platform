# AquaLife - Digital Aquarium Management Platform

## Overview

AquaLife is a blockchain-based platform that revolutionizes aquarium management by providing aquarists with a decentralized system to track their fish, log maintenance activities, share knowledge, and earn rewards for community engagement. Built on the Stacks blockchain using Clarity smart contracts, AquaLife creates a transparent and immutable record of aquatic care while incentivizing best practices through the AquaLife Keeper Token (AKT).

## Features

### 🐠 Fish Catalog Management
- Register and track individual fish with detailed metadata
- Record scientific names, categories, and maintenance requirements
- Monitor fish health status and feeding schedules
- Track how long each fish has been in your aquarium

### 📊 Maintenance Tracking
- Log daily care activities (feeding, cleaning, water testing, treatments)
- Build a comprehensive maintenance history
- Receive token rewards for consistent care
- Automatic rank progression based on activity

### 💡 Community Knowledge Sharing
- Share aquarium care advice with other aquarists
- Categorize tips by topic (feeding, temperature, filtration, diseases)
- Earn rewards for contributing valuable insights
- Build reputation within the aquarist community

### 🏆 Achievement System
- Unlock achievements for reaching milestones
- Earn bonus tokens for major accomplishments
- Track your progress as an aquarist
- Display your dedication to the hobby

### 🪙 AKT Token Rewards
- **Maintenance Rewards**: 1.5 AKT per logged activity
- **Advice Rewards**: 2.5 AKT per shared tip
- **Achievement Rewards**: 7 AKT per unlocked milestone
- Maximum supply: 25,000 AKT (with 6 decimals)

## Technical Specifications

### Smart Contract Architecture

**Language**: Clarity (Stacks blockchain)

**Token Standard**: Custom fungible token implementation

**Data Structures**:
- Aquarist accounts with customizable profiles
- Fish catalog with comprehensive metadata
- Maintenance record history
- Community advice repository
- Achievement tracking system

### Key Functions

#### Public Functions

**`register-fish`**
```clarity
(register-fish 
  (fish-name (string-ascii 32))
  (scientific-name (string-ascii 24))
  (fish-category (string-ascii 12))
  (maintenance-level uint)
  (days-in-tank uint))
```
Registers a new fish to your aquarium catalog.

**`record-maintenance`**
```clarity
(record-maintenance
  (fish-id uint)
  (task-type (string-ascii 12))
  (description (string-ascii 64)))
```
Logs a maintenance activity and earns rewards.

**`post-advice`**
```clarity
(post-advice
  (fish-id uint)
  (advice-content (string-ascii 128))
  (advice-topic (string-ascii 12)))
```
Shares aquarium care advice with the community.

**`update-fish-status`**
```clarity
(update-fish-status
  (fish-id uint)
  (thriving bool))
```
Updates the health status of your fish.

**`unlock-achievement`**
```clarity
(unlock-achievement
  (achievement-name (string-ascii 12)))
```
Claims an achievement after meeting criteria.

**`update-display-name`**
```clarity
(update-display-name
  (new-name (string-ascii 24)))
```
Customizes your aquarist display name.

#### Read-Only Functions

- `get-aquarist-account`: Retrieve aquarist profile data
- `get-fish`: Get details about a specific fish
- `get-maintenance-record`: Access maintenance log entries
- `get-aquarium-advice`: View shared advice
- `get-achievement`: Check achievement status
- `get-name`, `get-symbol`, `get-decimals`, `get-balance`: Token information

## Getting Started

### Prerequisites
- Stacks wallet (Hiro Wallet, Xverse, etc.)
- STX tokens for transaction fees
- Clarinet for local development and testing

### Installation

1. Clone the repository:
```bash
git clone https://github.com/your-org/aqualife-platform.git
cd aqualife-platform
```

2. Install Clarinet:
```bash
curl -L https://github.com/hirosystems/clarinet/releases/download/v1.8.0/clarinet-linux-x64.tar.gz | tar xz
```

3. Run tests:
```bash
clarinet test
```

4. Deploy to testnet:
```bash
clarinet deploy --testnet
```

## Usage Examples

### Registering Your First Fish

```clarity
(contract-call? .aqualife register-fish 
  "Goldie" 
  "Carassius auratus" 
  "goldfish" 
  u2 
  u30)
```

### Logging Daily Feeding

```clarity
(contract-call? .aqualife record-maintenance 
  u1 
  "feeding" 
  "Fed standard flakes, good appetite")
```

### Sharing Care Advice

```clarity
(contract-call? .aqualife post-advice 
  u1 
  "Maintain water temperature between 65-72°F for optimal goldfish health" 
  "temperature")
```

### Claiming an Achievement

```clarity
(contract-call? .aqualife unlock-achievement "keeper-pro-15")
```

## Fish Categories

- **tropical**: Tropical fish requiring heated water
- **goldfish**: Coldwater goldfish species
- **betta**: Siamese fighting fish
- **cichlid**: African and South American cichlids
- **tetra**: Small schooling fish

## Tank Categories

- **freshwater**: Standard freshwater aquariums
- **saltwater**: Marine aquariums
- **reef**: Coral reef systems
- **coldwater**: Unheated aquariums

## Maintenance Level Scale

1. **Beginner**: Easy-care fish (goldfish, guppies)
2. **Novice**: Low-maintenance tropical fish
3. **Intermediate**: Regular care required
4. **Advanced**: Specialized care needs
5. **Expert**: Demanding species (discus, marine)

## Available Achievements

- **keeper-pro-15**: Complete 15 maintenance logs
- **collector-5**: Register 5 or more fish
- Additional achievements to be unlocked

## Token Economics

**Initial Supply**: 0 AKT  
**Maximum Supply**: 25,000 AKT  
**Decimals**: 6  
**Distribution**: Minted through platform engagement only

### Reward Distribution

- Regular maintenance activities contribute to circulating supply
- Community participation earns proportional rewards
- Achievement unlocks provide significant bonuses
- No pre-mine or founder allocation

## Security Considerations

- All fish records are owned by the registering principal
- Only fish keepers can update their fish status
- Maintenance logs are immutable once recorded
- Advice can only be posted once per fish per user
- Achievements can only be claimed once per aquarist
- Token supply is capped to prevent inflation

## Development Roadmap

- [x] Core contract implementation
- [x] Token reward system
- [x] Achievement framework
- [ ] Community voting on advice quality
- [ ] Fish breeding records
- [ ] Tank compatibility matching
- [ ] Mobile app integration
- [ ] NFT representations of rare fish

## Contributing

We welcome contributions from the aquarist and blockchain communities! Please see our contributing guidelines for more information.

### Development Setup

1. Fork the repository
2. Create a feature branch
3. Write comprehensive tests
4. Submit a pull request

## Testing

Run the full test suite:
```bash
clarinet test
```

Run specific test:
```bash
clarinet test tests/fish-registration_test.ts
```

## License

MIT License - See LICENSE file for details

## Support

- Documentation: [docs.aqualife.io](https://docs.aqualife.io)
- Discord: [discord.gg/aqualife](https://discord.gg/aqualife)
- Twitter: [@AquaLifePlatform](https://twitter.com/AquaLifePlatform)

## Acknowledgments

Built with ❤️ by the aquarist community for sustainable fishkeeping practices.

---

**Disclaimer**: AquaLife is a digital platform for tracking aquarium management. Always consult with veterinary professionals for fish health concerns. Token rewards are for engagement purposes and have no guaranteed monetary value.
