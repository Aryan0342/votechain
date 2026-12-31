# VoteChain

**A blockchain-based mobile voting system. Final Year Project.**

VoteChain lets verified voters cast one vote per election from their phone. Every vote is saved in a hash-chained database ledger and also recorded on the Ethereum Sepolia test network, so a changed or deleted vote can be detected. Election staff run everything from a web admin panel.

<p>
  <img src="docs/screenshots/mobile/home.png" width="200" alt="Voter home screen">
  <img src="docs/screenshots/mobile/ballot.png" width="200" alt="Ballot">
  <img src="docs/screenshots/mobile/receipt.png" width="200" alt="Vote receipt">
  <img src="docs/screenshots/mobile/results.png" width="200" alt="Election results">
</p>

![Admin dashboard](docs/screenshots/admin/dashboard.png)

More screens: [Screenshots](docs/SCREENSHOTS.md)

## Problem

Electronic voting often depends on one central database. Whoever controls it can change the result, voters cannot check that their vote was counted, and weak identity checks allow duplicate votes.

## Objectives

1. Allow only people on an official voter list to register and vote.
2. Verify identity with a CNIC scan, a liveness check and a face comparison.
3. Guarantee one vote per voter per election.
4. Make every vote tamper-evident with a hash chain and a public blockchain record.
5. Give voters a receipt they can check themselves, and candidates an audit report.
6. Give election staff one simple panel to manage voters, candidates and elections.

## Features

**Voters (mobile app, English and Urdu)**
- Registration checked against the voter list, with email verification by a 6-digit code
- CNIC scanning on the phone, and a liveness check (blink, turn head)
- Automatic approval when the selfie matches the voter-list photo, otherwise review by an admin
- Elections, candidate profiles, ballot with election symbols, and a confirmation step
- Receipt with a link to the Ethereum transaction, and results after voting ends

**Candidates (same mobile app)**
- Own results, vote share and position after voting ends
- "Check my result": an independent audit of the election, with PDF and CSV downloads
- Raise a concern; common ones are checked and answered automatically with proof

**Administrators (web panel)**
- Voter list with Excel/CSV import, photo import and groups
- Voter review with CNIC images, selfie and voter-list photo side by side
- Elections open to everyone or only to selected groups
- Live results, audit reports, candidate concerns
- Warnings when votes are missing or the blockchain wallet runs low; votes can be restored from the blockchain

## How it works

```mermaid
flowchart LR
    M[Flutter mobile app] -->|REST API| B[Node.js backend]
    A[React admin panel] -->|REST API| B
    B --> D[(MongoDB)]
    B -->|relayer wallet| E[Smart contract on Ethereum Sepolia]
    B -.->|optional| O[Python OCR service]
```

| Part | Folder | Technology |
|------|--------|------------|
| Mobile app | [`mobile/`](mobile) | Flutter, Riverpod, Google ML Kit |
| Admin panel | [`admin/`](admin) | React, Vite |
| Backend API | [`backend/`](backend) | Node.js, Express, Mongoose, ethers, ONNX Runtime |
| Smart contract | [`blockchain/`](blockchain) | Solidity 0.8.24, Hardhat |
| OCR service (optional) | [`ai-service/`](ai-service) | Python, FastAPI, EasyOCR |

## Documentation

| Document | What it covers |
|----------|----------------|
| [System Requirements](docs/SYSTEM_REQUIREMENTS.md) | Software, tools and versions |
| [Installation Guide](docs/INSTALLATION.md) | Setting up the database, backend, admin panel and app |
| [User Guide](docs/USER_GUIDE.md) | Using the app and the admin panel |
| [Database](docs/DATABASE.md) | MongoDB collections and their structure |
| [API](docs/API.md) | Backend endpoints and their purpose |
| [Smart Contract](docs/SMART_CONTRACT.md) | The Solidity contract and blockchain integration |
| [Screenshots](docs/SCREENSHOTS.md) | Main screens of the app and the admin panel |
| [Backups](docs/BACKUP.md) | Backup and recovery |

The original design documents are [PROJECT](docs/PROJECT.md) and [ARCHITECTURE](docs/ARCHITECTURE.md). They describe the plan; where they differ, the documents above describe what was built.

## Quick start

You need Git, Node.js 20.9 or newer, and a MongoDB database (Atlas, or a local server 6.0 or newer). See [System Requirements](docs/SYSTEM_REQUIREMENTS.md) for the full list.

```bash
git clone https://github.com/Aryan0342/votechain.git
cd votechain/backend
npm install
cp .env.example .env      # then set MONGODB_URI and JWT_SECRET
npm run dev               # http://localhost:5000/api/v1/health
```

Continue with the [Installation Guide](docs/INSTALLATION.md) for the admin panel, the app and the blockchain.

## Tests

| Part | Command |
|------|---------|
| Backend | `TEST_MONGODB_URI=mongodb://127.0.0.1:27017/votechain_test npm test` (this database is emptied) |
| Smart contract | `npx hardhat test` |
| Mobile app | `flutter test` |

## Known limitations

- The contract runs on Sepolia, a test network. This is a student project, not a system certified for public elections.
- The blockchain holds only hashes, but the database links each vote to a voter account. The ballot is therefore not secret from someone with direct database access.
- "Forgot password" and signing in with a CNIC are shown in the app but are not available yet. Voters sign in with their email.
