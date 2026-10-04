import { useCallback, useEffect, useState } from 'react';
import { addressUrl, readElection, resolveContractAddress, toChainId } from '../blockchain/wallet';
import { plural, shortHash } from '../utils/format';
import { Button, Card, Icon, Loading } from './ui';

const RECHECK_MS = 8000;

/**
 * The blockchain side of an election, read-only. The backend records the
 * election on Ethereum Sepolia by itself when it is published, and adds every
 * vote after that, so there is nothing for the admin to sign or click here.
 */
export default function BlockchainCard({ election }) {
  const [state, setState] = useState({ loading: true });
  const published = election.phase !== 'draft';

  const load = useCallback(async () => {
    try {
      const address = await resolveContractAddress();
      if (!address) {
        setState({ address: null });
        return;
      }
      setState({ address, chain: await readElection(address, election._id) });
    } catch {
      setState({ failed: true });
    }
  }, [election._id]);

  useEffect(() => {
    load();
  }, [load, election.candidates.length, election.phase]);

  // While the election is being recorded, look again every few seconds.
  const recorded = Boolean(state.chain?.exists);
  useEffect(() => {
    if (!published || recorded || state.loading || state.failed || !state.address) return undefined;
    const timer = setInterval(load, RECHECK_MS);
    return () => clearInterval(timer);
  }, [published, recorded, state.loading, state.failed, state.address, load]);

  const { chain, address } = state;

  // Candidates changed after the election was recorded on-chain.
  const candidatesMatch =
    !chain?.exists ||
    (chain.candidates.length === election.candidates.length &&
      election.candidates.every((candidate) => chain.candidates.includes(toChainId(candidate._id))));

  let body;
  if (state.loading) {
    body = <Loading inline />;
  } else if (state.failed) {
    body = (
      <div className="stack">
        <div className="alert alert-warning">
          <Icon name="warning" />
          <span>The blockchain could not be read just now.</span>
        </div>
        <div>
          <Button variant="secondary" size="sm" icon="refresh" onClick={load}>
            Try again
          </Button>
        </div>
      </div>
    );
  } else if (!address) {
    body = (
      <div className="alert alert-info">
        <Icon name="info" />
        <span>Blockchain recording is not set up on the server, so votes are stored without it.</span>
      </div>
    );
  } else if (!recorded && !published) {
    body = (
      <div className="alert alert-info">
        <Icon name="info" />
        <span>Not recorded yet. This election is recorded on the blockchain automatically when you publish it.</span>
      </div>
    );
  } else if (!recorded) {
    body = (
      <div className="alert alert-warning">
        <Icon name="schedule" />
        <span>
          Recording on the blockchain… This happens automatically and normally takes under a minute. If it stays
          here, the first vote records it.
        </span>
      </div>
    );
  } else {
    body = (
      <div className="stack">
        <div className="alert alert-success">
          <Icon name="check_circle" />
          <span>Recorded on Ethereum Sepolia.</span>
        </div>
        <dl className="detail-list">
          <dt>Status</dt>
          <dd>{chain.closed ? 'Closed' : 'Open · new votes are added automatically'}</dd>
          <dt>Votes on the blockchain</dt>
          <dd>{plural(chain.totalVotes, 'vote')}</dd>
          <dt>Contract</dt>
          <dd>
            <a href={addressUrl(address)} target="_blank" rel="noreferrer" className="mono">
              {shortHash(address, 10)} ↗
            </a>
          </dd>
        </dl>
        {!candidatesMatch && (
          <div className="alert alert-error" role="alert">
            <Icon name="warning" />
            <span>
              The candidates changed after this election was recorded on-chain. Votes for new candidates will be
              rejected by the contract.
            </span>
          </div>
        )}
      </div>
    );
  }

  return (
    <Card title="Blockchain record" subtitle="Ethereum Sepolia testnet · recorded automatically">
      {body}
    </Card>
  );
}
