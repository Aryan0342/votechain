# Installation Guide

This guide sets up VoteChain on one computer. Check the [System Requirements](SYSTEM_REQUIREMENTS.md) first.

Order: **database → backend → first admin → admin panel → mobile app → blockchain (optional)**.

## 1. Get the code

```bash
git clone https://github.com/Aryan0342/votechain.git
cd votechain
```

## 2. Database

**MongoDB Atlas:** create a free cluster and a database user, allow your IP address under *Network Access*, and copy the connection string. Add a database name to it:

```
mongodb+srv://USER:PASSWORD@cluster0.xxxxx.mongodb.net/votechain
```

**Local MongoDB:** use `mongodb://127.0.0.1:27017/votechain`.

The collections are created automatically.

## 3. Backend

```bash
cd backend
npm install
cp .env.example .env        # Windows Command Prompt: copy .env.example .env
```

Edit `backend/.env`:

| Variable | Required | Value |
|----------|----------|-------|
| `MONGODB_URI` | Yes | Connection string from step 2 |
| `JWT_SECRET` | Yes | A long random string |
| `JWT_REFRESH_SECRET` | In production | Another long random string |
| `CORS_ORIGIN` | In production | Address of the admin panel; several are separated by commas |
| `BREVO_API_KEY`, `EMAIL_FROM` | No | Sends verification codes by email. In development without them, the code is printed in the backend log |
| `BLOCKCHAIN_RPC_URL`, `RELAYER_PRIVATE_KEY`, `VOTING_CONTRACT_ADDRESS` | No | See [step 7](#7-blockchain-optional) |
| `VOTER_HASH_SALT` | Recommended with the blockchain | A random string. Never change it once votes exist |
| `BACKUP_MONGODB_URI` | No | Second database, see [Backups](BACKUP.md) |

To create a random string:

```bash
node -e "console.log(require('crypto').randomBytes(48).toString('hex'))"
```

Start the server:

```bash
npm run dev
```

Open <http://localhost:5000/api/v1/health>. It should answer `"VoteChain API is running"`.

> Never commit `.env` files. They hold the database password and the wallet key.

## 4. First admin account

Admins cannot sign up. Create the first one from the `backend` folder; the command asks for a password:

```bash
npm run create-admin -- --email admin@example.com --name "Admin Name" --phone 03001234567
```

## 5. Admin panel

```bash
cd admin
npm install
```

Create `admin/.env` so the panel uses your local backend:

```
VITE_DEV_API_PROXY=http://localhost:5000
```

```bash
npm run dev
```

Open <http://localhost:5173> and sign in with the account from step 4.

For a production build, set `VITE_API_BASE_URL` to the address of your backend and run `npm run build`. The result is in `admin/dist`. Always set these variables yourself instead of relying on the address built into the code.

## 6. Mobile app

```bash
cd mobile
flutter pub get
flutter doctor        # shows anything missing for Android builds
```

Start the app with the address of your backend:

| Device | Command |
|--------|---------|
| Android emulator | `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5000` |
| Android phone, same Wi-Fi | `flutter run --dart-define=API_BASE_URL=http://YOUR-PC-IP:5000` |
| Hosted backend | `flutter run --dart-define=API_BASE_URL=https://your-backend.example.com` |

Without `API_BASE_URL` the app uses the project's hosted backend.

To build an APK to share:

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://your-backend.example.com
```

The file is `mobile/build/app/outputs/flutter-apk/app-release.apk`. Release builds are meant for an `https://` backend; plain `http://` is enabled for debug builds.

**Before a voter can register,** add them in the admin panel under **Voters → Voter list**. See the [User Guide](USER_GUIDE.md#voter-list).

## 7. Blockchain (optional)

Votes work without this step but are then not recorded on Ethereum.

```bash
cd blockchain
npm install
npx hardhat test
```

To deploy your own contract to Sepolia, use two wallets: an **owner** that deploys the contract and a **relayer** that the backend uses to record votes. Both need Sepolia test ETH. Create `blockchain/.env`:

```
SEPOLIA_RPC_URL=https://ethereum-sepolia-rpc.publicnode.com
ADMIN_PRIVATE_KEY=owner wallet private key
RELAYER_ADDRESS=relayer wallet address
```

```bash
npx hardhat run scripts/deploy.js --network sepolia
```

Then add to `backend/.env` and restart the backend:

```
BLOCKCHAIN_RPC_URL=https://ethereum-sepolia-rpc.publicnode.com
RELAYER_PRIVATE_KEY=relayer wallet private key
VOTING_CONTRACT_ADDRESS=address printed by the deploy script
```

Use wallets that hold only test ETH. Details: [Smart Contract](SMART_CONTRACT.md).

## 8. OCR service (optional)

The mobile app reads the CNIC on the phone, so it does not need this service. It is used only by the `POST /verification/extract` endpoint. Setup: [`ai-service/README.md`](../ai-service/README.md).

## Common problems

| Problem | Solution |
|---------|----------|
| `Missing required environment variables` | Set `MONGODB_URI` and `JWT_SECRET` in `backend/.env` |
| Backend cannot connect to Atlas | Allow your IP address under *Network Access*, and check the password in the connection string |
| Admin panel: "Unable to reach the server" or "Request failed" | Check that the backend is running and `VITE_DEV_API_PROXY` is set, then restart `npm run dev` |
| Phone cannot reach the backend | Use the computer's Wi-Fi IP address, not `localhost`, and allow port 5000 in the firewall |
| "This CNIC is not on the voter list" | Add the person to the voter list first |
| No verification email in development | Read the code in the backend log |
| Votes stay "pending" | Check the relayer wallet balance and the RPC address; the backend retries every 30 seconds |
