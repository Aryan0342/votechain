import { useEffect, useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { electionApi } from '../api/endpoints';
import {
  Button,
  Card,
  EmptyState,
  ErrorAlert,
  Field,
  Loading,
  Modal,
  PageHeader,
  StatusBadge,
} from '../components/ui';
import { formatDateTime, fromLocalInput, initials, toLocalInput } from '../utils/format';

const EMPTY_CANDIDATE = { name: '', party: '', symbol: '', manifesto: '' };
const STARTED_PHASES = ['active', 'ended'];

function ElectionForm({ election, onSaved, submitLabel }) {
  const [form, setForm] = useState({
    title: election?.title || '',
    description: election?.description || '',
    startDate: toLocalInput(election?.startDate),
    endDate: toLocalInput(election?.endDate),
  });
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
        multiline
        value={form.description}
        onChange={set('description')}
        maxLength={2000}
        placeholder="Who can vote, what the election is for…"
      />
      <div className="grid-2">
        <Field
          label={startLocked ? 'Starts (locked — voting has started)' : 'Starts'}
          type="datetime-local"
          value={form.startDate}
          onChange={set('startDate')}
          disabled={startLocked}
          required
        />
        <Field label="Ends" type="datetime-local" value={form.endDate} onChange={set('endDate')} required />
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

function CandidateModal({ election, candidate, onClose, onSaved }) {
  const [form, setForm] = useState(candidate ? { ...EMPTY_CANDIDATE, ...candidate } : EMPTY_CANDIDATE);
  const [error, setError] = useState(null);
  const [saving, setSaving] = useState(false);

  const set = (key) => (event) => setForm({ ...form, [key]: event.target.value });

  const save = async () => {
    setSaving(true);
    setError(null);
    const body = {
      name: form.name.trim(),
      party: form.party.trim(),
      symbol: form.symbol.trim(),
      manifesto: form.manifesto.trim(),
    };

    try {
      const { election: saved } = candidate
        ? await electionApi.updateCandidate(election._id, candidate._id, body)
        : await electionApi.addCandidate(election._id, body);
      onSaved(saved);
    } catch (err) {
      setError(err);
      setSaving(false);
    }
  };

  return (
    <Modal
      title={candidate ? 'Edit candidate' : 'Add candidate'}
      onClose={onClose}
      actions={
        <>
          <Button variant="secondary" onClick={onClose}>
            Cancel
          </Button>
          <Button loading={saving} disabled={!form.name.trim()} onClick={save}>
            {candidate ? 'Save' : 'Add candidate'}
          </Button>
        </>
      }
    >
      <ErrorAlert error={error} />
      <Field label="Name" value={form.name} onChange={set('name')} maxLength={120} autoFocus required />
      <div className="grid-2">
        <Field label="Party (optional)" value={form.party} onChange={set('party')} maxLength={120} />
        <Field label="Symbol (optional)" value={form.symbol} onChange={set('symbol')} maxLength={60} />
      </div>
      <Field
        label="Manifesto (optional)"
        multiline
        value={form.manifesto}
        onChange={set('manifesto')}
        maxLength={2000}
      />
    </Modal>
  );
}

function ConfirmModal({ title, message, confirmLabel, variant = 'primary', onConfirm, onClose }) {
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState(null);

  const confirm = async () => {
    setBusy(true);
    setError(null);
    try {
      await onConfirm();
    } catch (err) {
      setError(err);
      setBusy(false);
    }
  };

  return (
    <Modal
      title={title}
      onClose={onClose}
      actions={
        <>
          <Button variant="secondary" onClick={onClose}>
            Cancel
          </Button>
          <Button variant={variant} loading={busy} onClick={confirm}>
            {confirmLabel}
          </Button>
        </>
      }
    >
      <ErrorAlert error={error} />
      <p className="text-secondary" style={{ margin: 0 }}>
        {message}
      </p>
    </Modal>
  );
}

function StatusActions({ election, onConfirm }) {
  const { phase, candidates } = election;

  if (phase === 'draft') {
    return (
      <div className="row">
        <Button variant="secondary" icon="delete" onClick={() => onConfirm('delete')}>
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
    message: 'Voters will be able to see this election. Candidates are locked once voting starts.',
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

export default function ElectionDetailPage() {
  const { id } = useParams();
  const navigate = useNavigate();
  const isNew = id === 'new';

  const [election, setElection] = useState(null);
  const [error, setError] = useState(null);
  const [candidateModal, setCandidateModal] = useState(null);
  const [confirming, setConfirming] = useState(null);

  useEffect(() => {
    if (isNew) return;
    setElection(null);
    electionApi
      .get(id)
      .then(({ election: data }) => setElection(data))
      .catch(setError);
  }, [id, isNew]);

  if (isNew) {
    return (
      <>
        <PageHeader title="New election" subtitle="Elections start as drafts" back={{ to: '/elections', label: 'Elections' }} />
        <Card>
          <ElectionForm submitLabel="Create draft" onSaved={(saved) => navigate(`/elections/${saved._id}`, { replace: true })} />
        </Card>
      </>
    );
  }

  if (error) return <ErrorAlert error={error} />;
  if (!election) return <Loading />;

  const closed = election.phase === 'closed';
  const candidatesLocked = closed || STARTED_PHASES.includes(election.phase);
  const confirmation = confirming && CONFIRMATIONS[confirming];

  const removeCandidate = async (candidate) => {
    const { election: saved } = await electionApi.removeCandidate(election._id, candidate._id);
    setElection(saved);
    setConfirming(null);
  };

  return (
    <>
      <PageHeader
        title={election.title}
        subtitle={`${formatDateTime(election.startDate)} – ${formatDateTime(election.endDate)}`}
        back={{ to: '/elections', label: 'Elections' }}
        actions={
          <div className="row">
            <StatusBadge status={election.phase} />
            <StatusActions election={election} onConfirm={setConfirming} />
          </div>
        }
      />

      {election.phase === 'draft' && election.candidates.length < 2 && (
        <div className="alert alert-info">Add at least two candidates to publish this election.</div>
      )}

      <Card title="Details">
        {closed ? (
          <dl className="detail-list">
            <dt>Description</dt>
            <dd>{election.description || '—'}</dd>
            <dt>Starts</dt>
            <dd>{formatDateTime(election.startDate)}</dd>
            <dt>Ends</dt>
            <dd>{formatDateTime(election.endDate)}</dd>
          </dl>
        ) : (
          <ElectionForm key={election.updatedAt} election={election} submitLabel="Save changes" onSaved={setElection} />
        )}
      </Card>

      <Card
        title={`Candidates (${election.candidates.length})`}
        actions={
          !candidatesLocked && (
            <Button variant="secondary" icon="person_add" onClick={() => setCandidateModal({})}>
              Add candidate
            </Button>
          )
        }
      >
        {candidatesLocked && !closed && (
          <div className="alert alert-info" style={{ marginBottom: 16 }}>
            Candidates are locked because voting has started.
          </div>
        )}
        {election.candidates.length === 0 ? (
          <EmptyState icon="group" title="No candidates yet" />
        ) : (
          <div className="candidate-list">
            {election.candidates.map((candidate) => (
              <div className="candidate" key={candidate._id}>
                <div className="candidate-avatar">{initials(candidate.name)}</div>
                <div className="candidate-body">
                  <strong>{candidate.name}</strong>
                  <p>{[candidate.party, candidate.symbol && `Symbol: ${candidate.symbol}`].filter(Boolean).join(' · ') || 'Independent'}</p>
                  {candidate.manifesto && <p>{candidate.manifesto}</p>}
                </div>
                {!candidatesLocked && (
                  <div className="row" style={{ gap: 4 }}>
                    <Button variant="ghost" icon="edit" aria-label={`Edit ${candidate.name}`} onClick={() => setCandidateModal({ candidate })} />
                    <Button
                      variant="ghost"
                      icon="delete"
                      aria-label={`Remove ${candidate.name}`}
                      onClick={() => setConfirming({ candidate })}
                    />
                  </div>
                )}
              </div>
            ))}
          </div>
        )}
      </Card>

      {candidateModal && (
        <CandidateModal
          election={election}
          candidate={candidateModal.candidate}
          onClose={() => setCandidateModal(null)}
          onSaved={(saved) => {
            setElection(saved);
            setCandidateModal(null);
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
            const result = await confirmation.run(election._id);
            if (confirming === 'delete') {
              navigate('/elections', { replace: true });
              return;
            }
            setElection(result.election);
            setConfirming(null);
          }}
        />
      )}
    </>
  );
}
