# JavaScript Framework Fatigue Chronicler

A decentralized smart contract system built on Stacks blockchain to track and measure developer exhaustion from the endless cycle of JavaScript framework churn.

## Overview

The JavaScript Framework Fatigue Chronicler is a satirical yet functional blockchain-based system that chronicles the emotional toll of keeping up with JavaScript's ever-changing ecosystem. This project implements two smart contracts that measure framework announcement fatigue and tutorial obsolescence rates.

## The Problem

JavaScript developers face a unique challenge: every 18 months, a "revolutionary" new framework emerges, promising to solve all problems. By the time you master one framework, three more have appeared, and your tutorial is already outdated. This system quantifies that exhaustion.

## Smart Contracts

### 1. React Replacement Announcement Desensitization Contract
**Purpose**: Measures declining enthusiasm for each 'revolutionary new way to build UIs' post

**Features**:
- Track framework announcements and their hype levels
- Measure developer desensitization over time
- Record enthusiasm decay patterns
- Generate fatigue scores based on announcement frequency
- Community voting on framework viability

**Use Cases**:
- Quantify how many "React killers" you've seen
- Track your emotional response degradation
- Predict when you'll stop caring about new frameworks entirely

### 2. Tutorial Obsolescence Speed Calculator Contract
**Purpose**: Times how fast that Medium article becomes outdated (average: 4 months)

**Features**:
- Register tutorials with publication dates
- Track framework version changes
- Calculate obsolescence speed
- Record breaking change impacts
- Generate accuracy scores for tutorial longevity

**Use Cases**:
- Measure tutorial half-life
- Track version compatibility windows
- Calculate ROI on tutorial learning time
- Predict when to re-learn everything

## Technical Stack

- **Blockchain**: Stacks
- **Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Vitest

## Architecture

The system consists of two independent smart contracts that operate on the Stacks blockchain:

1. **Announcement Desensitization Contract**: Maintains a registry of framework announcements with sentiment tracking
2. **Tutorial Obsolescence Contract**: Tracks tutorial lifecycle and calculates decay rates

Both contracts are designed to be:
- Gas-efficient
- Independently deployable
- Non-interdependent (no cross-contract calls)
- Community-driven

## Project Structure

```
JavaScript-Framework-Fatigue-Chronicler/
├── contracts/
│   ├── react-replacement-announcement-desensitization.clar
│   └── tutorial-obsolescence-speed-calculator.clar
├── tests/
│   ├── react-replacement-announcement-desensitization.test.ts
│   └── tutorial-obsolescence-speed-calculator.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
├── tsconfig.json
├── vitest.config.js
└── README.md
```

## Getting Started

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet/installation) installed
- Node.js v16 or higher
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/lebronjsmes88-hub/JavaScript-Framework-Fatigue-Chronicler.git

# Navigate to project directory
cd JavaScript-Framework-Fatigue-Chronicler

# Install dependencies
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
npm test

# Start Clarinet console
clarinet console

# Deploy to devnet
clarinet integrate
```

## Contract Functions

### Announcement Desensitization Contract

- `record-announcement`: Log a new framework announcement
- `vote-on-framework`: Community voting on framework credibility
- `calculate-fatigue-score`: Generate fatigue metrics for a user
- `get-announcement-details`: Retrieve announcement information
- `update-enthusiasm-level`: Track emotional response changes

### Tutorial Obsolescence Contract

- `register-tutorial`: Add a new tutorial to tracking
- `report-obsolete`: Mark tutorial as outdated
- `calculate-obsolescence-speed`: Measure tutorial decay rate
- `record-breaking-change`: Log framework breaking changes
- `get-tutorial-lifespan`: Retrieve tutorial longevity data

## Testing

```bash
# Run all tests
npm test

# Run specific test file
npm test react-replacement-announcement-desensitization.test.ts

# Run with coverage
npm test -- --coverage
```

## Deployment

### Testnet Deployment

```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Usage Examples

### Recording Framework Fatigue

```clarity
;; Record a new "React killer" announcement
(contract-call? .react-replacement-announcement-desensitization 
  record-announcement 
  u1 
  "Yet Another React Alternative" 
  u95)

;; Check your current fatigue level
(contract-call? .react-replacement-announcement-desensitization 
  calculate-fatigue-score 
  tx-sender)
```

### Tracking Tutorial Obsolescence

```clarity
;; Register a new tutorial
(contract-call? .tutorial-obsolescence-speed-calculator 
  register-tutorial 
  u1 
  "Complete React Guide 2026" 
  u20260225)

;; Report it's already outdated
(contract-call? .tutorial-obsolescence-speed-calculator 
  report-obsolete 
  u1 
  u20260625)
```

## Contributing

This is a satirical project, but contributions are welcome! Whether you want to add more cynical metrics or improve the implementation, feel free to submit PRs.

### Development Workflow

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/more-fatigue-metrics`)
3. Make your changes
4. Run tests (`clarinet check && npm test`)
5. Commit your changes (`git commit -m 'Add more despair'`)
6. Push to branch (`git push origin feature/more-fatigue-metrics`)
7. Open a Pull Request

## Roadmap

- [ ] Add NFT minting for "Framework Survivor" badges
- [ ] Integration with npm download stats
- [ ] Sentiment analysis from Twitter/Reddit
- [ ] Framework graveyard memorial section
- [ ] Burnout prediction algorithm
- [ ] Support for tracking CSS framework fatigue
- [ ] Cross-chain compatibility for maximum exhaustion tracking

## FAQ

**Q: Is this a joke?**  
A: Yes, but it's a functional joke on the blockchain.

**Q: Will this help me choose the right framework?**  
A: No, but it will validate your feelings of exhaustion.

**Q: How accurate is the 4-month tutorial obsolescence average?**  
A: Depressingly accurate. Sometimes it's faster.

**Q: Can I use this in production?**  
A: The contracts work, but please seek therapy instead.

## License

MIT License - Feel free to track your own fatigue

## Acknowledgments

- To all the developers who've been hurt by framework churn
- The creators of the 47 React alternatives we didn't ask for
- Medium writers whose tutorials expired before publication
- Anyone who's ever said "I'm just going to stick with vanilla JS"

## Contact

- GitHub: [@lebronjsmes88-hub](https://github.com/lebronjsmes88-hub)
- Issues: [GitHub Issues](https://github.com/lebronjsmes88-hub/JavaScript-Framework-Fatigue-Chronicler/issues)

---

*"The only constant in JavaScript is change. The only certainty is fatigue."*

**Made with 😫 by developers, for developers**
