import { useEffect, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { electionApi } from '../api/endpoints';
import {
  Button,
  Card,
  ConfirmModal,
  EmptyState,
  ErrorAlert,
  Icon,
  IconButton,
  Loading,
  PageHeader,
  ProgressBar,
  SearchField,
  Segmented,
  StatusBadge,
} from '../components/ui';
import { formatNumber, formatRelative, formatShortDate, formatTime } from '../utils/format';

const PHASE_FILTERS = [
  { value: 'all', label: 'All' },
  { value: 'active', label: 'Active' },
  { value: 'upcoming', label: 'Upcoming' },
  { value: 'draft', label: 'Draft' },
  { value: 'ended', label: 'Ended' },
  { value: 'closed', label: 'Closed' },
];

function shortId(id) {
  return id.slice(-6).toUpperCase();
}

function elapsed(election) {
  const start = new Date(election.startDate).getTime();
  const end = new Date(election.endDate).getTime();
  return end > start ? (Date.now() - start) / (end - start) : 0;
}

function FeaturedElection({ election }) {
  const live = election.phase === 'active';
  return (
    <Link to={`/elections/${election._id}`} className="card feature-card">
      <div className="feature-top">
        <StatusBadge status={election.phase} label={live ? 'Live election' : 'Upcoming'} />
        <span className="feature-id">ID: {shortId(election._id)}</span>
      </div>
      <h2 className="feature-title">{election.title}</h2>
      <div className="feature-metric">
        <strong>{formatNumber(election.votesCast)}</strong>
        <span>{Number(election.votesCast) === 1 ? 'vote' : 'votes'} cast</span>
      </div>
      <ProgressBar
        value={live ? elapsed(election) : 0}
        tone={live ? 'primary' : 'secondary'}
        label="Voting window elapsed"
      />
      <div className="feature-foot">
        <Icon name="schedule" />
        {live ? `Voting ends ${formatRelative(election.endDate)}` : `Voting starts ${formatRelative(election.startDate)}`}
      </div>
    </Link>
  );
}

export default function ElectionsPage() {
  const navigate = useNavigate();
  const [elections, setElections] = useState(null);
  const [error, setError] = useState(null);
  const [phase, setPhase] = useState('all');
  const [search, setSearch] = useState('');
  const [deleting, setDeleting] = useState(null);

  const load = () =>
    electionApi
      .list()
      .then(({ elections: data }) => setElections(data))
      .catch(setError);

  useEffect(() => {
    load();
  }, []);

  const featured = (elections || [])
    .filter((election) => ['active', 'upcoming'].includes(election.phase))
    .sort((a, b) => (a.phase === b.phase ? new Date(a.endDate) - new Date(b.endDate) : a.phase === 'active' ? -1 : 1))
    .slice(0, 2);

  const totalVotes = (elections || []).reduce((sum, election) => sum + (election.votesCast || 0), 0);
  const liveCount = (elections || []).filter((election) => election.phase === 'active').length;

  const term = search.trim().toLowerCase();
  const visible = (elections || []).filter(
    (election) =>
      (phase === 'all' || election.phase === phase) &&
      (!term || election.title.toLowerCase().includes(term) || (election.description || '').toLowerCase().includes(term)),
  );

  return (
    <>
      <PageHeader
        title="Election Management"
        subtitle="Configure, monitor, and finalize elections and their candidates."
        actions={
          <Button icon="add" size="lg" onClick={() => navigate('/elections/new')}>
            Create election
          </Button>
        }
      />

      <ErrorAlert error={error} />

      {elections && elections.length > 0 && (
        <div className="feature-grid">
          {featured.map((election) => (
            <FeaturedElection key={election._id} election={election} />
          ))}
          <div className="card summary-card">
            <h2 className="card-title" style={{ fontSize: 18 }}>
              Vote Ledger Totals
            </h2>
            <div className="summary-split">
              <div>
                <span>Votes recorded</span>
                <strong className="mono">{formatNumber(totalVotes)}</strong>
              </div>
              <div>
                <span>Live elections</span>
                <strong className="good">{liveCount}</strong>
              </div>
            </div>
            <div className="spacer" />
            <Button variant="secondary" icon="groups" onClick={() => navigate('/candidates')}>
              Manage Candidates
            </Button>
          </div>
        </div>
      )}

      <Card flush>
        <div className="toolbar">
          <Segmented label="Filter by status" options={PHASE_FILTERS} value={phase} onChange={setPhase} />
          <div className="spacer" />
          <SearchField
            placeholder="Search elections…"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            aria-label="Search elections"
          />
        </div>

        {!elections && !error && <Loading />}
        {elections && elections.length === 0 && (
          <EmptyState icon="ballot" title="No elections yet">
            Create a draft election, add at least two candidates, then publish it.
          </EmptyState>
        )}
        {elections && elections.length > 0 && visible.length === 0 && (
          <EmptyState icon="filter_alt_off" title="No elections match this filter" />
        )}
        {visible.length > 0 && (
          <div className="table-wrap">
            <table className="table">
              <thead>
                <tr>
                  <th>Election Name</th>
                  <th>Schedule</th>
                  <th>Status</th>
                  <th>Candidates</th>
                  <th>Votes</th>
                  <th className="actions">Actions</th>
                </tr>
              </thead>
              <tbody>
                {visible.map((election) => (
                  <tr key={election._id} className="clickable" onClick={() => navigate(`/elections/${election._id}`)}>
                    <td style={{ minWidth: 200 }}>
                      <div className="cell-title">
                        <Link to={`/elections/${election._id}`} onClick={(e) => e.stopPropagation()}>
                          {election.title}
                        </Link>
                      </div>
                      <div className="cell-sub mono">ID: {shortId(election._id)}</div>
                    </td>
                    <td className="nowrap">
                      {formatShortDate(election.startDate)} – {formatShortDate(election.endDate)}
                      <div className="cell-sub">
                        {formatTime(election.startDate)} – {formatTime(election.endDate)}
                      </div>
                    </td>
                    <td>
                      <StatusBadge status={election.phase} />
                    </td>
                    <td className="nowrap">
                      {election.candidates.length} candidate{election.candidates.length === 1 ? '' : 's'}
                    </td>
                    <td className="votes-cell nowrap">
                      {election.phase === 'draft' ? (
                        <span>—</span>
                      ) : (
                        <>
                          <strong>{formatNumber(election.votesCast)}</strong>
                          <span>
                            {Number(election.votesCast) === 1 ? 'vote' : 'votes'} ·{' '}
                            {election.phase === 'closed' ? 'final' : 'recorded'}
                          </span>
                        </>
                      )}
                    </td>
                    <td className="actions" onClick={(e) => e.stopPropagation()}>
                      {election.phase !== 'draft' && (
                        <IconButton
                          icon="bar_chart"
                          label={`Results for ${election.title}`}
                          onClick={() => navigate(`/elections/${election._id}#results`)}
                        />
                      )}
                      {election.phase !== 'closed' && (
                        <IconButton
                          icon="edit"
                          label={`Edit ${election.title}`}
                          onClick={() => navigate(`/elections/${election._id}`)}
                        />
                      )}
                      {election.phase === 'draft' && (
                        <IconButton
                          icon="delete"
                          tone="danger"
                          label={`Delete ${election.title}`}
                          onClick={() => setDeleting(election)}
                        />
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </Card>

      {deleting && (
        <ConfirmModal
          title="Delete draft election?"
          message={`“${deleting.title}” and its candidates will be permanently deleted.`}
          confirmLabel="Delete"
          variant="destructive"
          onClose={() => setDeleting(null)}
          onConfirm={async () => {
            await electionApi.remove(deleting._id);
            setDeleting(null);
            await load();
          }}
        />
      )}
    </>
  );
}
