import { BrowserProvider, Contract, ContractFactory, JsonRpcProvider, id as hashId, isAddress } from 'ethers';
import artifact from './VoteChainVoting.json';
import { blockchainApi } from '../api/endpoints';

/** Sepolia testnet: free test ETH, no real money involved. */
export const SEPOLIA = {
  chainId: 11155111,
  hexChainId: '0xaa36a7',
  name: 'Sepolia',
  explorerUrl: 'https://sepolia.etherscan.io',
  rpcUrls: ['https://ethereum-sepolia-rpc.publicnode.com'],
  nativeCurrency: { name: 'Sepolia ETH', symbol: 'ETH', decimals: 18 },
};

const ADDRESS_KEY = 'votechain.votingContract';
const TX_KEY = 'votechain.chainTxs';

export const txUrl = (hash) => `${SEPOLIA.explorerUrl}/tx/${hash}`;
export const addressUrl = (address) => `${SEPOLIA.explorerUrl}/address/${address}`;

/** Off-chain ids (Mongo ObjectIds) -> bytes32. Must match the backend. */
export const toChainId = (id) => hashId(String(id));

export function isMetaMaskInstalled() {
  return typeof window !== 'undefined' && Boolean(window.ethereum);
}

function readStorage(key, fallback) {
  try {
    return JSON.parse(localStorage.getItem(key)) ?? fallback;
  } catch {
    return fallback;
  }
}

function writeStorage(key, value) {
  try {
    localStorage.setItem(key, JSON.stringify(value));
  } catch {
    /* storage unavailable: the page still works, it just forgets */
  }
}

/** Transactions this browser sent, kept so the admin can show them later. */
export function savedTxs(electionId) {
  return readStorage(TX_KEY, {})[electionId] || {};
}

export function saveTx(electionId, kind, hash) {
  const all = readStorage(TX_KEY, {});
  all[electionId] = { ...all[electionId], [kind]: hash };
  writeStorage(TX_KEY, all);
}

/**
 * Contract address: the one the backend is configured with wins, then
 * VITE_VOTING_CONTRACT_ADDRESS, then a contract deployed from this browser.
 */
export async function resolveContractAddress() {
  try {
    const { blockchain } = await blockchainApi.config();
    if (blockchain?.contractAddress) return blockchain.contractAddress;
  } catch {
    /* fall back to the configured or locally saved address */
  }
  return import.meta.env.VITE_VOTING_CONTRACT_ADDRESS || readStorage(ADDRESS_KEY, null);
}

export function saveContractAddress(address) {
  writeStorage(ADDRESS_KEY, address);
}

/**
 * Opens MetaMask's connect popup and makes sure the wallet is on Sepolia.
 * @returns {Promise<{ account: string, signer: import('ethers').JsonRpcSigner }>}
 */
export async function connectWallet() {
  if (!isMetaMaskInstalled()) {
    throw new Error('MetaMask is not installed in this browser.');
  }

  await window.ethereum.request({ method: 'eth_requestAccounts' });
  await ensureSepolia();

  // A fresh provider after a network switch, so it sees the new chain.
  const provider = new BrowserProvider(window.ethereum);
  const signer = await provider.getSigner();
  return { account: await signer.getAddress(), signer };
}

/**
 * Reconnects silently (no popup) when MetaMask already allows this site and
 * is on Sepolia. Returns null if the admin still needs to click Connect.
 * @returns {Promise<{ account: string, signer: import('ethers').JsonRpcSigner }|null>}
 */
export async function restoreWallet() {
  if (!isMetaMaskInstalled()) return null;

  try {
    const accounts = await window.ethereum.request({ method: 'eth_accounts' });
    if (!accounts?.length) return null;

    const chainId = await window.ethereum.request({ method: 'eth_chainId' });
    if (chainId !== SEPOLIA.hexChainId) return null;

    const signer = await new BrowserProvider(window.ethereum).getSigner();
    return { account: await signer.getAddress(), signer };
  } catch {
    return null;
  }
}

async function ensureSepolia() {
  const current = await window.ethereum.request({ method: 'eth_chainId' });
  if (current === SEPOLIA.hexChainId) return;

  try {
    await window.ethereum.request({
      method: 'wallet_switchEthereumChain',
      params: [{ chainId: SEPOLIA.hexChainId }],
    });
  } catch (error) {
    if (error.code !== 4902) throw error;
    await window.ethereum.request({
      method: 'wallet_addEthereumChain',
      params: [
        {
          chainId: SEPOLIA.hexChainId,
          chainName: SEPOLIA.name,
          rpcUrls: SEPOLIA.rpcUrls,
          nativeCurrency: SEPOLIA.nativeCurrency,
          blockExplorerUrls: [SEPOLIA.explorerUrl],
        },
      ],
    });
  }
}

/** Read-only contract access: a public Sepolia node, no wallet or popup needed. */
function readContract(address) {
  return new Contract(address, artifact.abi, new JsonRpcProvider(SEPOLIA.rpcUrls[0]));
}

