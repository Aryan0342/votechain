import VoterTabs from '../components/VoterTabs';
import { useCallback, useEffect, useState } from 'react';
import { Outlet, useMatch, useNavigate, useSearchParams } from 'react-router-dom';
import { adminApi } from '../api/endpoints';
import {
  Avatar,
  Card,
  EmptyState,
  ErrorAlert,
  FilterChips,
  Icon,
  IconButton,
  Loading,
  PageHeader,
  Pagination,
  SearchField,
  StatusBadge,
} from '../components/ui';
import { formatDate, formatNumber, maskCnic } from '../utils/format';

const FILTERS = [
  { value: 'all', label: 'All Voters', query: {}, stat: 'total' },
  { value: 'pending', label: 'Pending Approval', query: { verificationStatus: 'pending' }, stat: 'pendingReview' },
  { value: 'approved', label: 'Approved', query: { approvalStatus: 'approved' }, stat: 'approved' },
  { value: 'rejected', label: 'Rejected', query: { approvalStatus: 'rejected' }, stat: 'rejected' },
  { value: 'not_started', label: 'Not Submitted', query: { verificationStatus: 'not_started' }, stat: 'notStarted' },
];

const PAGE_SIZE = 10;

// Selfies already fetched this session, so scrolling or paging does not reload them.
const photoCache = new Map();

/** The voter's liveness selfie as a round photo; initials until it loads or when there is none. */
export function VoterAvatar({ voter, size = 38, tone = 'secondary' }) {
  const [src, setSrc] = useState(() => photoCache.get(voter._id) || null);

  useEffect(() => {
    setSrc(photoCache.get(voter._id) || null);
    if (!voter.faceRegistered || photoCache.has(voter._id)) return undefined;

    let cancelled = false;
    adminApi
      .voterDocument(voter._id, 'selfie')
      .then((blob) => {
        const url = URL.createObjectURL(blob);
        photoCache.set(voter._id, url);
        if (!cancelled) setSrc(url);
      })
      .catch(() => {
        // No photo is fine: the initials stay.
      });

    return () => {
      cancelled = true;
    };
  }, [voter._id, voter.faceRegistered]);

  if (!src) return <Avatar name={voter.fullName} size={size} tone={tone} />;
  return <img className="avatar-photo" src={src} alt="" style={{ width: size, height: size }} />;
}

export function FaceRegistered({ value }) {
  return value ? (
    <span className="yes-no yes-no-yes">
      <Icon name="face" /> Registered
    </span>
  ) : (
    <span className="yes-no yes-no-no">
      <Icon name="face_retouching_off" /> Not registered
    </span>
  );
}

export default function VotersPage() {
  const navigate = useNavigate();
  const selected = useMatch('/voters/:id')?.params.id;
  const [params, setParams] = useSearchParams();
  const status = FILTERS.some((f) => f.value === params.get('status')) ? params.get('status') : 'all';
  const page = Number(params.get('page')) || 1;
  const search = params.get('q') || '';

  const [searchInput, setSearchInput] = useState(search);
  const [data, setData] = useState(null);
  const [counts, setCounts] = useState(null);
  const [error, setError] = useState(null);
  const [version, setVersion] = useState(0);

  useEffect(() => {
    const filter = FILTERS.find((f) => f.value === status);
    setError(null);
    adminApi
      .listVoters({ ...filter.query, search, page, limit: PAGE_SIZE })
      .then(setData)
      .catch(setError);
  }, [status, page, search, version]);

  useEffect(() => {
    adminApi
      .stats()
      .then(({ stats }) => setCounts(stats.voters))
      .catch(() => setCounts(null));
  }, [version]);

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
      if (value === '' || value === 1 || value === undefined || (key === 'status' && value === 'all')) {
        next.delete(key);
      } else {
        next.set(key, value);
      }
    });
    setParams(next);
  }

  const openVoter = (id) => navigate({ pathname: `/voters/${id}`, search: params.toString() });
  const refresh = useCallback(() => setVersion((v) => v + 1), []);

  const chipOptions = FILTERS.map((filter) => ({
    value: filter.value,
    label: filter.label,
    count: filter.value === 'pending' && counts ? counts.pendingReview : undefined,
  }));

  return (
    <>
      <VoterTabs />
      <PageHeader
        title="Voter Management"
        subtitle={
          <>
            <Icon name="person_check" /> Total registered voters:{' '}
            <strong>{counts ? formatNumber(counts.total) : '…'}</strong>
          </>
        }
      />

      <div className="row" style={{ alignItems: 'flex-start' }}>
        <FilterChips
          label="Filter voters"
          options={chipOptions}
          value={status}
          onChange={(value) => updateParams({ status: value, page: 1 })}
        />
        <div className="spacer" />
        <SearchField
          placeholder="Search by name, email or CNIC…"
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
                    <th>Profile</th>
                    <th>CNIC Number</th>
                    <th>Verification</th>
                    <th>Face</th>
                    <th>Submitted</th>
                    <th>Status</th>
                    <th className="actions">Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {data.items.map((voter) => (
                    <tr
                      key={voter._id}
                      className={`clickable${selected === voter._id ? ' selected' : ''}`}
                      onClick={() => openVoter(voter._id)}
                    >
                      <td>
                        <div className="cell-main">
                          <VoterAvatar voter={voter} size={38} tone={voter.approvalStatus === 'approved' ? 'primary' : 'secondary'} />
                          <div style={{ minWidth: 0 }}>
                            <div className="cell-title">{voter.fullName}</div>
                            <div className="cell-sub">{voter.email}</div>
                          </div>
                        </div>
                      </td>
                      <td className="mono">{maskCnic(voter.cnic)}</td>
                      <td>
                        <StatusBadge
                          status={voter.verificationStatus}
                          label={voter.verificationStatus === 'pending' ? 'Pending review' : undefined}
                        />
                      </td>
                      <td className="nowrap">
                        <FaceRegistered value={voter.faceRegistered} />
                      </td>
                      <td className="nowrap">{formatDate(voter.verificationSubmittedAt)}</td>
                      <td>
                        <StatusBadge
                          status={voter.approvalStatus}
                          // No documents yet: there is nothing to approve, so not "Pending".
                          label={
                            voter.approvalStatus === 'pending' && voter.verificationStatus === 'not_started'
                              ? 'Not ready'
                              : undefined
                          }
                        />
                      </td>
                      <td className="actions">
                        <IconButton
                          icon="visibility"
                          label={`View ${voter.fullName}`}
                          onClick={(e) => {
                            e.stopPropagation();
                            openVoter(voter._id);
                          }}
                        />
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
            <Pagination
              page={data.pagination.page}
              totalPages={data.pagination.totalPages}
              total={data.pagination.total}
              pageSize={data.pagination.limit}
              noun={status === 'all' ? 'voters' : `${FILTERS.find((f) => f.value === status).label.toLowerCase()} voters`}
              onChange={(next) => updateParams({ page: next })}
            />
          </>
        )}
      </Card>

      <Outlet
        context={{
          refresh,
          close: () => navigate({ pathname: '/voters', search: params.toString() }),
        }}
      />
    </>
  );
}
