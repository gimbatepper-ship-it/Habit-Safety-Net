# Habit-Safety-Net

Prevents zero-days with minimal viable actions.

## Overview

Habit-Safety-Net is a smart contract system built on the Stacks blockchain that helps users maintain habit streaks by providing a safety net mechanism. The system focuses on preventing "zero-days" (days where no action is taken) by implementing floor actions - minimal viable versions of habits that take just one minute to complete.

## Core Concept

The philosophy behind Habit-Safety-Net is simple: when life gets chaotic, doing something minimal is infinitely better than doing nothing. Rather than breaking a streak entirely, users can complete a "floor action" - a one-minute version of their habit - to keep momentum alive.

## Smart Contracts

### 1. Floor-Action-Engine

The Floor-Action-Engine contract defines and manages the one-minute versions of each habit. It allows users to:

- Register new habits with associated floor actions
- Track completion of floor actions
- Maintain a history of minimal viable completions
- Calculate streak consistency based on floor action usage

### 2. Streak-Protector

The Streak-Protector contract automatically suggests floor actions as midnight approaches. It provides:

- Real-time streak monitoring
- Automatic notifications for incomplete days
- Floor action suggestions based on user habits
- Grace period management for last-minute completions

## Key Features

- **Zero-Day Prevention**: Ensures users never completely break their streaks
- **Minimal Commitment**: Floor actions require only 1 minute
- **Automatic Suggestions**: Smart reminders near midnight
- **Streak Integrity**: Tracks both full and floor action completions
- **User Flexibility**: Custom floor actions for each habit

## Technical Stack

- **Blockchain**: Stacks
- **Language**: Clarity
- **Development Tool**: Clarinet
- **Testing Framework**: Vitest

## Getting Started

### Prerequisites

- Clarinet installed
- Node.js and npm
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/gimbatepper-ship-it/Habit-Safety-Net.git

# Navigate to project directory
cd Habit-Safety-Net

# Install dependencies
npm install

# Check contracts
clarinet check
```

### Running Tests

```bash
npm test
```

## Usage Example

1. **Register a Habit**: Define your main habit and its floor action
2. **Track Progress**: Complete either the full habit or the floor action each day
3. **Receive Reminders**: Get notifications near midnight if no action taken
4. **Maintain Streaks**: Use floor actions to prevent zero-days

## Contract Architecture

```
Habit-Safety-Net/
├── contracts/
│   ├── floor-action-engine.clar
│   └── streak-protector.clar
├── tests/
├── settings/
└── Clarinet.toml
```

## Design Principles

1. **Simplicity First**: Minimal complexity in implementation
2. **User Agency**: Users control their floor action definitions
3. **No Judgment**: Floor actions are celebrated, not penalized
4. **Streak Protection**: Primary goal is preventing complete breaks
5. **Time-Bounded**: Floor actions must be completable in 1 minute

## Development Workflow

1. Main branch contains initialization and documentation
2. Development branch contains all contracts and features
3. Pull requests merge development into main

## Contributing

Contributions are welcome! Please follow these guidelines:

- Write clean, well-documented Clarity code
- Ensure all tests pass before submitting
- Follow existing code style and patterns
- Update documentation for new features

## Security Considerations

- All contract functions include proper authorization checks
- User data is protected and only accessible by owners
- No cross-contract vulnerabilities (no trait usage)
- Tested for common smart contract vulnerabilities

## License

MIT License - See LICENSE file for details

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem.

## Contact

For questions or support, please open an issue on GitHub.

---

**Remember**: A one-minute floor action today keeps the zero-day away.
