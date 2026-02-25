# Microservices-Regret-Intensity-Gauge

> Measures your nostalgia for the monolith after dealing with 47 services to change one button color.

## Overview

The Microservices-Regret-Intensity-Gauge is a blockchain-based smart contract system built on the Stacks blockchain using Clarity. This project provides a humorous yet insightful way to track and measure the complexity and challenges that come with microservices architecture.

## Concept

As systems grow and evolve from monolithic architectures to distributed microservices, developers often find themselves navigating increasing complexity. This project captures that experience through two key metrics:

1. **Distributed Tracing Prayer Frequency** - Tracks how often developers find themselves desperately searching through logs across multiple services
2. **Service Mesh Complexity Comprehension Score** - Measures the team's actual understanding of their own architecture

## Architecture

The system consists of two primary smart contracts:

### 1. Distributed Tracing Prayer Frequency Contract
- Counts and tracks debugging sessions across distributed services
- Records timestamps and service interaction patterns
- Provides metrics on cross-service debugging complexity
- Maintains historical data for trend analysis

### 2. Service Mesh Complexity Comprehension Score Contract
- Evaluates team understanding of the overall system architecture
- Tracks service dependencies and relationships
- Calculates comprehension scores based on documented vs. actual architecture
- Identifies knowledge gaps and areas of confusion

## Features

- **Immutable Record Keeping**: All metrics are stored on-chain for permanent, tamper-proof records
- **Privacy-Focused**: No personal data is stored, only anonymized metrics
- **Real-time Tracking**: Updates can be recorded as events occur
- **Historical Analysis**: Query past data to identify trends and patterns
- **Decentralized**: No single point of failure or control

## Technology Stack

- **Blockchain**: Stacks (Bitcoin-secured blockchain)
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Vitest & Clarinet Test Framework

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for testing)
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/lamineyamal120013-debug/Microservices-Regret-Intensity-Gauge.git

# Navigate to the project directory
cd Microservices-Regret-Intensity-Gauge

# Install dependencies
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
clarinet test

# Open Clarinet console
clarinet console
```

## Smart Contract Functions

### Distributed Tracing Prayer Frequency Contract

- `record-prayer`: Log a new debugging session
- `get-prayer-count`: Retrieve total prayer count for a user
- `get-prayer-history`: View historical debugging sessions
- `calculate-intensity`: Compute the current regret intensity level

### Service Mesh Complexity Comprehension Score Contract

- `record-comprehension-test`: Log a team's architecture understanding assessment
- `get-comprehension-score`: Retrieve current comprehension level
- `update-service-count`: Update the total number of services in the mesh
- `calculate-complexity-ratio`: Determine the complexity-to-comprehension ratio

## Testing

```bash
# Run all tests
npm test

# Run specific test file
npm test tests/distributed-tracing-prayer-frequency.test.ts
```

## Deployment

### Testnet Deployment

```bash
# Deploy to testnet
clarinet deployments generate --testnet

# Apply deployment
clarinet deployments apply -p testnet
```

### Mainnet Deployment

```bash
# Generate deployment plan
clarinet deployments generate --mainnet

# Review and apply
clarinet deployments apply -p mainnet
```

## Use Cases

1. **Development Team Retrospectives**: Use the data to facilitate honest discussions about architecture decisions
2. **Technical Debt Tracking**: Quantify the impact of complexity on development velocity
3. **Architecture Decision Records**: Provide data-driven insights for future architectural choices
4. **Onboarding Metrics**: Measure how long it takes new team members to understand the system

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes with co-author attribution
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Security Considerations

- All contract functions include proper authorization checks
- Input validation is performed on all user-supplied data
- No external dependencies that could introduce vulnerabilities
- Read-only functions are clearly marked to prevent state changes

## Roadmap

- [ ] Add integration with popular observability tools (Datadog, New Relic)
- [ ] Implement dashboard for visualization
- [ ] Create API for external metric ingestion
- [ ] Add multi-team support with privacy controls
- [ ] Develop predictive analytics for regret intensity forecasting

## License

MIT License - see LICENSE file for details

## Acknowledgments

- Built with [Clarinet](https://github.com/hirosystems/clarinet) by Hiro
- Inspired by the collective experience of developers everywhere who've navigated the microservices journey
- Special thanks to all who've muttered "this would have been easier as a monolith"

## Contact

- GitHub: [@lamineyamal120013-debug](https://github.com/lamineyamal120013-debug)
- Project Link: https://github.com/lamineyamal120013-debug/Microservices-Regret-Intensity-Gauge

## Disclaimer

This project is intended to be both functional and humorous. While it addresses real challenges in microservices architecture, it's also meant to bring some levity to the development process. May your services be loosely coupled and your regret levels low!
