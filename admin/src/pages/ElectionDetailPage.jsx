import { useEffect, useRef, useState } from 'react';
import { useLocation, useNavigate, useParams } from 'react-router-dom';
import { registryApi, electionApi } from '../api/endpoints';
import AuditCard from '../components/AuditCard';
import BlockchainCard from '../components/BlockchainCard';
import CandidateDrawer from '../components/CandidateDrawer';
import DateTimeField, { addDays, inMinutes, toInputValue, tomorrowAt } from '../components/DateTimeField';
import ExistingCandidatesModal from '../components/ExistingCandidatesModal';
import ElectionResults from '../components/ElectionResults';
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
  StatusBadge,
} from '../components/ui';
import { candidateLockReason, candidateRemoveReason, STARTED_PHASES } from '../utils/electionRules';
import { formatDateTime, formatNumber, fromLocalInput, toLocalInput, plural } from '../utils/format';

function ElectionForm({ election, onSaved, submitLabel }) {
  const [form, setForm] = useState(() => {
    // A new election starts with sensible dates: in ~10 minutes, for one day.
    const start = toLocalInput(election?.startDate) || (election ? '' : toInputValue(inMinutes(10)));
    return {
      title: election?.title || '',
      description: election?.description || '',
      startDate: start,
      endDate: toLocalInput(election?.endDate) || (election || !start ? '' : toInputValue(addDays(start, 1))),
      groups: election?.eligibleGroups || [],
    };
  });
  const [allGroups, setAllGroups] = useState([]);
  // Who can vote is fixed once the election is published.
  const groupsLocked = Boolean(election && election.status !== 'draft');

  useEffect(() => {
    registryApi
      .groups()
      .then(({ groups }) => setAllGroups(groups))
      .catch(() => setAllGroups([]));
  }, []);
  const [error, setError] = useState(null);
  const [saving, setSaving] = useState(false);
  const startLocked = election && STARTED_PHASES.includes(election.phase);

  const set = (key) => (event) => setForm({ ...form, [key]: event.target.value });

  const handleSubmit = async (event) => {
    event.preventDefault();
    setSaving(true);
    setError(null);

    const body = {
      title: form.title.trim(),
      description: form.description.trim(),
      endDate: fromLocalInput(form.endDate),
      ...(groupsLocked ? {} : { eligibleGroups: form.groups }),
      ...(startLocked ? {} : { startDate: fromLocalInput(form.startDate) }),
    };

    try {
      const { election: saved } = election
        ? await electionApi.update(election._id, body)
        : await electionApi.create(body);
      onSaved(saved);
    } catch (err) {
      setError(err);
    } finally {
      setSaving(false);
    }
  };

  return (
    <form className="stack" onSubmit={handleSubmit}>
      <ErrorAlert error={error} />
      <Field label="Title" value={form.title} onChange={set('title')} maxLength={160} required />
      <Field
        label="Description"
        as="textarea"
        value={form.description}
        onChange={set('description')}
        maxLength={2000}
        placeholder="Who can vote, what the election is for…"
      />
      <div className="field">
        <span className="field-label">Who can vote</span>
        <FilterChips
          label="Who can vote"
          value={form.groups.length === 0 ? 'all' : 'groups'}
          onChange={(value) => {
            if (groupsLocked) return;
            setForm({ ...form, groups: value === 'all' ? [] : form.groups.length ? form.groups : allGroups.slice(0, 1) });
          }}
          options={[
            { value: 'all', label: 'Everyone on the voter list' },
            { value: 'groups', label: 'Only selected groups' },
          ]}
        />
        {form.groups.length > 0 && (
          <div className="chips" role="group" aria-label="Eligible groups" style={{ marginTop: 8 }}>
            {[...new Set([...allGroups, ...form.groups])].map((group) => {
              const on = form.groups.includes(group);
              return (
                <button
                  key={group}
                  type="button"
                  className={`chip${on ? ' chip-active' : ''}`}
                  aria-pressed={on}
                  disabled={groupsLocked}
                  onClick={() =>
                    setForm({
                      ...form,
                      groups: on ? form.groups.filter((item) => item !== group) : [...form.groups, group],
                    })
                  }
                >
                  {group}
                </button>
              );
            })}
          </div>
        )}
        <span className="field-hint">
          {groupsLocked
            ? 'Locked: who can vote cannot change after the election is published.'
            : allGroups.length === 0 && form.groups.length === 0
              ? 'Give people a group in the Voter List to limit an election to them.'
              : 'Only voters in a selected group can vote. Everyone can still see the results.'}
        </span>
      </div>
      <div className="datetime-pair">
        <DateTimeField
          label={startLocked ? 'Starts (locked — voting has started)' : 'Starts'}
          value={form.startDate}
          onChange={(value) => setForm({ ...form, startDate: value })}
          disabled={startLocked}
          presets={[
            { label: 'In 10 min', at: () => inMinutes(10) },
            { label: 'In 1 hour', at: () => inMinutes(60) },
            { label: 'Tomorrow 9 AM', at: () => tomorrowAt(9) },
          ]}
        />
        <DateTimeField
          label="Ends"
          value={form.endDate}
          onChange={(value) => setForm({ ...form, endDate: value })}
          presets={[
            { label: '+1 day', at: () => addDays(form.startDate, 1) },
            { label: '+3 days', at: () => addDays(form.startDate, 3) },
            { label: '+1 week', at: () => addDays(form.startDate, 7) },
          ]}
        />
      </div>
      <div className="row">
        <div className="spacer" />
        <Button
          type="submit"
          loading={saving}
          disabled={!form.title.trim() || !form.startDate || !form.endDate}
        >
          {submitLabel}
        </Button>
      </div>
    </form>
  );
}

