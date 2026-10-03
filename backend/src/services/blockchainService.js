const { ethers } = require('ethers');
const { env } = require('../config/env');
const abi = require('../blockchain/votingAbi.json');

/**
 * Records votes on the VoteChainVoting contract through the relayer wallet.
 * Disabled (all methods are no-ops) unless RPC URL, relayer key and contract
 * address are configured, so voting keeps working without a blockchain.
 */
class BlockchainService {
  constructor() {
    const { rpcUrl, relayerPrivateKey, contractAddress } = env.blockchain;

    this.enabled = Boolean(rpcUrl && relayerPrivateKey && contractAddress);
    this.contract = null;

    if (this.enabled) {
      const provider = new ethers.JsonRpcProvider(rpcUrl);
      const wallet = new ethers.Wallet(relayerPrivateKey, provider);
      this.contract = new ethers.Contract(contractAddress, abi, wallet);
    }
  }

  /**
   * Public, non-secret settings the admin panel needs.
   */
  getConfig() {
    return {
      enabled: this.enabled,
      contractAddress: env.blockchain.contractAddress || null,
      chainId: env.blockchain.chainId,
      explorerUrl: env.blockchain.explorerUrl,
    };
  }

  /**
   * @param {string} txHash
   * @returns {string|null}
   */
  explorerTxUrl(txHash) {
    return txHash ? `${env.blockchain.explorerUrl}/tx/${txHash}` : null;
  }

  /**
   * Sends the vote transaction and returns as soon as it is broadcast.
   * @returns {Promise<{ txHash: string, wait: () => Promise<number|null> }>}
   */
  async recordVote(electionId, candidateId, voterId) {
    const tx = await this.contract.recordVote(
      toId(electionId),
      toId(candidateId),
      this.voterHash(voterId, electionId),
    );

    return {
      txHash: tx.hash,
      wait: async () => {
        const receipt = await tx.wait();
        return receipt && receipt.status === 1 ? receipt.blockNumber : null;
      },
    };
  }

  /**
   * Name of the contract error behind a failed call (for example
   * 'ElectionNotFound' or 'AlreadyVoted'), or null if it is not one of ours.
   * ethers does not always decode these itself, so decode the raw revert data.
   * @param {Error & { revert?: { name: string }, data?: string }} error
   * @returns {string|null}
   */
  revertName(error) {
    if (error?.revert?.name) return error.revert.name;

    const data = error?.data ?? error?.info?.error?.data;
    if (typeof data !== 'string' || data.length < 10) return null;

    try {
      return this.contract.interface.parseError(data)?.name ?? null;
    } catch {
      return null;
    }
  }

  /**
   * Looks a transaction up on the chain.
   * @param {string} txHash
   * @returns {Promise<{ found: boolean, success: boolean, blockNumber: number|null }>}
   */
  async getTxStatus(txHash) {
    const receipt = await this.contract.runner.provider.getTransactionReceipt(txHash);

    if (!receipt) return { found: false, success: false, blockNumber: null };
    return { found: true, success: receipt.status === 1, blockNumber: receipt.blockNumber };
  }

  /**
   * Anonymised, salted voter identifier. Never the raw user id.
   * @returns {string} bytes32 hex
   */
  voterHash(voterId, electionId) {
    return ethers.solidityPackedKeccak256(
      ['string', 'string', 'string'],
      [String(voterId), String(electionId), env.blockchain.voterHashSalt],
    );
  }
}

/**
 * Off-chain ids (Mongo ObjectIds) become bytes32 by hashing. The admin panel
 * uses the same function, so both sides agree on the on-chain ids.
 * @param {string|object} id
 * @returns {string}
 */
function toId(id) {
  return ethers.id(String(id));
}

module.exports = new BlockchainService();
