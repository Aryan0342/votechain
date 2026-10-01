import { useEffect, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { electionApi } from '../api/endpoints';
import {
  Button,
  Card,
  EmptyState,
  ErrorAlert,
  Loading,
  PageHeader,
  StatusBadge,
} from '../components/ui';
import { formatDateTime } from '../utils/format';

export default function ElectionsPage() {
  const navigate = useNavigate();
  const [elections, setElections] = useState(null);
  const [error, setError] = useState(null);

  useEffect(() => {
    electionApi
      .list()
      .then(({ elections: data }) => setElections(data))
      .catch(setError);
  }, []);

  return (
    <>
      <PageHeader
        title="Elections"
        subtitle="Create elections, add candidates and control publishing"
        actions={
          <Button icon="add" onClick={() => navigate('/elections/new')}>
            New election
          </Button>
        }
      />

      <ErrorAlert error={error} />

      <Card flush>
        {!elections && !error && <Loading />}
        {elections && elections.length === 0 && (
          <EmptyState icon="ballot" title="No elections yet">
            Create a draft election, add at least two candidates, then publish it.
          </EmptyState>
        )}
        {elections && elections.length > 0 && (
          <div className="table-wrap">
            <table className="table">
              <thead>
                <tr>
                  <th>Title</th>
                  <th>Status</th>
                  <th>Starts</th>
                  <th>Ends</th>
                  <th>Candidates</th>
                </tr>
              </thead>
              <tbody>
                {elections.map((election) => (
                  <tr key={election._id} className="clickable" onClick={() => navigate(`/elections/${election._id}`)}>
                    <td>
                      <Link to={`/elections/${election._id}`} onClick={(e) => e.stopPropagation()}>
                        {election.title}
                      </Link>
                    </td>
                    <td>
                      <StatusBadge status={election.phase} />
                    </td>
                    <td>{formatDateTime(election.startDate)}</td>
                    <td>{formatDateTime(election.endDate)}</td>
                    <td>{election.candidates.length}</td>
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
