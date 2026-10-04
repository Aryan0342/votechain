import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { blockchainApi } from '../api/endpoints';
import { formatNumber } from '../utils/format';
import { Icon, IconButton } from './ui';

const REFRESH_MS = 60 * 1000;
const DAY_MS = 24 * 3600e3;

const DISMISSED_KEY = 'votechain.dismissedRestore';

function readDismissed() {
  try {
    return localStorage.getItem(DISMISSED_KEY);
  } catch {
    return null;
  }
}

const NAMES = { users: 'voter accounts', elections: 'elections', votes: 'votes', verificationdocuments: 'identity photos' };

/**
 * Banners at the top of every page, silent when all is well:
 *  - data that went missing from the database and was put back from the backup
 *  - votes missing from the database that the blockchain still has
 *  - the relayer wallet low on ETH, a blockchain error, votes waiting for the chain
 */
export default function RelayerAlert() {
  const [status, setStatus] = useState(null);
  const [dismissed, setDismissed] = useState(readDismissed);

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

  if (!status) return null;

  const backup = status.backup;
  const healed = backup?.healed || [];
  const healedRecently =
    healed.length > 0 &&
    backup.healedAt &&
    Date.now() - new Date(backup.healedAt).getTime() < DAY_MS &&
    dismissed !== backup.healedAt;

  const dismiss = () => {
    try {
      localStorage.setItem(DISMISSED_KEY, backup.healedAt);
    } catch {
      // Dismissing just hides it until the page is reloaded.
    }
    setDismissed(backup.healedAt);
  };
  const lost = status.integrity?.issues || [];

  const problems = [];

  if (status.enabled) {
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
  }

  if (!healedRecently && lost.length === 0 && problems.length === 0) return null;

  return (
    <>
      {healedRecently && (
        <div className="alert alert-warning" role="alert">
          <Icon name="settings_backup_restore" />
          <div>
            <strong>Data was missing from the database and has been restored from the backup.</strong>{' '}
            {healed.map((entry) => `${formatNumber(entry.count)} ${NAMES[entry.collection] || entry.collection}`).join(', ')}
            . Someone may have deleted it outside the app.
          </div>
          <IconButton icon="close" label="Dismiss" onClick={dismiss} />
        </div>
      )}

      {lost.length > 0 && (
        <div className="alert alert-error" role="alert">
          <Icon name="gpp_maybe" />
          <div>
            <strong>Votes are missing from the database.</strong> The blockchain still has them:
            {lost.map((issue) => (
              <div key={issue.electionId}>
                <Link to={`/elections/${issue.electionId}#results`}>{issue.title}</Link>: blockchain{' '}
                {formatNumber(issue.onChain)}, database {formatNumber(issue.inDatabase)} ({issue.missing} missing).
                Open the election and use “Restore votes from blockchain”.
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