function StatusActions({ election, onConfirm }) {
  const { phase, candidates } = election;

  if (phase === 'draft') {
    return (
      <div className="row">
        <Button variant="danger-outline" icon="delete" onClick={() => onConfirm('delete')}>
          Delete
        </Button>
        <Button
          icon="publish"
          disabled={candidates.length < 2}
          title={candidates.length < 2 ? 'Add at least two candidates first' : undefined}
          onClick={() => onConfirm('publish')}
        >
          Publish
        </Button>
      </div>
    );
  }

  if (phase === 'upcoming') {
    return (
      <div className="row">
        <Button variant="secondary" onClick={() => onConfirm('unpublish')}>
          Move back to draft
        </Button>
        <Button variant="secondary" icon="lock" onClick={() => onConfirm('close')}>
          Close
        </Button>
      </div>
    );
  }

  if (STARTED_PHASES.includes(phase)) {
    return (
      <Button variant="secondary" icon="lock" onClick={() => onConfirm('close')}>
        Close election
      </Button>
    );
  }

  return null;
}

const CONFIRMATIONS = {
  publish: {
    title: 'Publish election?',
    message:
      'Voters will be able to see it, and the election is recorded on the blockchain automatically. Candidates are locked once voting starts.',
    confirmLabel: 'Publish',
    run: (id) => electionApi.changeStatus(id, 'published'),
  },
  unpublish: {
    title: 'Move back to draft?',
    message: 'Voters will no longer see this election until it is published again.',
    confirmLabel: 'Move to draft',
    run: (id) => electionApi.changeStatus(id, 'draft'),
  },
  close: {
    title: 'Close election?',
    message: 'Closing is permanent. The election can no longer be edited.',
    confirmLabel: 'Close election',
    variant: 'destructive',
    run: (id) => electionApi.changeStatus(id, 'closed'),
  },
  delete: {
    title: 'Delete draft election?',
    message: 'This permanently deletes the draft and its candidates.',
    confirmLabel: 'Delete',
    variant: 'destructive',
    run: (id) => electionApi.remove(id),
  },
};

