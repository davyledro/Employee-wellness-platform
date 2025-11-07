# Employee Wellness Platform

## Overview

The Employee Wellness Platform is a blockchain-based corporate health program that manages fitness challenges, mental health resources, biometric screening, and wellness incentives. This decentralized system ensures transparency in wellness program administration while protecting employee health data privacy.

## Purpose

This platform revolutionizes corporate wellness programs by:

- **Organizing Wellness Challenges**: Create and manage company-wide fitness and health competitions
- **Providing Health Resources**: Curate and distribute mental health and wellness resources
- **Scheduling Screenings**: Coordinate biometric health screenings and assessments
- **Tracking Participation**: Monitor employee engagement in wellness activities
- **Distributing Incentives**: Fairly allocate rewards and incentives based on participation

## Key Features

### Challenge Management
- Create customizable wellness challenges with specific goals and durations
- Track participant registration and progress
- Automated challenge completion verification

### Resource Distribution
- Catalog of mental health and wellness resources
- Resource access tracking
- Content categorization and tagging

### Screening Coordination
- Schedule biometric screening appointments
- Track screening completion rates
- Maintain confidential health assessment records

### Participation Tracking
- Comprehensive activity logging
- Point-based participation system
- Real-time leaderboards and statistics

### Incentive Distribution
- Transparent reward allocation
- Multiple reward types (points, tokens, benefits)
- Automated distribution upon milestone achievement

## Smart Contract Architecture

### Wellness Coordinator Contract

The core `wellness-coordinator` contract manages:

- **Challenge Registry**: Stores all active and completed challenges
- **Participant Records**: Maintains engagement history and achievements
- **Resource Library**: Organizes wellness content and materials
- **Screening Schedule**: Manages appointment booking and completion
- **Incentive Pool**: Handles reward distribution logic

## Data Structures

### Challenge
- Challenge ID
- Challenge name and description
- Start and end dates
- Goal metrics
- Participant list
- Completion status

### Participant
- Employee ID
- Total points earned
- Challenges completed
- Resources accessed
- Screenings completed
- Rewards claimed

### Resource
- Resource ID
- Category (mental health, fitness, nutrition, etc.)
- Access count
- Last updated timestamp

### Screening
- Screening ID
- Participant ID
- Scheduled date
- Completion status
- Result reference (encrypted)

## Security & Privacy

- Employee health data is referenced via encrypted identifiers
- Only aggregated statistics are stored on-chain
- Access controls ensure data privacy compliance
- HIPAA-compliant data handling practices

## Use Cases

### Corporate HR Departments
- Launch company-wide wellness initiatives
- Track ROI on wellness programs
- Generate participation reports

### Employees
- Join challenges and track progress
- Access wellness resources
- Claim earned incentives

### Wellness Vendors
- Provide verified screening services
- Integrate wellness content
- Track service delivery

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for testing
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/davyledro/Employee-wellness-platform.git

# Navigate to project directory
cd Employee-wellness-platform

# Install dependencies
npm install

# Run tests
clarinet test

# Check contract syntax
clarinet check
```

### Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Contract Functions

### Administrative Functions
- `create-challenge`: Launch new wellness challenge
- `add-resource`: Add wellness resource to library
- `schedule-screening`: Book biometric screening

### Participant Functions
- `register-for-challenge`: Join a wellness challenge
- `log-activity`: Record wellness activity
- `access-resource`: View wellness resource
- `complete-screening`: Mark screening as done
- `claim-incentive`: Redeem earned rewards

### Query Functions
- `get-challenge-details`: Retrieve challenge information
- `get-participant-stats`: View participant metrics
- `get-resource-info`: Access resource details
- `get-screening-status`: Check screening completion

## Testing

```bash
# Run all tests
npm test

# Run specific test file
npm test tests/wellness-coordinator.test.ts

# Generate coverage report
npm run coverage
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## Compliance

This platform is designed to comply with:
- HIPAA (Health Insurance Portability and Accountability Act)
- ADA (Americans with Disabilities Act)
- GINA (Genetic Information Nondiscrimination Act)
- State and federal privacy regulations

## License

MIT License - See LICENSE file for details

## Support

For questions or issues:
- Open a GitHub issue
- Contact: davyledro@gmail.com
- Documentation: [Link to detailed docs]

## Roadmap

- [ ] Integration with fitness tracking devices
- [ ] Mobile app companion
- [ ] Advanced analytics dashboard
- [ ] Multi-language support
- [ ] Third-party wellness provider integrations

## Acknowledgments

Built with Clarity smart contracts on the Stacks blockchain for transparent and secure wellness program management.
