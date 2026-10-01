import { useEffect, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { adminApi } from '../api/endpoints';
import {
  Card,
  EmptyState,
  ErrorAlert,
  Loading,
  PageHeader,
  StatCard,
  StatusBadge,
} from '../components/ui';
import { formatDateTime } from '../utils/format';

export default function DashboardPage() {
  const navigate = useNavigate();
  const [stats, setStats] = useState(null);
  const [queue, setQueue] = useState([]);
  const [error, setError] = useState(null);

  useEffect(() => {
    Promise.all([
      adminApi.stats(),
      adminApi.listVoters({ verificationStatus: 'pending', limit: 5 }),
    ])
      .then(([statsData, votersData]) => {
        setStats(statsData.stats);
        setQueue(votersData.items);
      })
      .catch(setError);
  }, []);

  if (error) return <ErrorAlert error={error} />;
  if (!stats) return <Loading />;

  const { voters, elections } = stats;

  return (
    <>
      <PageHeader title="Dashboard" subtitle="Voter verification and election overview" />

      <div className="grid-2">
        <StatCard
          label="Awaiting review"
          value={voters.pendingReview}
          hint="Verifications to approve or reject"
          to="/voters?status=pending"
        />
        <StatCard label="Approved voters" value={voters.approved} hint={`of ${voters.total} registered`} to="/voters?status=approved" />
        <StatCard label="Active elections" value={elections.active} hint={`${elections.upcoming} upcoming`} to="/elections" />
        <StatCard label="Draft elections" value={elections.draft} hint={`${elections.total} elections in total`} to="/elections" />
      </div>

      <Card
        title="Verification queue"
        flush
        actions={<Link to="/voters?status=pending">View all</Link>}
      >
        {queue.length === 0 ? (
          <EmptyState icon="task_alt" title="All caught up">
            No verifications are waiting for review.
          </EmptyState>
        ) : (
          <div className="table-wrap">
            <table className="table">
              <thead>
                <tr>
                  <th>Name</th>
                  <th>CNIC</th>
                  <th>Submitted</th>
                  <th>Status</th>
                </tr>
              </thead>
              <tbody>
                {queue.map((voter) => (
                  <tr key={voter._id} className="clickable" onClick={() => navigate(`/voters/${voter._id}`)}>
                    <td>
                      <Link to={`/voters/${voter._id}`} onClick={(e) => e.stopPropagation()}>
                        {voter.fullName}
                      </Link>
                    </td>
                    <td className="mono">{voter.cnic || '—'}</td>
                    <td>{formatDateTime(voter.verificationSubmittedAt)}</td>
                    <td>
                      <StatusBadge status={voter.verificationStatus} />
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </Card>
    </>
  );
}
