# Smart Contract Documentation

[`VoteChainVoting.sol`](../blockchain/contracts/VoteChainVoting.sol) is a public ledger of elections and votes. Once a vote is recorded, no function in the contract can change or delete it.

| | |
|---|---|
| Language | Solidity 0.8.24, optimizer on (200 runs) |
| Framework | Hardhat |
| Network | Ethereum Sepolia (test network), chain ID 11155111 |
| Address | [`0xA982e58E2F8c455248AcF56dF196D84cd1d04BFb`](https://sepolia.etherscan.io/address/0xA982e58E2F8c455248AcF56dF196D84cd1d04BFb) |
| Deployment record | [`blockchain/deployments/sepolia.json`](../blockchain/deployments/sepolia.json) |

The backend uses the address in its `VOTING_CONTRACT_ADDRESS` setting.

## Roles

| Role | Can do |
|------|--------|
| **Owner** (wallet that deployed the contract) | Create and close elections, replace the relayer |
| **Relayer** (wallet of the backend) | Create and close elections, record votes |
| Anyone | Read elections, totals and events |

Voters need no wallet and pay no fees: the relayer sends the transaction. Not even the owner can record a vote.

## What is stored

Only hashes are stored: no name, CNIC or other personal data.

| Value | How it is made |
|-------|----------------|
| `electionId`, `candidateId` | `keccak256` of the database ID |
| `voterHash` | `keccak256` of voter ID + election ID + secret salt |

The salt stays on the server, so an outsider cannot work out a voter from the hash. The hash is different in every election, so votes of one person cannot be linked across elections.

## Functions

| Function | Caller | Purpose |
|----------|--------|---------|
| `createElection(electionId, candidateIds)` | Owner, relayer | Register an election and its candidates |
| `recordVote(electionId, candidateId, voterHash)` | Relayer | Record one vote |
| `closeElection(electionId)` | Owner, relayer | Stop an election permanently |
| `setRelayer(newRelayer)` | Owner | Replace the relayer wallet |
| `getElection(electionId)` | Anyone | State, total votes, times and candidates |
| `getTally(electionId, candidateId)` | Anyone | Votes of one candidate |
| `hasVoterVoted(electionId, voterHash)` | Anyone | Whether this voter hash has voted |
| `owner()`, `relayer()` | Anyone | Wallet addresses |

`recordVote` checks that the election exists and is open, that the candidate belongs to it, and that the voter has not voted in it.

## Events

| Event | Fields |
|-------|--------|
| `ElectionCreated` | `electionId`, `candidates`, `createdAt` |
| `VoteRecorded` | `electionId`, `candidateId`, `voterHash`, `castAt` |
| `ElectionClosed` | `electionId`, `totalVotes`, `closedAt` |
| `RelayerChanged` | `relayer` |

## Errors

| Error | Reason |
|-------|--------|
| `NotOwner`, `NotRelayer`, `NotAuthorized` | The wallet does not have the needed role |
| `ElectionExists`, `ElectionNotFound`, `ElectionIsClosed` | The election is in the wrong state |
| `NoCandidates`, `InvalidCandidate` | Empty candidate list, or a candidate of another election |
| `AlreadyVoted` | This voter already voted in this election |
| `ZeroAddress` | Empty wallet address |

## Integration with the backend

Code: [`blockchainService.js`](../backend/src/services/blockchainService.js) and [`voteService.js`](../backend/src/services/voteService.js).

```mermaid
sequenceDiagram
    participant V as Mobile app
    participant B as Backend
    participant D as MongoDB
    participant C as Smart contract
    V->>B: Cast vote
    B->>B: Check voter, election and eligibility
    B->>D: Save vote in the hash chain
    B->>C: recordVote (signed by the relayer)
    C-->>B: Transaction hash
    B-->>V: Receipt with transaction link
    C-->>B: Block confirmed
    B->>D: Mark vote as confirmed
```

1. **Publishing** an election creates it on the contract. If that fails, the first vote tries again.
2. **Voting** saves the vote in MongoDB first, so a blockchain problem never loses a vote.
3. **Retry:** votes that could not be sent stay `pending` and are retried every 30 seconds.
4. **Integrity check:** every 5 minutes the backend compares its votes with the contract, and the admin panel warns when votes are missing.
5. **Restore:** lost votes can be rebuilt from `VoteRecorded` events, as long as the voters and candidates still exist and the salt has not changed.

| `chainStatus` | Meaning |
|---------------|---------|
| `none` | Blockchain not configured |
| `pending` | Waiting to be sent |
| `submitted` | Sent, waiting for confirmation |
| `confirmed` | Recorded in a block |

## Checking a vote yourself

1. Tap **Verify on Etherscan** on the receipt.
2. Check that the status is *Success* and the *To* address is the contract above.
3. Open **Logs** to see the `VoteRecorded` event.

## Test and deploy

```bash
cd blockchain
npm install
npx hardhat test
npx hardhat run scripts/deploy.js --network sepolia
```

Settings for deployment are in the [Installation Guide](INSTALLATION.md#7-blockchain-optional); running a deployed contract is described in [BLOCKCHAIN.md](BLOCKCHAIN.md).

## Limits

- The contract trusts the relayer to send only votes of eligible voters. Eligibility is checked by the backend, not on the blockchain.
- Closing an election in the admin panel stops voting in the backend; the current version does not call `closeElection` on the contract.
- Vote counts on the contract are public while voting is still open, although the app hides them until the end.
- Sepolia is a test network and offers no long-term guarantee.
