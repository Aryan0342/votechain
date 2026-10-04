import { useCallback, useEffect, useRef, useState } from 'react';
import { blockchainApi, electionApi } from '../api/endpoints';
import { formatNumber, plural } from '../utils/format';
import { playVoteSound, readSoundPreference, saveSoundPreference, unlockSound } from '../utils/voteSound';
import { Button, Card, ConfirmModal, EmptyState, ErrorAlert, Icon, IconButton, Loading, ProgressBar } from './ui';

const POLL_MS = 4000;

/**
 * Admin results with per-candidate vote bars. Refreshes itself every few seconds while the tab is visible and
 * plays a chime when a new vote arrives.
 */
export default function ElectionResults({ electionId }) {
  const [results, setResults] = useState(null);
  const [error, setError] = useState(null);
  const [loading, setLoading] = useState(true);
  const [soundOn, setSoundOn] = useState(readSoundPreference);
  const [flash, setFlash] = useState({});
  const [lastUpdated, setLastUpdated] = useState(null);
  const [restoring, setRestoring] = useState(false);
  const [restoreNote, setRestoreNote] = useState(null);
  const previous = useRef(null);
  const soundRef = useRef(soundOn);
  soundRef.current = soundOn;

  // Fetches the tally. `silent` polls keep the UI steady (no spinner, no
  // error flash) and highlight whatever changed since the last response.
  const load = useCallback(
    (silent = false) => {
      if (!silent) {
        setLoading(true);
        setError(null);
      }

      return electionApi
        .results(electionId)
        .then(({ results: data }) => {
          const before = previous.current;
          previous.current = data;

          if (before && data.totalVotes > before.totalVotes) {
            const changed = {};
            data.candidates.forEach((candidate) => {
              const old = before.candidates.find((c) => c.candidateId === candidate.candidateId);
              if (!old || candidate.votes !== old.votes) changed[candidate.candidateId] = true;
            });
            setFlash(changed);
            if (soundRef.current) playVoteSound();
          }

          setResults(data);
          setLastUpdated(new Date());
          if (silent) setError(null);
        })
        .catch((err) => {
          if (!silent) setError(err);
        })
        .finally(() => {
          if (!silent) setLoading(false);
        });
    },
    [electionId],
  );

  useEffect(() => {
    load();
  }, [load]);

  useEffect(() => {
    const tick = () => {
      if (!document.hidden) load(true);
    };
    const timer = setInterval(tick, POLL_MS);
    document.addEventListener('visibilitychange', tick);

    return () => {
      clearInterval(timer);
      document.removeEventListener('visibilitychange', tick);
    };
  }, [load]);

  // Clear the highlight after its animation so the next vote can replay it.
  useEffect(() => {
    if (!Object.keys(flash).length) return undefined;
    const timer = setTimeout(() => setFlash({}), 1600);
    return () => clearTimeout(timer);
  }, [flash]);

  const toggleSound = () => {
    const next = !soundOn;
    setSoundOn(next);
    saveSoundPreference(next);
    if (next) {
      unlockSound();
      playVoteSound();
    }
  };

  const refresh = (
    <div className="row" style={{ gap: 8, flexWrap: 'nowrap' }}>
      <span className="live-pill" title={lastUpdated ? `Updated ${lastUpdated.toLocaleTimeString()}` : undefined}>
        <span className="live-dot" aria-hidden="true" />
        Live
      </span>
      <IconButton
        icon={soundOn ? 'volume_up' : 'volume_off'}
        label={soundOn ? 'Mute new-vote sound' : 'Play a sound for new votes'}
        onClick={toggleSound}
      />
      <Button
        variant="secondary"
        size="sm"
        icon="refresh"
        loading={loading}
        title="Re-check the tally and the vote ledger integrity"
        onClick={() => load()}
      >
        Verify integrity
      </Button>
    </div>
  );

  const leader = results?.totalVotes ? results.candidates[0]?.votes : null;

  return (
    <>
      <Card
        title="Results"
        subtitle={results ? `${plural(results.totalVotes, 'vote')} cast · updates automatically` : 'Live tally'}
        actions={refresh}
      >
        <ErrorAlert error={error} />
        {results?.blockchain?.recorded && (
          <div
            className={`alert ${results.blockchain.matches ? 'alert-success' : 'alert-error'}`}
            role={results.blockchain.matches ? 'status' : 'alert'}
            style={{ marginBottom: 16 }}
          >
            <Icon name={results.blockchain.matches ? 'verified' : 'warning'} />
            <span style={{ flex: 1 }}>
              {results.blockchain.matches
                ? `Matches the blockchain (${plural(results.blockchain.onChainTotal, 'vote')}).`
                : `The database is missing ${plural(results.blockchain.missing, 'vote')} that the blockchain has. Votes may have been deleted. The blockchain count is the true one: ${formatNumber(results.blockchain.onChainTotal)} vs ${formatNumber(results.blockchain.databaseTotal)} in the database.`}
            </span>
          </div>
        )}
        {results?.blockchain?.recorded && !results.blockchain.matches && (
          <div style={{ marginBottom: 16 }}>
            <Button variant="secondary" size="sm" icon="history" onClick={() => setRestoring(true)}>
              Restore votes from blockchain
            </Button>
          </div>
        )}
        {restoreNote && (
          <div className="alert alert-success" role="status" style={{ marginBottom: 16 }}>
            <Icon name="check_circle" />
            <span>{restoreNote}</span>
          </div>
        )}
        {!results && !error && <Loading />}
        {results && results.candidates.length === 0 && <EmptyState icon="group" title="No candidates" />}
        {results && results.candidates.length > 0 && (
          <div className="bars">
            {results.candidates.map((candidate, index) => (
              <div
                key={candidate.candidateId}
                className={`bar-row${flash[candidate.candidateId] ? ' bar-row-flash' : ''}`}
                onClick={unlockSound}
              >
                <div className="bar-head">
                  <span className="bar-name">
                    {candidate.name}
                    {leader && candidate.votes === leader && <span className="leading-tag">Leading</span>}
                    <span className="cell-sub" style={{ display: 'block' }}>
                      {candidate.party || 'Independent'}
                    </span>
                  </span>
                  <span className="bar-value" key={`${candidate.candidateId}-${candidate.votes}`}>
                    {formatNumber(candidate.votes)}
                    <small>
                      {candidate.votes === 1 ? ' vote' : ' votes'} · {candidate.percentage}%
                    </small>
                  </span>
                </div>
                <ProgressBar
                  value={candidate.percentage / 100}
                  tone={index === 0 && results.totalVotes ? 'primary' : 'secondary'}
                  label={`${candidate.name} vote share`}
                />
              </div>
            ))}
          </div>
        )}
      </Card>

      {restoring && (
        <ConfirmModal
          title="Restore votes from the blockchain?"
          message="The votes the blockchain has will be put back into the database for the voters and candidates that still exist. Receipt hashes will be new; the transaction links stay the real ones. Votes not yet on the blockchain are kept."
          confirmLabel="Restore votes"
          onClose={() => setRestoring(false)}
          onConfirm={async () => {
            const { summary } = await blockchainApi.restoreVotes(electionId);
            setRestoring(false);
            setRestoreNote(
              `${summary.message}${summary.unknownVoter ? ` ${summary.unknownVoter} on-chain vote(s) belong to voters that no longer exist.` : ''}`,
            );
            await load(true);
          }}
        />
      )}
    </>
  );
}
