import { useEffect, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { adminApi, electionApi } from '../api/endpoints';
import {
  Button,
  Card,
  EmptyState,
  ErrorAlert,
  Icon,
  Loading,
  PageHeader,
  ProgressBar,
  StatCard,
  StatusBadge,
} from '../components/ui';
import { formatNumber, formatRelative } from '../utils/format';

const BAR_TONES = ['primary', 'secondary', 'muted'];
const PHASES = ['active', 'upcoming', 'draft', 'ended', 'closed'];
const PHASE_TONES = { active: 'primary', upcoming: 'secondary' };

function percent(part, whole) {
  return whole ? Math.round((part / whole) * 100) : 0;
}

/** Recent verification submissions and newly created elections, newest first. */
function buildActivity(pendingVoters, elections) {
  const items = [
    ...pendingVoters.map((voter) => ({
      key: `v-${voter._id}`,
      at: voter.verificationSubmittedAt || voter.updatedAt,
      icon: 'person_check',
      tone: 'warning',
      title: `${voter.fullName} submitted verification`,
      detail: voter.cnic ? `CNIC ${voter.cnic}` : voter.email,
      to: `/voters/${voter._id}?status=pending`,
      badge: <StatusBadge status="pending" label="Review" />,
    })),
    ...elections.map((election) => ({
      key: `e-${election._id}`,
      at: election.createdAt,
      icon: 'add_box',
      tone: 'info',
      title: `${election.title} created`,
      detail: `${election.candidates.length} candidate${election.candidates.length === 1 ? '' : 's'}`,
      to: `/elections/${election._id}`,
      badge: <StatusBadge status={election.phase} />,
    })),
  ];

  return items
    .filter((item) => item.at)
    .sort((a, b) => new Date(b.at) - new Date(a.at))
    .slice(0, 6);
}

export default function DashboardPage() {
  const navigate = useNavigate();
  const [data, setData] = useState(null);
  const [error, setError] = useState(null);

  useEffect(() => {
    Promise.all([
      adminApi.stats(),
      electionApi.list(),
      adminApi.listVoters({ verificationStatus: 'pending', limit: 5 }),
    ])
      .then(([statsData, electionsData, votersData]) =>
        setData({
          stats: statsData.stats,
          elections: electionsData.elections,
          pending: votersData.items,
        }),
      )
      .catch(setError);
  }, []);

  if (error) return <ErrorAlert error={error} />;
  if (!data) return <Loading />;

  const { voters, elections: electionCounts, votesCast } = data.stats;
  const submitted = voters.total - voters.notStarted;

  const ranked = data.elections
    .filter((election) => election.phase !== 'draft')
    .sort((a, b) => (b.votesCast || 0) - (a.votesCast || 0))
    .slice(0, 5);
  const maxVotes = Math.max(1, ...ranked.map((election) => election.votesCast || 0));
  const activity = buildActivity(data.pending, data.elections);

  return (
    <>
      <PageHeader
        title="System Overview"
        subtitle="Live status of voter verification, elections and the vote ledger"
        actions={
          <>
            {voters.pendingReview > 0 ? (
              <Link to="/voters?status=pending" className="status-pill status-pill-warning">
                <Icon name="pending_actions" />
                {voters.pendingReview} awaiting review
              </Link>
            ) : (
              <span className="status-pill">
                <Icon name="task_alt" />
                Review queue clear
              </span>
            )}
            <Button icon="add" onClick={() => navigate('/elections/new')}>
              Create Election
            </Button>
          </>
        }
      />

      <div className="stat-grid">
        <StatCard
          label="Registered Voters"
          icon="how_to_reg"
          value={formatNumber(voters.total)}
          progress={voters.total ? submitted / voters.total : 0}
          hint={`${formatNumber(submitted)} submitted verification`}
          to="/voters?status=all"
        />
        <StatCard
          label="Approved Voters"
          icon="verified_user"
          value={formatNumber(voters.approved)}
          progress={voters.total ? voters.approved / voters.total : 0}
          hint={`${percent(voters.approved, voters.total)}% of registered · ${formatNumber(voters.rejected)} rejected`}
          to="/voters?status=approved"
        />
        <StatCard
          label="Active Elections"
          icon="how_to_vote"
          value={formatNumber(electionCounts.active)}
          hint={`${electionCounts.upcoming} upcoming · ${electionCounts.draft} draft · ${electionCounts.total} total`}
          to="/elections"
        />
        <StatCard
          label="Votes Cast"
          icon="fingerprint"
          tone="highlight"
          value={formatNumber(votesCast)}
          hint="Recorded in the hash-chained vote ledger"
          to="/elections"
        />
      </div>

      <div className="dash-grid">
        <Card title="Election Weighting" subtitle="Published elections by total votes cast">
          {ranked.length === 0 ? (
            <EmptyState icon="ballot" title="No published elections">
              Publish an election to start collecting votes.
            </EmptyState>
          ) : (
            <div className="bars">
              {ranked.map((election, index) => (
                <Link key={election._id} to={`/elections/${election._id}`} className="bar-row">
                  <div className="bar-head">
                    <span className="bar-name truncate">{election.title}</span>
                    <StatusBadge status={election.phase} />
                    <span className="bar-value">
                      {formatNumber(election.votesCast)}
                      <small>votes</small>
                    </span>
                  </div>
                  <ProgressBar
                    value={(election.votesCast || 0) / maxVotes}
                    tone={BAR_TONES[Math.min(index, BAR_TONES.length - 1)]}
                    label={`${election.title} votes`}
                  />
                </Link>
              ))}
            </div>
          )}
        </Card>

        <Card title="Elections by Phase" subtitle={`${electionCounts.total} elections in total`}>
          <div className="phase-list">
            {PHASES.map((phase) => (
              <div key={phase} className="phase-row">
                <StatusBadge status={phase} />
                <ProgressBar
                  value={electionCounts.total ? electionCounts[phase] / electionCounts.total : 0}
                  tone={PHASE_TONES[phase] || 'muted'}
                  label={`${phase} elections`}
                />
                <strong>{electionCounts[phase]}</strong>
              </div>
            ))}
          </div>
        </Card>
      </div>

      <div className="dash-grid dash-grid-wide">
        <Card
          title="Recent Activity"
          flush
          actions={<Link to="/voters?status=pending">Open review queue</Link>}
        >
          {activity.length === 0 ? (
            <EmptyState icon="history" title="No recent activity" />
          ) : (
            <ul className="activity">
              {activity.map((item) => (
                <li key={item.key}>
                  <Link to={item.to} className="activity-item">
                    <span className={`activity-icon activity-icon-${item.tone}`}>
                      <Icon name={item.icon} />
                    </span>
                    <span className="activity-body">
                      <strong className="truncate">{item.title}</strong>
                      <span className="truncate">{item.detail}</span>
                    </span>
                    <span className="activity-meta">
                      {formatRelative(item.at)}
                      {item.badge}
                    </span>
                  </Link>
                </li>
              ))}
            </ul>
          )}
        </Card>

        <section className="card ledger-card">
          <h2>
            <Icon name="link" />
            Vote Ledger
          </h2>
          <p>
            Every ballot is appended to a per-election, hash-chained ledger. Each entry stores the hash of the
            one before it, so any edit or deletion breaks the chain.
          </p>
          <ul>
            <li>{formatNumber(votesCast)} votes recorded across all elections</li>
            <li>Integrity is re-verified each time you open an election’s results</li>
          </ul>
          <Link to="/elections">
            Verify an election <Icon name="arrow_forward" />
          </Link>
        </section>
      </div>
    </>
  );
}
