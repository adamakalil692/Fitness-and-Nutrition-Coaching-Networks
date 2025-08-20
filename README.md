# Fitness and Nutrition Coaching Networks

A comprehensive blockchain-based system for managing fitness and nutrition coaching relationships, built on the Stacks blockchain using Clarity smart contracts.

## Overview

This system provides a decentralized platform for fitness and nutrition coaching that includes:

- **Coach Certification Management**: Verify and manage coach credentials and specializations
- **Client Progress Tracking**: Secure tracking of client fitness goals and achievements
- **Meal Planning System**: Comprehensive nutrition planning and tracking capabilities
- **Workout Program Management**: Create, assign, and track workout programs
- **Health Data Sharing**: Secure, consent-based sharing of health metrics and biometric data
- **Outcome Measurement**: Transparent tracking of goal achievement and program effectiveness

## Architecture

The system consists of five interconnected smart contracts:

### 1. Coach Management Contract (`coach-management.clar`)
- Coach registration and certification
- Specialization tracking (nutrition, fitness, wellness)
- Reputation and rating system
- Coach profile management

### 2. Client Progress Contract (`client-progress.clar`)
- Client registration and profile management
- Goal setting and tracking
- Progress milestone recording
- Achievement verification

### 3. Meal Planning Contract (`meal-planning.clar`)
- Nutrition plan creation and management
- Meal tracking and logging
- Dietary restriction handling
- Nutritional goal monitoring

### 4. Workout Program Contract (`workout-program.clar`)
- Workout plan creation and assignment
- Exercise tracking and logging
- Program effectiveness measurement
- Fitness goal alignment

### 5. Health Data Sharing Contract (`health-data.clar`)
- Secure biometric data storage
- Consent-based data sharing
- Integration support for wearable devices
- Privacy-preserving health metrics

## Key Features

### Security & Privacy
- All health data is encrypted and consent-based
- Clients maintain full control over their data
- Coaches can only access authorized information
- Transparent audit trail for all interactions

### Transparency & Trust
- All coaching relationships are recorded on-chain
- Program effectiveness is measurable and verifiable
- Coach ratings and reviews are immutable
- Client progress is transparently tracked

### Integration Ready
- Designed to support wearable device integration
- Compatible with health app APIs
- Flexible data import/export capabilities
- Standardized data formats for interoperability

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for testing

### Installation

\`\`\`bash
# Clone the repository
git clone <repository-url>
cd fitness-coaching-contracts

# Install dependencies
npm install

# Run tests
npm test

# Deploy contracts (testnet)
clarinet deploy --testnet
\`\`\`

### Testing

The project includes comprehensive tests using Vitest:

\`\`\`bash
# Run all tests
npm test

# Run specific test file
npm test -- coach-management.test.js

# Run tests in watch mode
npm test -- --watch
\`\`\`

## Contract Interactions

### For Coaches
1. Register as a coach with certifications
2. Create meal plans and workout programs
3. Track client progress and outcomes
4. Receive ratings and build reputation

### For Clients
1. Register and set fitness/nutrition goals
2. Connect with certified coaches
3. Track meals, workouts, and biometrics
4. Share health data with consent
5. Monitor progress toward goals

## Data Models

### Coach Profile
- Principal ID
- Certifications and specializations
- Experience level and ratings
- Available services and pricing

### Client Profile
- Principal ID
- Health goals and preferences
- Current metrics and progress
- Privacy settings and consents

### Health Data
- Biometric measurements
- Workout logs and performance
- Nutrition intake and adherence
- Goal progress and milestones

## Security Considerations

- All sensitive data requires explicit consent
- Coaches cannot access client data without permission
- Data sharing is logged and auditable
- Emergency access protocols for health data

## Future Enhancements

- Integration with popular fitness apps
- AI-powered coaching recommendations
- Group coaching and community features
- Tokenized incentive systems
- Advanced analytics and reporting

## Contributing

Please read our contributing guidelines and code of conduct before submitting pull requests.

## License

This project is licensed under the MIT License - see the LICENSE file for details.
