import { useCallback, useEffect, useState } from 'react';
import { electionApi } from '../api/endpoints';
import { formatNumber, shortHash } from '../utils/format';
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

/** Admin results with per-candidate vote bars plus the vote-ledger integrity check. */
export default function ElectionResults({ electionId }) {
  const [results, setResults] = useState(null);
  const [error, setError] = useState(null);
  const [loading, setLoading] = useState(true);

  const load = useCallback(() => {
    setLoading(true);
    setError(null);
    electionApi
      .results(electionId)
      .then(({ results: data }) => setResults(data))
      .catch(setError)
      .finally(() => setLoading(false));
  }, [electionId]);

  useEffect(load, [load]);

  const refresh = (
    <Button variant="secondary" size="sm" icon="refresh" loading={loading} onClick={load}>
      Re-verify
    </Button>
  );

  const leader = results?.totalVotes ? results.candidates[0]?.votes : null;

  return (
    <>
      <Card
        title="Results"
        subtitle={results ? `${formatNumber(results.totalVotes)} votes cast` : 'Live tally'}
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
                className="bar-row"
              >
                <div className="bar-head">
                  <span className="bar-name">
                    {candidate.name}
                    {leader && candidate.votes === leader && <span className="leading-tag">Leading</span>}
                    <span className="cell-sub" style={{ display: 'block' }}>
                      {candidate.party || 'Independent'}
                    </span>
                  </span>
                  <span className="bar-value">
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
