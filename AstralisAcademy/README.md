# 🌟 Astralis Academy Smart Contract

**Elite space academies where cadets compete in stellar challenges for cosmic honors and STX scholarships**

*Astralis = Of the Stars, Shaping the Future of Space Exploration*

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Contract Architecture](#contract-architecture)
- [Installation & Deployment](#installation--deployment)
- [Usage Guide](#usage-guide)
- [Functions Reference](#functions-reference)
- [Error Codes](#error-codes)
- [Security Considerations](#security-considerations)
- [Contributing](#contributing)
- [License](#license)

## 🌌 Overview

Astralis Academy is a decentralized space academy built on the Stacks blockchain where cadets can enroll in stellar navigation challenges, compete for graduation, and earn STX scholarships. The smart contract manages challenge creation, cadet enrollment, performance evaluation, and reward distribution in a gamified educational environment.

### Key Concepts

- **Challenges**: Space navigation missions with specific stellar maps and optimal routes
- **Cadets**: Participants who enroll in challenges and submit navigation sequences
- **Instructors**: Challenge creators who design missions and contribute initial funding
- **Scholarships**: STX rewards distributed to graduating cadets
- **Academy Commander**: Contract administrator with special privileges

## ✨ Features

### 🎯 Core Functionality
- **Challenge Creation**: Instructors can launch time-limited stellar navigation challenges
- **Cadet Enrollment**: Pay enrollment fees to participate in active challenges
- **Automated Grading**: Navigation sequences are compared against optimal solutions
- **Scholarship Distribution**: Graduating cadets receive proportional STX rewards
- **Performance Tracking**: Comprehensive statistics for each cadet's academy journey

### 📊 Advanced Features
- **Streak Tracking**: Monitor consecutive graduations and elite performance streaks
- **Dynamic Pricing**: Adjustable enrollment fees for different challenge difficulty levels
- **Emergency Controls**: Academy commander can intervene in exceptional circumstances
- **Fund Management**: Transparent scholarship fund management and withdrawal capabilities

## 🏗️ Contract Architecture

### Data Structures

#### Challenge Storage
```clarity
astralis-challenges: {
  challenge-id: uint,
  stellar-map: string-ascii,
  optimal-navigation-sequence: string-ascii,
  academy-instructor: principal,
  mission-launch-block: uint,
  mission-complete-block: uint,
  scholarship-pool: uint,
  enlisted-cadets: uint,
  graduating-cadets: uint,
  is-completed: bool,
  is-graded: bool
}
```

#### Cadet Submissions
```clarity
cadet-submissions: {
  challenge-id: uint,
  cadet: principal,
  navigation-sequence: string-ascii,
  enlisted-at: uint,
  is-graduate: optional bool,
  scholarships-claimed: bool
}
```

#### Cadet Records
```clarity
cadet-records: {
  cadet: principal,
  challenges-attempted: uint,
  challenges-graduated: uint,
  total-scholarships: uint,
  graduation-streak: uint,
  elite-streak: uint
}
```

## 🚀 Installation & Deployment

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for deployment
- Basic understanding of Clarity smart contracts

### Local Development
```bash
# Clone the repository
git clone <repository-url>
cd astralis-academy

# Initialize Clarinet project
clarinet new astralis-academy
cd astralis-academy

# Add the contract
cp path/to/astralis-academy.clar contracts/astralis-academy.clar

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Deployment

#### Testnet Deployment
```bash
clarinet deploy --testnet
```

#### Mainnet Deployment
```bash
clarinet deploy --mainnet
```

## 📖 Usage Guide

### For Instructors

#### 1. Launch a Challenge
```clarity
(contract-call? .astralis-academy launch-astralis-challenge 
  "STELLAR-MAP-ALPHA-7" 
  "N-NE-E-SE-S" 
  u144) ;; 24 hours in blocks
```

### For Cadets

#### 1. Enroll in a Challenge
```clarity
(contract-call? .astralis-academy enlist-in-challenge 
  u1 
  "N-NE-E-SE-S")
```

#### 2. Check Your Performance
```clarity
(contract-call? .astralis-academy get-cadet-submission u1 'SP1...)
```

#### 3. Claim Scholarships
```clarity
(contract-call? .astralis-academy claim-scholarships u1)
```

### For Academy Administration

#### 1. Complete Challenge
```clarity
(contract-call? .astralis-academy complete-astralis-challenge u1)
```

#### 2. Grade Challenge
```clarity
(contract-call? .astralis-academy grade-astralis-challenge u1)
```

#### 3. Review Individual Cadet
```clarity
(contract-call? .astralis-academy review-cadet-submission u1 'SP1...)
```

## 📚 Functions Reference

### Read-Only Functions

#### Challenge Information
- `get-astralis-challenge(challenge-id)` - Get complete challenge data
- `get-challenge-info(challenge-id)` - Get public challenge information
- `is-challenge-active(challenge-id)` - Check if challenge is currently active
- `get-current-challenge-id()` - Get the latest challenge ID
- `get-next-challenge-id()` - Get the next available challenge ID

#### Cadet Information
- `get-cadet-submission(challenge-id, cadet)` - Get cadet's submission details
- `get-cadet-record(cadet)` - Get comprehensive cadet statistics
- `can-claim-scholarships(challenge-id, cadet)` - Check scholarship eligibility

#### Financial Information
- `get-enrollment-fee()` - Current enrollment fee in microSTX
- `get-scholarship-fund()` - Total available scholarship funds

### Public Functions

#### Challenge Management
- `launch-astralis-challenge(stellar-map, optimal-sequence, duration)` - Create new challenge
- `complete-astralis-challenge(challenge-id)` - Mark challenge as completed
- `grade-astralis-challenge(challenge-id)` - Grade all submissions
- `review-cadet-submission(challenge-id, cadet)` - Evaluate individual submission

#### Cadet Actions
- `enlist-in-challenge(challenge-id, navigation-sequence)` - Join a challenge
- `claim-scholarships(challenge-id)` - Claim earned rewards

#### Administrative Functions (Commander Only)
- `set-enrollment-fee(new-fee)` - Update enrollment fee
- `emergency-complete-challenge(challenge-id)` - Force complete challenge
- `withdraw-scholarship-fund(amount)` - Withdraw funds from contract

## ⚠️ Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-commander-only` | Function restricted to academy commander |
| u101 | `err-challenge-not-found` | Challenge ID does not exist |
| u102 | `err-already-enlisted` | Cadet already enrolled in challenge |
| u103 | `err-challenge-ended` | Challenge is no longer active |
| u104 | `err-insufficient-enrollment-fee` | Insufficient STX for enrollment |
| u105 | `err-challenge-not-completed` | Challenge not yet completed |
| u106 | `err-invalid-challenge` | Invalid challenge parameters |
| u107 | `err-no-scholarships-to-claim` | No scholarships available for claiming |
| u400 | `err-invalid-stellar-map` | Empty or invalid stellar map |
| u401 | `err-invalid-navigation-sequence` | Invalid navigation sequence |
| u402 | `err-invalid-challenge-duration` | Challenge duration must be > 0 |
| u403 | `err-empty-navigation-sequence` | Navigation sequence cannot be empty |
| u404 | `err-already-graded` | Challenge already graded |
| u405 | `err-performance-already-reviewed` | Cadet performance already evaluated |
| u406 | `err-invalid-enrollment-amount` | Enrollment fee must be > 0 |
| u407 | `err-insufficient-scholarship-fund` | Insufficient funds in contract |

## 🔒 Security Considerations

### Access Controls
- **Academy Commander**: Only the contract deployer has administrative privileges
- **Instructor Verification**: Challenge creators are recorded and verified
- **Cadet Authentication**: All submissions are tied to authenticated principals

### Financial Security
- **Enrollment Fees**: All payments are validated before processing
- **Scholarship Distribution**: Funds can only be claimed by verified graduates
- **Emergency Controls**: Commander can intervene in exceptional circumstances
- **Fund Isolation**: Scholarship funds are held in contract escrow

### Validation Mechanisms
- **Input Validation**: All parameters are validated for correctness
- **State Consistency**: Contract state is maintained consistently across operations
- **Duplicate Prevention**: Guards against double-enrollment and double-claiming
- **Time Constraints**: Challenges have enforced time boundaries
