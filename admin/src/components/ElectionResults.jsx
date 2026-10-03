import { useCallback, useEffect, useRef, useState } from 'react';
import { electionApi } from '../api/endpoints';
import { formatNumber, shortHash } from '../utils/format';
import { playVoteSound, readSoundPreference, saveSoundPreference, unlockSound } from '../utils/voteSound';
import { Button, Card, EmptyState, ErrorAlert, Icon, IconButton, Loading, ProgressBar } from './ui';

function LedgerIntegrity({ ledger }) {
  const [copied, setCopied] = useState(false);

  const copy = async () => {
    try {
      await navigator.clipboard.writeText(ledger.latestHash);
      setCopied(true);
      setTimeout(() => setCopied(false), 1500);
    } catch {
      setCopied(false);
    }
  };

  return (
    <div className="stack">
      {ledger.valid ? (
        <div className="ledger-status" data-testid="ledger-status">
          <Icon name="verified" filled />
          <div>
            <strong>Ledger intact ✓</strong>
            <span>
              All {formatNumber(ledger.length)} entr{ledger.length === 1 ? 'y' : 'ies'} re-hashed and linked correctly.
            </span>
          </div>
        </div>
      ) : (
        <div className="ledger-status ledger-status-broken" data-testid="ledger-status">
          <Icon name="gpp_bad" filled />
          <div>
            <strong>Chain broken at entry #{ledger.brokenAt}</strong>
            <span>An entry no longer matches its hash. Votes from #{ledger.brokenAt} onward cannot be trusted.</span>
          </div>
        </div>
      )}

      <div className="ledger-facts">
        <div>
          <span>Ledger length</span>
          <strong>{formatNumber(ledger.length)}</strong>
        </div>
        <div>
          <span>Algorithm</span>
          <strong>SHA-256</strong>
        </div>
      </div>

      {ledger.latestHash && (
        <div>
          <span className="field-label">Latest entry hash</span>
          <div className="hash" title={ledger.latestHash} style={{ marginTop: 8 }}>
            <Icon name="tag" />
            <span>{shortHash(ledger.latestHash, 10)}</span>
            <IconButton icon={copied ? 'check' : 'content_copy'} label="Copy full hash" onClick={copy} />
          </div>
        </div>
      )}
    </div>
  );
}

const POLL_MS = 4000;

/**
 * Admin results with per-candidate vote bars plus the vote-ledger integrity
 * check. Refreshes itself every few seconds while the tab is visible and
 * plays a chime when a new vote arrives.
 */
export default function ElectionResults({ electionId }) {
  const [results, setResults] = useState(null);
  const [error, setError] = useState(null);
  const [loading, setLoading] = useState(true);
  const [soundOn, setSoundOn] = useState(readSoundPreference);
  const [flash, setFlash] = useState({});
  const [lastUpdated, setLastUpdated] = useState(null);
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
      <Button variant="secondary" size="sm" icon="refresh" loading={loading} onClick={() => load()}>
        Re-verify
      </Button>
    </div>
  );

  const leader = results?.totalVotes ? results.candidates[0]?.votes : null;

  return (
    <>
      <Card
        title="Results"
        subtitle={results ? `${formatNumber(results.totalVotes)} votes cast · updates automatically` : 'Live tally'}
        actions={refresh}
      >
        <ErrorAlert error={error} />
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
                    <small>{candidate.percentage}%</small>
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

      {results?.ledger && (
        <Card title="Vote Ledger" subtitle="Hash-chained and tamper-evident" className="ledger-panel">
          <LedgerIntegrity ledger={results.ledger} />
        </Card>
      )}
    </>
  );
}