/**
 * Deploys the contract (MetaMask popup). The connected wallet becomes owner.
 * @param {import('ethers').JsonRpcSigner} signer
 * @param {string} relayerAddress backend wallet allowed to record votes
 * @returns {Promise<{ address: string, txHash: string }>}
 */
export async function deployContract(signer, relayerAddress) {
  if (!isAddress(relayerAddress)) {
    throw new Error('Enter a valid relayer wallet address (0x…).');
  }

  const factory = new ContractFactory(artifact.abi, artifact.bytecode, signer);
  const contract = await factory.deploy(relayerAddress);
  const txHash = contract.deploymentTransaction().hash;
  await contract.waitForDeployment();
  return { address: await contract.getAddress(), txHash };
}

/**
 * Reads an election's on-chain state (no popup).
 * @returns {Promise<{ exists: boolean, closed: boolean, totalVotes: number, candidates: string[], owner: string, relayer: string }>}
 */
export async function readElection(address, electionId) {
  const contract = readContract(address);
  const [election, owner, relayer] = await Promise.all([
    contract.getElection(toChainId(electionId)),
    contract.owner(),
    contract.relayer(),
  ]);

  return {
    exists: election.exists,
    closed: election.closed,
    totalVotes: Number(election.totalVotes),
    candidates: [...election.candidates],
    owner,
    relayer,
  };
}

/** Tally per candidate straight from the blockchain. */
export async function readTallies(address, electionId, candidateIds) {
  const contract = readContract(address);
  const counts = await Promise.all(
    candidateIds.map((cid) => contract.getTally(toChainId(electionId), toChainId(cid))),
  );
  return Object.fromEntries(candidateIds.map((cid, i) => [cid, Number(counts[i])]));
}

/**
 * Creates the election on-chain (MetaMask popup).
 * @returns {Promise<string>} txHash
 */
export async function createElectionOnChain(signer, address, election) {
  const contract = new Contract(address, artifact.abi, signer);
  const tx = await contract.createElection(
    toChainId(election._id),
    election.candidates.map((candidate) => toChainId(candidate._id)),
  );
  await tx.wait();
  return tx.hash;
}

/**
 * Permanently closes the election on-chain (MetaMask popup).
 * @returns {Promise<string>} txHash
 */
export async function closeElectionOnChain(signer, address, electionId) {
  const contract = new Contract(address, artifact.abi, signer);
  const tx = await contract.closeElection(toChainId(electionId));
  await tx.wait();
  return tx.hash;
}

/**
 * Records the election on-chain as part of publishing it: opens MetaMask to
 * connect (if needed) and to confirm the transaction. Resolves without
 * sending anything when the blockchain is not configured or the election is
 * already on-chain, so publishing can be retried safely.
 * @returns {Promise<string|null>} txHash, or null when nothing was sent
 */
export async function recordElectionForPublish(election) {
  const address = await resolveContractAddress();
  if (!address) return null;

  if (!isMetaMaskInstalled()) {
    throw new Error('MetaMask is required to publish: the election is recorded on the blockchain first.');
  }

  try {
    const { signer, account } = await connectWallet();
    const chain = await readElection(address, election._id);

    if (chain.exists) {
      const recorded = election.candidates.every((candidate) =>
        chain.candidates.includes(toChainId(candidate._id)),
      );
      if (!recorded || chain.candidates.length !== election.candidates.length) {
        throw new Error(
          'This election is already on the blockchain with different candidates, which cannot be changed. Restore the original candidates.',
        );
      }
      return null;
    }

    if (account.toLowerCase() !== chain.owner.toLowerCase()) {
      throw new Error('Switch MetaMask to the contract owner wallet (the one that deployed the contract).');
    }

    const hash = await createElectionOnChain(signer, address, election);
    saveTx(election._id, 'create', hash);
    return hash;
  } catch (error) {
    throw describeChainError(error);
  }
}

/** Turns wallet/contract errors into a short message for the admin. */
export function describeChainError(error) {
  if (error?.code === 'ACTION_REJECTED' || error?.code === 4001) {
    return new Error('You rejected the request in MetaMask.');
  }

  const name = error?.revert?.name;
  const known = {
    NotOwner: 'This wallet is not the contract owner. Switch to the wallet that deployed it.',
    ElectionExists: 'This election is already recorded on the blockchain.',
    ElectionNotFound: 'This election is not on the blockchain yet.',
    ElectionIsClosed: 'This election is already closed on the blockchain.',
    NoCandidates: 'Add candidates before recording the election.',
  };
  if (known[name]) return new Error(known[name]);

  if (error?.code === 'INSUFFICIENT_FUNDS') {
    return new Error('Not enough Sepolia test ETH in this wallet. Get some from a faucet.');
  }

  return new Error(error?.shortMessage || error?.message || 'Blockchain request failed.');
}
