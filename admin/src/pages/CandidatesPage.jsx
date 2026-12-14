import { Fragment, useEffect, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { candidateApi, electionApi } from '../api/endpoints';
import CandidateDrawer from '../components/CandidateDrawer';
import CandidateLoginModal from '../components/CandidateLoginModal';
import {
  Avatar,
  Button,
  Card,
  ConfirmModal,
  EmptyState,
  ErrorAlert,
  Field,
  FilterChips,
  Icon,
  IconButton,
  Loading,
  PageHeader,
  Pagination,
  SearchField,
  StatCard,
} from '../components/ui';
import { candidateLockReason, candidateRemoveReason } from '../utils/electionRules';
import { formatNumber } from '../utils/format';

const PAGE_SIZE = 10;

const personKey = (candidate) =>
  [candidate.name, candidate.party].map((part) => (part || '').trim().toLowerCase()).join('|');

export default function CandidatesPage() {
  const [params, setParams] = useSearchParams();
  const electionFilter = params.get('election') || 'all';
  const [elections, setElections] = useState(null);
  const [profiles, setProfiles] = useState([]);
  const [error, setError] = useState(null);
  const [search, setSearch] = useState('');
  const [lockFilter, setLockFilter] = useState('all');
  const [page, setPage] = useState(1);
  const [drawer, setDrawer] = useState(null);
  const [removing, setRemoving] = useState(null);
  const [loginFor, setLoginFor] = useState(null);
  const [loginError, setLoginError] = useState(null);

  useEffect(() => {
    electionApi
      .list()
      .then(({ elections: data }) => setElections(data))
      .catch(setError);
    candidateApi
      .list()
      .then(({ candidates }) => setProfiles(candidates))
      .catch(setError);
  }, []);

  useEffect(() => setPage(1), [electionFilter, search, lockFilter]);

  /** Swaps in an election returned by a candidate mutation. */
  const replaceElection = (saved) =>
    setElections((current) =>
      current.map((item) => (item._id === saved._id ? { ...saved, votesCast: item.votesCast } : item)),
    );

  const profileOf = (candidate) => profiles.find((profile) => personKey(profile) === personKey(candidate));

  /** Opens the login dialog; a candidate that exists only on a ballot gets a saved profile first. */
  const openLogin = async (candidate) => {
    setLoginError(null);
    try {
      let profile = profileOf(candidate);
      if (!profile) {
        const { name, party, symbol, symbolImage, manifesto } = candidate;
        ({ candidate: profile } = await candidateApi.create({ name, party, symbol, symbolImage, manifesto }));
        setProfiles((current) => [profile, ...current]);
      }
      setLoginFor(profile);
    } catch (err) {
      setLoginError(err);
    }
  };

  // One row per person; the elections they stand in are listed inside the row.
  const people = new Map();
  const personOf = (candidate) => {
    const key = personKey(candidate);
    if (!people.has(key)) people.set(key, { key, candidate, entries: [] });
    return people.get(key);
  };
  (elections || []).forEach((election) =>
    election.candidates.forEach((candidate) => personOf(candidate).entries.push({ election, candidate })),
  );
  // Saved candidates that are not on any election yet.
  profiles.forEach((profile) => personOf(profile));
  const rows = [...people.values()];
  const allEntries = rows.flatMap((person) => person.entries);
  const lockedCount = allEntries.filter(({ election }) => candidateLockReason(election)).length;
  const draftsShort = (elections || []).filter(
    (election) => election.phase === 'draft' && election.candidates.length < 2,
  ).length;

  const term = search.trim().toLowerCase();
  const visible = rows
    .map((person) => {
      const { candidate } = person;
      const entries = person.entries.filter(
        ({ election }) =>
          (electionFilter === 'all' || election._id === electionFilter) &&
          (lockFilter === 'all' || (lockFilter === 'locked') === Boolean(candidateLockReason(election))),
      );
      const loose = person.entries.length === 0;
      const keep = loose ? electionFilter === 'all' && lockFilter !== 'locked' : entries.length > 0;
      const matches =
        !term ||
        candidate.name.toLowerCase().includes(term) ||
        (candidate.party || '').toLowerCase().includes(term) ||
        (candidate.symbol || '').toLowerCase().includes(term) ||
        entries.some(({ election }) => election.title.toLowerCase().includes(term));
      return keep && matches ? { ...person, entries } : null;
    })
    .filter(Boolean);
  const totalPages = Math.max(1, Math.ceil(visible.length / PAGE_SIZE));
  const pageRows = visible.slice((page - 1) * PAGE_SIZE, page * PAGE_SIZE);
  const hasLoose = pageRows.some((person) => person.entries.length === 0);

  const setElectionFilter = (value) => {
    const next = new URLSearchParams(params);
    if (value === 'all') next.delete('election');
    else next.set('election', value);
    setParams(next, { replace: true });
  };

  const selectedElection = (elections || []).find((election) => election._id === electionFilter);

  return (
    <>
      <PageHeader
        eyebrow={
          <>
            Portal <Icon name="chevron_right" /> <strong>Candidate Management</strong>
          </>
        }
        title="Candidate Management"
        subtitle="Review and manage election candidates across all elections."
        actions={
          <Button
            icon="person_add"
            size="lg"
            disabled={!elections}
            onClick={() => setDrawer({ election: selectedElection && !candidateLockReason(selectedElection) ? selectedElection : undefined })}
          >
            Add Candidate
          </Button>
        }
      />

      <ErrorAlert error={error} />
      <ErrorAlert error={loginError} />

      {elections && (
        <div className="stat-grid">
          <StatCard
            label="Total Candidates"
            value={formatNumber(rows.length)}
            hint={`${formatNumber(allEntries.length)} places on ${elections.length} elections`}
          />
          <StatCard
            label="Editable"
            value={formatNumber(allEntries.length - lockedCount)}
            tone="highlight"
            hint="Places in a draft or upcoming election"
          />
          <StatCard label="Locked" value={formatNumber(lockedCount)} hint="Places where voting started or the election closed" />
          <StatCard
            label="Drafts Needing Candidates"
            value={formatNumber(draftsShort)}
            tone={draftsShort ? 'warning' : 'default'}
            hint="Draft elections with fewer than two"
          />
        </div>
      )}

      <Card flush>
        <div className="toolbar">
          <Field
            as="select"
            aria-label="Filter by election"
            value={electionFilter}
            onChange={(e) => setElectionFilter(e.target.value)}
          >
            <option value="all">All elections</option>
            {(elections || []).map((election) => (
              <option key={election._id} value={election._id}>
                {election.title}
              </option>
            ))}
          </Field>
          <FilterChips
            label="Filter by status"
            value={lockFilter}
            onChange={setLockFilter}
            options={[
              { value: 'all', label: 'All' },
              { value: 'editable', label: 'Editable' },
              { value: 'locked', label: 'Locked' },
            ]}
          />
          <div className="spacer" />
          <SearchField
            placeholder="Search name, party, symbol or election…"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            aria-label="Search candidates"
          />
        </div>

        {!elections && !error && <Loading />}
        {elections && visible.length === 0 && (
          <EmptyState
            icon="person_search"
            title={
              rows.length === 0
                ? 'No candidates yet'
                : selectedElection && !term && lockFilter === 'all'
                  ? 'No candidates in this election yet'
                  : 'No candidates match'
            }
          >
            {rows.length === 0
              ? 'Add a candidate here, with or without an election.'
              : selectedElection && !term && lockFilter === 'all'
                ? 'Use Add Candidate to put the first one on the ballot.'
                : 'Try another election, status or search.'}
          </EmptyState>
        )}
        {pageRows.length > 0 && (
          <>
            <div className="table-wrap">
              <table className="table table-roomy">
                <thead>
                  <tr>
                    <th>Candidate</th>
                    <th>Elections</th>
                    <th>Political Party</th>
                    <th>App login</th>
                    {hasLoose && <th className="actions">Actions</th>}
                  </tr>
                </thead>
                <tbody>
                  {pageRows.map(({ key, candidate, entries }) => (
                    <tr key={key}>
                      <td style={{ minWidth: 200 }}>
                        <div className="cell-main">
                          <Avatar name={candidate.name} size={44} image={candidate.symbolImage} />
                          <div style={{ minWidth: 0 }}>
                            <div className="cell-title">{candidate.name}</div>
                            <div className="cell-sub">
                              {candidate.symbol ? `Symbol: ${candidate.symbol}` : `ID: ${candidate._id.slice(-6).toUpperCase()}`}
                            </div>
                          </div>
                        </div>
                      </td>
                      <td style={{ minWidth: 380 }}>
                        {entries.length === 0 ? (
                          <span className="cell-sub">Not on any election yet</span>
                        ) : (
                          <div
                            style={{
                              display: 'grid',
                              gridTemplateColumns: 'minmax(0, 1fr) auto auto auto',
                              columnGap: 8,
                              rowGap: 4,
                              alignItems: 'center',
                            }}
                          >
                            {entries.map(({ election, candidate: entry }) => {
                              const lockReason = candidateLockReason(election);
                              const removeReason = candidateRemoveReason(election);
                              return (
                                <Fragment key={election._id}>
                                  <Link to={`/elections/${election._id}`} className="cell-title">
                                    {election.title}
                                  </Link>
                                  <span
                                    className={`badge badge-${lockReason ? 'muted' : 'success'}`}
                                    title={lockReason ? `${lockReason}. Candidate details cannot be edited.` : 'Can still be edited'}
                                  >
                                    {lockReason ? 'Locked' : 'Editable'}
                                  </span>
                                  <IconButton
                                    icon="edit"
                                    label={`Edit ${candidate.name} in ${election.title}`}
                                    title={lockReason || `Edit in ${election.title}`}
                                    disabled={Boolean(lockReason)}
                                    onClick={() => setDrawer({ election, candidate: entry })}
                                  />
                                  <IconButton
                                    icon="delete"
                                    tone="danger"
                                    label={`Remove ${candidate.name} from ${election.title}`}
                                    title={removeReason || `Remove from ${election.title}`}
                                    disabled={Boolean(removeReason)}
                                    onClick={() => setRemoving({ election, candidate: entry })}
                                  />
                                </Fragment>
                              );
                            })}
                          </div>
                        )}
                      </td>
                      <td className="nowrap">
                        <span className={`party${candidate.party ? '' : ' party-independent'}`}>
                          {candidate.party || 'Independent'}
                        </span>
                      </td>
                      <td style={{ minWidth: 170 }}>
                        {profileOf(candidate)?.account ? (
                          <div className="cell-main" style={{ gap: 6 }}>
                            <div style={{ minWidth: 0 }}>
                              <div className="cell-title truncate" title={profileOf(candidate).account.email}>
                                {profileOf(candidate).account.email}
                              </div>
                              <div className="cell-sub">Can sign in</div>
                            </div>
                            <IconButton
                              icon="key"
                              label={`Reset login for ${candidate.name}`}
                              onClick={() => openLogin(candidate)}
                            />
                          </div>
                        ) : (
                          <Button variant="tonal" size="sm" icon="login" onClick={() => openLogin(candidate)}>
                            Create login
                          </Button>
                        )}
                      </td>
                      {hasLoose && (
                      <td className="actions">
                        {entries.length === 0 && (
                          <>
                            <IconButton
                              icon="edit"
                              label={`Edit ${candidate.name}`}
                              onClick={() => setDrawer({ profile: candidate })}
                            />
                            <IconButton
                              icon="delete"
                              tone="danger"
                              label={`Remove ${candidate.name}`}
                              onClick={() => setRemoving({ election: null, candidate })}
                            />
                          </>
                        )}
                      </td>
                      )}
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
            <Pagination
              page={page}
              totalPages={totalPages}
              total={visible.length}
              pageSize={PAGE_SIZE}
              noun="candidates"
              onChange={setPage}
            />
          </>
        )}
      </Card>

      {drawer && (
        <CandidateDrawer
          election={drawer.election}
          elections={drawer.candidate || drawer.profile ? undefined : elections}
          candidate={drawer.candidate}
          profile={drawer.profile}
          onClose={() => setDrawer(null)}
          onSaved={(saved, options) => {
            if (saved) replaceElection(saved);
            if (options?.profile) {
              setProfiles((current) => [
                options.profile,
                ...current.filter((item) => item._id !== options.profile._id),
              ]);
            }
            if (!options?.keepOpen) setDrawer(null);
          }}
        />
      )}

      {loginFor && (
        <CandidateLoginModal
          profile={loginFor}
          onClose={() => setLoginFor(null)}
          onSaved={(account) =>
            setProfiles((current) =>
              current.map((item) => (item._id === loginFor._id ? { ...item, account } : item)),
            )
          }
        />
      )}

      {removing && (
        <ConfirmModal
          title="Remove candidate?"
          message={
            removing.election
              ? `${removing.candidate.name} will be removed from “${removing.election.title}”.`
              : `${removing.candidate.name} will be deleted from your candidate list.`
          }
          confirmLabel="Remove"
          variant="destructive"
          onClose={() => setRemoving(null)}
          onConfirm={async () => {
            if (removing.election) {
              const { election: saved } = await electionApi.removeCandidate(
                removing.election._id,
                removing.candidate._id,
              );
              replaceElection(saved);
            } else {
              await candidateApi.remove(removing.candidate._id);
              setProfiles((current) => current.filter((item) => item._id !== removing.candidate._id));
            }
            setRemoving(null);
          }}
        />
      )}
    </>
  );
}
