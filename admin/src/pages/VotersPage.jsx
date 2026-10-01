import { useEffect, useState } from 'react';
import { Link, useNavigate, useSearchParams } from 'react-router-dom';
import { adminApi } from '../api/endpoints';
import {
  Button,
  Card,
  EmptyState,
  ErrorAlert,
  Loading,
  PageHeader,
  SearchField,
  Segmented,
  StatusBadge,
} from '../components/ui';
import { formatDateTime } from '../utils/format';

const FILTERS = [
  { value: 'pending', label: 'Awaiting review', query: { verificationStatus: 'pending' } },
  { value: 'approved', label: 'Approved', query: { approvalStatus: 'approved' } },
  { value: 'rejected', label: 'Rejected', query: { verificationStatus: 'rejected' } },
  { value: 'not_started', label: 'Not submitted', query: { verificationStatus: 'not_started' } },
  { value: 'all', label: 'All', query: {} },
];

const PAGE_SIZE = 20;

export default function VotersPage() {
  const navigate = useNavigate();
  const [params, setParams] = useSearchParams();
  const status = FILTERS.some((f) => f.value === params.get('status')) ? params.get('status') : 'pending';
  const page = Number(params.get('page')) || 1;
  const search = params.get('q') || '';

  const [searchInput, setSearchInput] = useState(search);
  const [data, setData] = useState(null);
  const [error, setError] = useState(null);

  useEffect(() => {
    const filter = FILTERS.find((f) => f.value === status);
    setData(null);
    setError(null);
    adminApi
      .listVoters({ ...filter.query, search, page, limit: PAGE_SIZE })
      .then(setData)
      .catch(setError);
  }, [status, page, search]);

  useEffect(() => {
    const timer = setTimeout(() => {
      if (searchInput !== search) {
        updateParams({ q: searchInput, page: 1 });
      }
    }, 350);
    return () => clearTimeout(timer);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [searchInput]);

  function updateParams(changes) {
    const next = new URLSearchParams(params);
    Object.entries(changes).forEach(([key, value]) => {
      if (value === '' || value === 1 || value === undefined) next.delete(key);
      else next.set(key, value);
    });
    setParams(next);
  }

  return (
    <>
      <PageHeader title="Voters" subtitle="Review identity verifications and voter accounts" />

      <div className="row">
        <Segmented
          label="Filter voters"
          options={FILTERS}
          value={status}
          onChange={(value) => updateParams({ status: value, page: 1 })}
        />
        <div className="spacer" />
        <SearchField
          placeholder="Search name, email or CNIC"
          value={searchInput}
          onChange={(e) => setSearchInput(e.target.value)}
          aria-label="Search voters"
        />
      </div>

      <ErrorAlert error={error} />

      <Card flush>
        {!data && !error && <Loading />}
        {data && data.items.length === 0 && (
          <EmptyState icon="person_search" title="No voters found">
            {search ? 'Try a different search.' : 'Nothing in this list yet.'}
          </EmptyState>
        )}
        {data && data.items.length > 0 && (
          <>
            <div className="table-wrap">
              <table className="table">
                <thead>
                  <tr>
                    <th>Name</th>
                    <th>Email</th>
                    <th>CNIC</th>
                    <th>Verification</th>
                    <th>Approval</th>
                    <th>Submitted</th>
                  </tr>
                </thead>
                <tbody>
                  {data.items.map((voter) => (
                    <tr key={voter._id} className="clickable" onClick={() => navigate(`/voters/${voter._id}`)}>
                      <td>
                        <Link to={`/voters/${voter._id}`} onClick={(e) => e.stopPropagation()}>
                          {voter.fullName}
                        </Link>
                      </td>
                      <td>{voter.email}</td>
                      <td className="mono">{voter.cnic || '—'}</td>
                      <td>
                        <StatusBadge status={voter.verificationStatus} />
                      </td>
                      <td>
                        <StatusBadge status={voter.approvalStatus} />
                      </td>
                      <td>{formatDateTime(voter.verificationSubmittedAt)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
            <div className="pagination">
              <span>
                Page {data.pagination.page} of {data.pagination.totalPages} · {data.pagination.total} voters
              </span>
              <div className="row">
                <Button variant="secondary" icon="chevron_left" disabled={page <= 1} onClick={() => updateParams({ page: page - 1 })}>
                  Previous
                </Button>
                <Button
                  variant="secondary"
                  disabled={page >= data.pagination.totalPages}
                  onClick={() => updateParams({ page: page + 1 })}
                >
                  Next
                </Button>
              </div>
            </div>
          </>
        )}
      </Card>
    </>
  );
}
