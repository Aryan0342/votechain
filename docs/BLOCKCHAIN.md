# BLOCKCHAIN

Ethereum (Sepolia) ledger for VoteChain: contract `blockchain/contracts/VoteChainVoting.sol`,
relayer logic in `backend/src/services/blockchainService.js` and `voteService.js`.

## How it works

* Each vote is saved in MongoDB first (hash-chained), then written to the contract by the
  **relayer** wallet (the backend). The voter needs no wallet.
* The contract stores only hashes (election id, candidate id, salted voter hash). A recorded
  vote cannot be changed or deleted by anyone.
* **Elections are recorded on-chain automatically**: when the admin publishes an election, and
  again on the first vote if it is still missing. The relayer is allowed to `createElection` and
  `closeElection`; only the owner can change the relayer.
* A vote that cannot be written (RPC down, relayer out of ETH, ...) stays `pending` and is
  retried every 30 seconds. The mobile receipt refreshes itself until the transaction link appears.
* The admin panel shows a warning banner when the relayer balance is below 0.01 ETH
  (`RELAYER_LOW_BALANCE_ETH`), when the last chain write failed, or when votes are pending.
  `GET /api/v1/blockchain/status` (admin) returns the same data.

## Deploying a new contract

1. `cd blockchain && npx hardhat test`
2. `npx hardhat run scripts/deploy.js --network sepolia` (needs `ADMIN_PRIVATE_KEY`,
   `RELAYER_ADDRESS`, `SEPOLIA_RPC_URL` in `blockchain/.env`; the deployer becomes the owner).
3. Set `VOTING_CONTRACT_ADDRESS` on the backend host (Railway) to the printed address.
   The admin panel reads the address from the backend, so nothing else changes.
4. Optional: `npx hardhat verify --network sepolia <address> <RELAYER_ADDRESS>`.
5. Fund the relayer wallet with Sepolia ETH and keep it above the warning threshold.

Votes already stored in MongoDB for elections that are not on the new contract are written on
their next retry; the election is created on-chain first.
