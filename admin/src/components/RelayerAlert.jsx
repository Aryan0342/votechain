import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { blockchainApi } from '../api/endpoints';
import { formatNumber } from '../utils/format';
import { Icon } from './ui';

const REFRESH_MS = 60 * 1000;

/**
 * Warns the admin when the relayer wallet is low on ETH, cannot write votes, or
 * votes are waiting to be written to the blockchain. Silent when all is well.
 */
export default function RelayerAlert() {
  const [status, setStatus] = useState(null);

  useEffect(() => {
    let alive = true;

    const load = async () => {
      try {
        const { status: next } = await blockchainApi.status();
        if (alive) setStatus(next);
      } catch {
        // The banner is a courtesy; never break the page because of it.
      }
    };

    load();
    const timer = setInterval(load, REFRESH_MS);
    return () => {
      alive = false;
      clearInterval(timer);
    };
  }, []);

  if (!status?.enabled) return null;

  const problems = [];

  if (status.lowBalance) {
    problems.push(
      `The relayer wallet is low on ETH (${status.balanceEth.toFixed(4)} left). Send Sepolia ETH to ${status.relayerAddress} or votes will stop being recorded on the blockchain.`,
    );
  }

  if (status.lastError) {
    problems.push(`Last blockchain error: ${status.lastError}`);
  }

  if (status.pendingVotes > 0 && problems.length === 0) {
    problems.push(
      `${status.pendingVotes} vote(s) are waiting to be written to the blockchain. They are retried automatically every 30 seconds.`,
    );
  }

  const lost = status.integrity?.issues || [];

  if (problems.length === 0 && lost.length === 0) return null;

  return (
    <>
      {lost.length > 0 && (
        <div className="alert alert-error" role="alert">
          <Icon name="gpp_maybe" />
          <div>
            <strong>Votes are missing from the database.</strong> The blockchain still has them:
            {lost.map((issue) => (
              <div key={issue.electionId}>
                <Link to={`/elections/${issue.electionId}#results`}>{issue.title}</Link>: blockchain{' '}
                {formatNumber(issue.onChain)}, database {formatNumber(issue.inDatabase)} (
                {issue.missing} missing). Open the election and use “Restore votes from blockchain”.
              </div>
            ))}
          </div>
        </div>
      )}
      {problems.length > 0 && (
    <div className="alert alert-warning" role="alert">
      <Icon name="warning" />
      <div>
        {problems.map((text) => (
          <div key={text}>{text}</div>
        ))}
        {status.pendingVotes > 0 && (status.lowBalance || status.lastError) && (
          <div>{status.pendingVotes} vote(s) are saved and will be sent as soon as this is fixed.</div>
        )}
      </div>
    </div>
      )}
    </>
  );
}
