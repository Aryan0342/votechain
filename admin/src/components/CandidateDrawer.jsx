import { useState } from 'react';
import { electionApi } from '../api/endpoints';
import { candidateLockReason } from '../utils/electionRules';
import { Avatar, Button, Drawer, ErrorAlert, Field } from './ui';

const EMPTY = { name: '', party: '', symbol: '', manifesto: '' };

/**
 * Add / edit candidate side panel (Stitch "Add New Candidate").
 * Pass `elections` to let the admin choose the election when adding.
 * @param {{ election?: object, elections?: object[], candidate?: object, onClose: Function, onSaved: (election: object) => void }} props
 */
export default function CandidateDrawer({ election, elections, candidate, onClose, onSaved }) {
  const editable = (elections || []).filter((item) => !candidateLockReason(item));
  const [electionId, setElectionId] = useState(election?._id || editable[0]?._id || '');
  const [form, setForm] = useState(() => ({
    ...EMPTY,
    ...(candidate
      ? {
          name: candidate.name || '',
          party: candidate.party || '',
          symbol: candidate.symbol || '',
          manifesto: candidate.manifesto || '',
        }
      : {}),
  }));
  const [error, setError] = useState(null);
  const [saving, setSaving] = useState(false);

  const set = (key) => (event) => setForm({ ...form, [key]: event.target.value });

  const save = async (event) => {
    event?.preventDefault();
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
        ? await electionApi.updateCandidate(electionId, candidate._id, body)
        : await electionApi.addCandidate(electionId, body);
      onSaved(saved);
    } catch (err) {
      setError(err);
      setSaving(false);
    }
  };

  const chooseElection = Boolean(elections) && !candidate;
  const canSave = form.name.trim() && electionId;

  return (
    <Drawer
      title={candidate ? 'Edit Candidate' : 'Add New Candidate'}
      subtitle={
        candidate || !chooseElection
          ? election?.title
          : 'Add a candidate to an election that has not started voting.'
      }
      onClose={onClose}
      footer={
        <div className="drawer-footer-row">
          <Button variant="secondary" size="lg" onClick={onClose}>
            Cancel
          </Button>
          <Button size="lg" type="submit" form="candidate-form" loading={saving} disabled={!canSave}>
            {candidate ? 'Save changes' : 'Add candidate'}
          </Button>
        </div>
      }
    >
      <form id="candidate-form" className="stack" style={{ gap: 20 }} onSubmit={save}>
        <ErrorAlert error={error} />

        <div className="avatar-preview">
          <Avatar name={form.name || '?'} size={64} tone="secondary" />
          <p>Candidates are shown with their initials. Photo uploads are not supported yet.</p>
        </div>

        <Field
          label="Full Legal Name"
          placeholder="Enter candidate’s full name"
          value={form.name}
          onChange={set('name')}
          maxLength={120}
          autoFocus
          required
        />

        {chooseElection && (
          <Field
            label="Election Assignment"
            as="select"
            value={electionId}
            onChange={(e) => setElectionId(e.target.value)}
            hint={editable.length === 0 ? 'No elections accept new candidates right now.' : undefined}
            required
          >
            {editable.length === 0 && <option value="">No editable elections</option>}
            {editable.map((item) => (
              <option key={item._id} value={item._id}>
                {item.title} ({item.phase})
              </option>
            ))}
          </Field>
        )}

        <div className="grid-2">
          <Field
            label="Political Party"
            placeholder="Independent"
            value={form.party}
            onChange={set('party')}
            maxLength={120}
          />
          <Field label="Symbol" placeholder="e.g. Book" value={form.symbol} onChange={set('symbol')} maxLength={60} />
        </div>

        <Field
          label="Manifesto"
          as="textarea"
          placeholder="Short summary voters will see"
          value={form.manifesto}
          onChange={set('manifesto')}
          maxLength={2000}
        />
      </form>
    </Drawer>
  );
}
