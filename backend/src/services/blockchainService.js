const { ethers } = require('ethers');
const { env } = require('../config/env');
const abi = require('../blockchain/votingAbi.json');

// Below this relayer balance the admin panel shows a "top up" warning.
const LOW_BALANCE_ETH = Number(process.env.RELAYER_LOW_BALANCE_ETH) || 0.01;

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
    this.creating = new Map();
    this.lastError = null;
    this.lastErrorAt = null;
    this.lastSuccessAt = null;

    if (this.enabled) {
      const provider = new ethers.JsonRpcProvider(rpcUrl, undefined, { cacheTimeout: -1 });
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
   * Makes sure the election exists on the contract, creating it through the
   * relayer when it does not. Safe to call repeatedly and concurrently.
   * @param {{ _id: object, candidates: Array<{ _id: object }> }} election
   * @returns {Promise<boolean>} true when it was created now
   */
  async ensureElection(election) {
    if (!this.enabled) return false;

    const key = String(election._id);
    if (this.creating.has(key)) return this.creating.get(key);

    const job = (async () => {
      const id = toId(election._id);
      const onChain = await this.contract.getElection(id);
      if (onChain.exists) return false;

      try {
        const tx = await this.contract.createElection(
          id,
          election.candidates.map((candidate) => toId(candidate._id)),
        );
        await tx.wait();
        return true;
      } catch (error) {
        // Created a moment ago by another request: nothing left to do.
        if (this.revertName(error) === 'ElectionExists') return false;
        throw error;
      }
    })();

    this.creating.set(key, job);
    try {
      return await job;
    } finally {
      this.creating.delete(key);
    }
  }

  /**
   * What the contract holds for this election, or null when the blockchain is
   * off. The candidate ids are the same bytes32 hashes the contract stores.
   * @returns {Promise<{ exists: boolean, candidates: string[] }|null>}
   */
  async getElectionState(electionId) {
    if (!this.enabled) return null;
    const chain = await this.contract.getElection(toId(electionId));
    return { exists: chain.exists, candidates: [...chain.candidates] };
  }

  /**
   * The votes the blockchain holds for an election: the total and one count per
   * candidate. This is the record nobody can delete.
   * @param {string} electionId
   * @param {string[]} candidateIds off-chain candidate ids
   * @returns {Promise<{ exists: boolean, totalVotes: number, byCandidate: Record<string, number> }|null>}
   */
  async getTallies(electionId, candidateIds) {
    if (!this.enabled) return null;

    const id = toId(electionId);
    const chain = await this.contract.getElection(id);
    if (!chain.exists) return { exists: false, totalVotes: 0, byCandidate: {} };

    const counts = await Promise.all(
      candidateIds.map((candidateId) => this.contract.getTally(id, toId(candidateId))),
    );

    return {
      exists: true,
      totalVotes: Number(chain.totalVotes),
      byCandidate: Object.fromEntries(
        candidateIds.map((candidateId, index) => [String(candidateId), Number(counts[index])]),
      ),
    };
  }

  /**
   * Every vote the blockchain holds for an election, oldest first, read from
   * the contract's VoteRecorded events. [sinceDate] limits the block range:
   * the election cannot have been recorded before it was created.
   * @param {string} electionId
   * @param {Date} sinceDate
   * @returns {Promise<Array<{ candidateHash: string, voterHash: string, castAt: Date, txHash: string, blockNumber: number }>>}
   */
  async getVoteEvents(electionId, sinceDate) {
    if (!this.enabled) return [];

    const provider = this.contract.runner.provider;
    const head = await provider.getBlockNumber();
    const blockSeconds = 12;
    const margin = 600;
    const behind = Math.ceil((Date.now() - new Date(sinceDate).getTime()) / 1000 / blockSeconds);
    const from = Math.max(0, head - behind - margin);
    const filter = this.contract.filters.VoteRecorded(toId(electionId));
    const step = 5000;
    const events = [];

    for (let start = from; start <= head; start += step) {
      const end = Math.min(start + step - 1, head);
      events.push(...(await this.contract.queryFilter(filter, start, end)));
    }

    return events
      .sort((a, b) => a.blockNumber - b.blockNumber || a.index - b.index)
      .map((event) => ({
        candidateHash: event.args[1],
        voterHash: event.args[2],
        castAt: new Date(Number(event.args[3]) * 1000),
        txHash: event.transactionHash,
        blockNumber: event.blockNumber,
      }));
  }

  /**
   * Total votes the blockchain holds for an election (0 when it is not
   * recorded there). One cheap call, used by the background integrity check.
   * @param {string} electionId
   * @returns {Promise<number>}
   */
  async getChainTotal(electionId) {
    const chain = await this.contract.getElection(toId(electionId));
    return chain.exists ? Number(chain.totalVotes) : 0;
  }

  /** The on-chain id (bytes32) of an off-chain candidate or election id. */
  chainId(id) {
    return toId(id);
  }

  /** Remembers the outcome of the latest chain write for the admin status card. */
  noteSuccess() {
    this.lastSuccessAt = new Date();
    this.lastError = null;
  }

  /** @param {string} reason */
  noteFailure(reason) {
    this.lastError = reason;
    this.lastErrorAt = new Date();
  }

  /**
   * Short, admin-readable cause of a failed chain write.
   * @returns {string}
   */
  describeFailure(error) {
    const text = [error?.message, error?.shortMessage, error?.error?.message, error?.info?.error?.message]
      .filter(Boolean)
      .join(' ');
    if (error?.code === 'INSUFFICIENT_FUNDS' || /insufficient funds|enough funds|exceeds balance/i.test(text)) {
      return 'The relayer wallet is out of ETH. Top it up so votes can be recorded.';
    }
    const name = this.revertName(error);
    if (name === 'NotAuthorized' || name === 'NotRelayer') {
      return 'The relayer is not allowed on this contract. Deploy the latest contract and update VOTING_CONTRACT_ADDRESS.';
    }
    return name || error?.shortMessage || error?.message || 'Unknown blockchain error';
  }

  /**
   * What the admin panel needs to warn about: relayer balance and last error.
   * @returns {Promise<object>}
   */
  async getHealth() {
    if (!this.enabled) return { enabled: false };

    const wallet = this.contract.runner;
    const balance = Number(ethers.formatEther(await wallet.provider.getBalance(wallet.address)));

    return {
      enabled: true,
      relayerAddress: wallet.address,
      balanceEth: balance,
      lowBalance: balance < LOW_BALANCE_ETH,
      minBalanceEth: LOW_BALANCE_ETH,
      lastError: this.lastError,
      lastErrorAt: this.lastErrorAt,
      lastSuccessAt: this.lastSuccessAt,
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
