// Deploys VoteChainVoting. The signer (ADMIN_PRIVATE_KEY) becomes the owner;
// RELAYER_ADDRESS is the backend wallet allowed to record votes.
const fs = require('fs');
const path = require('path');
const { ethers, network } = require('hardhat');

async function main() {
  const relayer = process.env.RELAYER_ADDRESS;
  if (!ethers.isAddress(relayer)) throw new Error('Set RELAYER_ADDRESS in .env');

  const [admin] = await ethers.getSigners();
  console.log(`Network: ${network.name}\nOwner (admin): ${admin.address}\nRelayer: ${relayer}`);

  const contract = await (await ethers.getContractFactory('VoteChainVoting')).deploy(relayer);
  await contract.waitForDeployment();

  const address = await contract.getAddress();
  const txHash = contract.deploymentTransaction().hash;
  console.log(`Deployed at ${address}\nTx: ${txHash}`);

  const dir = path.join(__dirname, '../deployments');
  fs.mkdirSync(dir, { recursive: true });
  fs.writeFileSync(
    path.join(dir, `${network.name}.json`),
    JSON.stringify({ address, txHash, owner: admin.address, relayer, network: network.name }, null, 2),
  );
  console.log(`Constructor arg for verification: ${relayer}`);
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
