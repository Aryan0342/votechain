# System Requirements

## To use VoteChain

| User | Needs |
|------|-------|
| Voter or candidate | Android 7.0 (API 24) or newer, a front camera for voters, internet access |
| Administrator | A current version of Chrome, Edge, Firefox or Safari |

## To run or develop it

Which tools you need depends on the part you work on.

| Software | Version | Needed for |
|----------|---------|------------|
| Git | Any recent version | Everything |
| Node.js (with npm) | 20.9 or newer | Backend, admin panel, smart contract |
| MongoDB | Atlas (free tier), or a local server 6.0 or newer | Backend |
| Flutter SDK | 3.41 or newer (includes Dart 3.11) | Mobile app |
| Android Studio with Android SDK | Current version | Building the Android app |
| JDK | 17 or newer (included with Android Studio) | Building the Android app |
| Python | 3.11 or newer | Optional OCR service only |

Building for iOS also needs a Mac with Xcode.

### Hardware

- 8 GB RAM is the minimum; 16 GB is recommended with the Android emulator.
- The Android emulator needs hardware virtualization. Without it, use a real phone with USB debugging.
- About 10 GB of free disk space for Flutter, the Android SDK and dependencies.

## Main libraries

These are installed automatically by `npm install`, `flutter pub get` or `pip install`.

| Part | Libraries |
|------|-----------|
| Backend | Express 4, Mongoose 8, ethers 6, jsonwebtoken 9, bcrypt 5, express-validator 7, multer, pdfkit |
| Backend, face comparison | onnxruntime-node, sharp (optional; without them an admin reviews every voter) |
| Admin panel | React 18, React Router 6, Vite 5, ethers 6 |
| Mobile app | Riverpod 2, GoRouter 14, Dio 5, camera, ML Kit text recognition and face detection |
| Smart contract | Solidity 0.8.24, Hardhat 2.22 |
| OCR service | FastAPI, EasyOCR, OpenCV |

## External services

| Service | Purpose | Required |
|---------|---------|----------|
| MongoDB Atlas | Hosted database | Yes, unless MongoDB runs locally |
| Ethereum Sepolia RPC | Recording votes on the blockchain | Optional |
| Wallet with Sepolia test ETH | Transaction fees for recorded votes | Only with the blockchain |
| Brevo | Sending email verification codes | Optional |
| Railway, Vercel | Hosting the backend and admin panel | Optional |

Without the blockchain settings VoteChain still works: votes stay in the hash-chained database ledger and are not written to Ethereum.
