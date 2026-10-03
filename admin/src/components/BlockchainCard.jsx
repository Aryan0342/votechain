import { useCallback, useEffect, useState } from 'react';
import { electionApi } from '../api/endpoints';
import {
  addressUrl,
  closeElectionOnChain,
  connectWallet,
  createElectionOnChain,
  deployContract,
  describeChainError,
  isMetaMaskInstalled,
  readElection,
  resolveContractAddress,
  restoreWallet,
  saveContractAddress,
  saveTx,
  savedTxs,
  toChainId,
  txUrl,
} from '../blockchain/wallet';
import { shortHash } from '../utils/format';
import { Button, Card, ErrorAlert, Field, Icon, Loading } from './ui';

function TxLink({ hash }) {
  if (!hash) return null;
  return (
    <a href={txUrl(hash)} target="_blank" rel="noreferrer" className="mono">
      {shortHash(hash, 10)} ↗
    </a>
  );
}

/**
 * On-chain side of an election: deploy the contract, record the election and
 * close it. Every write opens a MetaMask popup for the admin to confirm.
 */
export default function BlockchainCard({ election }) {
  const [wallet, setWallet] = useState(null);
  const [contractAddress, setContractAddress] = useState(null);
  const [chain, setChain] = useState(null);
  const [txs, setTxs] = useState(() => savedTxs(election._id));
  const [relayer, setRelayer] = useState('');
  const [busy, setBusy] = useState(null);
  const [error, setError] = useState(null);
  const [notice, setNotice] = useState(null);
  const [loading, setLoading] = useState(true);

  const closedOffChain = election.phase === 'ended' || election.phase === 'closed';

  const refresh = useCallback(
    async (address) => {
      if (!address || !isMetaMaskInstalled()) return;
      try {
        setChain(await readElection(address, election._id));
      } catch {
        setChain(null);
      }
    },
    [election._id],
  );

  useEffect(() => {
    let active = true;
    resolveContractAddress().then(async (address) => {
      if (!active) return;
      setContractAddress(address);
      await refresh(address);
      if (active) setLoading(false);
    });
    return () => {
      active = false;
    };
  }, [refresh]);

  // Pick up an already-approved MetaMask account so a reload does not ask the
  // admin to connect again; follow account/network switches in MetaMask.
  useEffect(() => {
    let active = true;
    const sync = () =>
      restoreWallet().then((restored) => {
        if (active) setWallet(restored);
      });

    sync();
    const ethereum = window.ethereum;
    ethereum?.on?.('accountsChanged', sync);
    ethereum?.on?.('chainChanged', sync);

    return () => {
      active = false;
      ethereum?.removeListener?.('accountsChanged', sync);
      ethereum?.removeListener?.('chainChanged', sync);
    };
  }, []);

  const run = async (name, action) => {
    setBusy(name);
    setError(null);
    setNotice(null);
    try {
      await action();
    } catch (err) {
      setError(describeChainError(err));
    } finally {
      setBusy(null);
    }
  };

  const connect = () =>
    run('connect', async () => {
      setWallet(await connectWallet());
    });

  const deploy = () =>
    run('deploy', async () => {
      const { address, txHash } = await deployContract(wallet.signer, relayer.trim());
      saveContractAddress(address);
      setContractAddress(address);
      setNotice(
        `Contract deployed at ${address}. Set VOTING_CONTRACT_ADDRESS to this value on the backend so votes are recorded.`,
      );
      saveTx(election._id, 'deploy', txHash);
      setTxs(savedTxs(election._id));
    });

  const record = (kind, send) =>
    run(kind, async () => {
      const hash = await send(wallet.signer, contractAddress);
      saveTx(election._id, kind, hash);
      setTxs(savedTxs(election._id));
      await refresh(contractAddress);
    });

  const sync = () =>
    run('sync', async () => {
      const { summary } = await electionApi.syncBlockchain(election._id);
      setNotice(`Sent ${summary.submitted} of ${summary.attempted} pending votes to the blockchain.`);
    });

  // Candidates changed after the election was recorded on-chain.
  const candidatesMatch =
    !chain?.exists ||
    (chain.candidates.length === election.candidates.length &&
      election.candidates.every((candidate) => chain.candidates.includes(toChainId(candidate._id))));

  const isOwner = wallet && chain && wallet.account.toLowerCase() === chain.owner.toLowerCase();

  if (!isMetaMaskInstalled()) {
    return (
      <Card title="Blockchain" subtitle="Ethereum Sepolia testnet">
        <div className="alert alert-info">
          <Icon name="info" />
          <span>
            MetaMask was not detected in this browser. Install the MetaMask extension, then reload this page.
          </span>
        </div>
      </Card>
    );
  }

  if (loading) {
    return (
      <Card title="Blockchain" subtitle="Ethereum Sepolia testnet">
        <Loading inline />
      </Card>
    );
  }

  return (
    <Card title="Blockchain" subtitle="Ethereum Sepolia testnet · confirmed in MetaMask">
      <div className="stack">
        <ErrorAlert error={error} />
        {notice && (
          <div className="alert alert-info">
            <Icon name="check_circle" />
            <span>{notice}</span>
          </div>
        )}

        {!wallet ? (
          <div className="row">
            <span>Connect your admin wallet to manage this election on-chain.</span>
            <div className="spacer" />
            <Button icon="account_balance_wallet" loading={busy === 'connect'} onClick={connect}>
              Connect MetaMask
            </Button>
          </div>
        ) : (
          <p className="mono">Wallet: {shortHash(wallet.account, 8)}</p>
        )}

        {!contractAddress && wallet && (
          <div className="stack">
            <div className="alert alert-info">
              <Icon name="info" />
              <span>
                No voting contract yet. Deploy it once from this wallet (it becomes the owner). The relayer is the
                backend wallet that records votes.
              </span>
            </div>
            <Field
              label="Relayer wallet address"
              placeholder="0x…"
              value={relayer}
              onChange={(event) => setRelayer(event.target.value)}
            />
            <Button icon="rocket_launch" loading={busy === 'deploy'} disabled={!relayer.trim()} onClick={deploy}>
              Deploy contract
            </Button>
          </div>
        )}

        {contractAddress && (
          <dl className="detail-list">
            <dt>Contract</dt>
            <dd>
              <a href={addressUrl(contractAddress)} target="_blank" rel="noreferrer" className="mono">
                {shortHash(contractAddress, 10)} ↗
              </a>
            </dd>
            <dt>On-chain status</dt>
            <dd>
              {!chain?.exists
                ? 'Not recorded yet'
                : chain.closed
                  ? `Closed · ${chain.totalVotes} votes`
                  : `Open · ${chain.totalVotes} votes`}
            </dd>
            {txs.deploy && (
              <>
                <dt>Deploy tx</dt>
                <dd>
                  <TxLink hash={txs.deploy} />
                </dd>
              </>
            )}
            {txs.create && (
              <>
                <dt>Election tx</dt>
                <dd>
                  <TxLink hash={txs.create} />
                </dd>
              </>
            )}
            {txs.close && (
              <>
                <dt>Close tx</dt>
                <dd>
                  <TxLink hash={txs.close} />
                </dd>
              </>
            )}
          </dl>
        )}

        {!candidatesMatch && (
          <div className="alert alert-error" role="alert">
            <Icon name="warning" />
            <span>
              The candidates changed after this election was recorded on-chain. Votes for new candidates will be
              rejected by the contract.
            </span>
          </div>
        )}

        {wallet && contractAddress && chain && !isOwner && (
          <div className="alert alert-info">
            <Icon name="info" />
            <span>This wallet is not the contract owner, so it cannot record or close elections.</span>
          </div>
        )}

        {wallet && contractAddress && isOwner && (
          <div className="row">
            {!chain.exists && (
              <Button
                icon="link"
                loading={busy === 'create'}
                disabled={election.candidates.length < 2 || election.phase === 'closed'}
                title={election.candidates.length < 2 ? 'Add at least two candidates first' : undefined}
                onClick={() => record('create', (signer, address) => createElectionOnChain(signer, address, election))}
              >
                Record election on blockchain
              </Button>
            )}
            {chain.exists && !chain.closed && (
              <Button
                variant="secondary"
                icon="lock"
                loading={busy === 'close'}
                disabled={!closedOffChain}
                title={!closedOffChain ? 'Close on-chain once voting has ended' : undefined}
                onClick={() => record('close', (signer, address) => closeElectionOnChain(signer, address, election._id))}
              >
                Close election on blockchain
              </Button>
            )}
            {chain.exists && (
              <Button variant="tonal" icon="sync" loading={busy === 'sync'} onClick={sync}>
                Send pending votes
              </Button>
            )}
          </div>
        )}
      </div>
    </Card>
  );
}