function PublishChecklist({ election }) {
  const enough = election.candidates.length >= 2;
  const future = new Date(election.startDate) > new Date();
  const items = [
    { ok: enough, label: `At least two candidates (${election.candidates.length}/2)` },
    { ok: future, label: 'Start time is in the future' },
  ];

  return (
    <Card title="Ready to publish?" subtitle="Drafts are hidden from voters until published">
      <ul className="timeline">
        {items.map((item) => (
          <li key={item.label}>
            <span className={`icon tone-${item.ok ? 'success' : 'warning'}`} aria-hidden="true">
              {item.ok ? 'check' : 'priority_high'}
            </span>
            <div>
              <strong>{item.label}</strong>
              <span>{item.ok ? 'Done' : 'Required before publishing'}</span>
            </div>
          </li>
        ))}
      </ul>
    </Card>
  );
}

export default function ElectionDetailPage() {
  const { id } = useParams();
  const navigate = useNavigate();
  const location = useLocation();
  const isNew = id === 'new';
  const resultsRef = useRef(null);

  const [election, setElection] = useState(null);
  const [error, setError] = useState(null);
  const [candidateDrawer, setCandidateDrawer] = useState(null);
  const [existingOpen, setExistingOpen] = useState(false);
  const [confirming, setConfirming] = useState(null);

  useEffect(() => {
    if (isNew) return;
    setElection(null);
    electionApi
      .get(id)
      .then(({ election: data }) => setElection(data))
      .catch(setError);
  }, [id, isNew]);

  useEffect(() => {
    if (election && location.hash === '#results') {
      resultsRef.current?.scrollIntoView({ behavior: 'smooth', block: 'start' });
    }
  }, [election, location.hash]);

  if (isNew) {
    return (
      <>
        <PageHeader
          title="Create election"
          subtitle="Elections start as drafts. Add candidates, then publish."
          back={{ to: '/elections', label: 'Election Management' }}
        />
        <Card title="Election details">
          <ElectionForm
            submitLabel="Create draft"
            onSaved={(saved) => navigate(`/elections/${saved._id}`, { replace: true })}
          />
        </Card>
      </>
    );
  }

  if (error) return <ErrorAlert error={error} />;
  if (!election) return <Loading />;

  const closed = election.phase === 'closed';
  const lockReason = candidateLockReason(election);
  const removeReason = candidateRemoveReason(election);
  const confirmation = typeof confirming === 'string' && CONFIRMATIONS[confirming];
  // Mutation responses omit the admin-only vote count; keep the last known one.
  const keepVotes = (saved) => setElection({ ...saved, votesCast: election.votesCast });

  const removeCandidate = async (candidate) => {
    const { election: saved } = await electionApi.removeCandidate(election._id, candidate._id);
    keepVotes(saved);
    setConfirming(null);
  };

  return (
    <>
      <PageHeader
        title={election.title}
        eyebrow={<span className="mono">ID: {election._id.slice(-6).toUpperCase()}</span>}
        subtitle={
          <>
            <StatusBadge status={election.phase} />
            <Icon name="event" />
            {formatDateTime(election.startDate)} – {formatDateTime(election.endDate)}
            {election.phase !== 'draft' && (
              <>
                <Icon name="how_to_vote" />
                <strong>{plural(election.votesCast, 'vote')}</strong>
              </>
            )}
          </>
        }
        back={{ to: '/elections', label: 'Election Management' }}
        actions={<StatusActions election={election} onConfirm={setConfirming} />}
      />

      {election.phase === 'draft' && election.candidates.length < 2 && (
        <div className="alert alert-info">
          <Icon name="info" />
          <span>Add at least two candidates to publish this election.</span>
        </div>
      )}

      <div className="detail-layout">
        <div>
          <Card title="Details">
            {closed ? (
              <dl className="detail-list">
                <dt>Description</dt>
                <dd>{election.description || '—'}</dd>
                <dt>Who can vote</dt>
                <dd>{election.eligibleGroups?.length ? election.eligibleGroups.join(', ') : 'Everyone on the voter list'}</dd>
                <dt>Starts</dt>
                <dd>{formatDateTime(election.startDate)}</dd>
                <dt>Ends</dt>
                <dd>{formatDateTime(election.endDate)}</dd>
              </dl>
            ) : (
              <ElectionForm key={election.updatedAt} election={election} submitLabel="Save changes" onSaved={keepVotes} />
            )}
          </Card>

          <Card
            title={`Candidates (${election.candidates.length})`}
            actions={
              !lockReason && (
                <div className="row" style={{ gap: 8, flexWrap: 'nowrap' }}>
                  <Button
                    variant="secondary"
                    icon="group_add"
                    title="Reuse candidates from another election"
                    onClick={() => setExistingOpen(true)}
                  >
                    Use existing
                  </Button>
                  <Button variant="tonal" icon="person_add" onClick={() => setCandidateDrawer({})}>
                    Add candidate
                  </Button>
                </div>
              )
            }
          >
            {lockReason && !closed && (
              <div className="alert alert-info" style={{ marginBottom: 16 }}>
                <Icon name="lock" />
                <span>Candidates are locked because voting has started.</span>
              </div>
            )}
            {election.candidates.length === 0 ? (
              <EmptyState icon="group" title="No candidates yet" />
            ) : (
              <div className="candidate-list">
                {election.candidates.map((candidate) => (
                  <div className="candidate" key={candidate._id}>
                    <Avatar name={candidate.name} size={44} image={candidate.symbolImage} />
                    <div className="candidate-body">
                      <strong>{candidate.name}</strong>
                      <p>
                        {[candidate.party || 'Independent', candidate.symbol && `Symbol: ${candidate.symbol}`]
                          .filter(Boolean)
                          .join(' · ')}
                      </p>
                      {candidate.manifesto && <p>{candidate.manifesto}</p>}
                    </div>
                    {!lockReason && (
                      <div className="row" style={{ gap: 4, flexWrap: 'nowrap' }}>
                        <IconButton
                          icon="edit"
                          label={`Edit ${candidate.name}`}
                          onClick={() => setCandidateDrawer({ candidate })}
                        />
                        <IconButton
                          icon="delete"
                          tone="danger"
                          label={`Remove ${candidate.name}`}
                          title={removeReason || `Remove ${candidate.name}`}
                          disabled={Boolean(removeReason)}
                          onClick={() => setConfirming({ candidate })}
                        />
                      </div>
                    )}
                  </div>
                ))}
              </div>
            )}
          </Card>

          <BlockchainCard key={`${election._id}-${election.updatedAt}`} election={election} />
          {election.phase !== 'draft' && <AuditCard electionId={election._id} title={election.title} />}
        </div>

        <div ref={resultsRef} id="results">
          {election.phase === 'draft' ? (
            <PublishChecklist election={election} />
          ) : (
            <ElectionResults key={`${election._id}-${election.updatedAt}`} electionId={election._id} />
          )}
        </div>
      </div>

      {candidateDrawer && (
        <CandidateDrawer
          election={election}
          candidate={candidateDrawer.candidate}
          onClose={() => setCandidateDrawer(null)}
          onSaved={(saved, options) => {
            keepVotes(saved);
            if (!options?.keepOpen) setCandidateDrawer(null);
          }}
        />
      )}

      {existingOpen && (
        <ExistingCandidatesModal
          election={election}
          onClose={() => setExistingOpen(false)}
          onSaved={(saved) => {
            keepVotes(saved);
            setExistingOpen(false);
          }}
        />
      )}

      {confirming?.candidate && (
        <ConfirmModal
          title="Remove candidate?"
          message={`${confirming.candidate.name} will be removed from this election.`}
          confirmLabel="Remove"
          variant="destructive"
          onClose={() => setConfirming(null)}
          onConfirm={() => removeCandidate(confirming.candidate)}
        />
      )}

      {confirmation && (
        <ConfirmModal
          {...confirmation}
          onClose={() => setConfirming(null)}
          onConfirm={async () => {
            const result = await confirmation.run(election._id, election);
            if (confirming === 'delete') {
              navigate('/elections', { replace: true });
              return;
            }
            keepVotes(result.election);
            setConfirming(null);
          }}
        />
      )}
    </>
  );
}
