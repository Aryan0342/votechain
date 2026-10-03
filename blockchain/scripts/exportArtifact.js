// Copies the compiled ABI + bytecode into the admin panel so it can deploy and
// call the contract through MetaMask.
const fs = require('fs');
const path = require('path');

const artifact = require('../artifacts/contracts/VoteChainVoting.sol/VoteChainVoting.json');
const target = path.resolve(__dirname, '../../admin/src/blockchain/VoteChainVoting.json');

fs.mkdirSync(path.dirname(target), { recursive: true });
fs.writeFileSync(
  target,
  JSON.stringify({ abi: artifact.abi, bytecode: artifact.bytecode }, null, 2),
);
console.log(`Exported ABI + bytecode to ${target}`);
