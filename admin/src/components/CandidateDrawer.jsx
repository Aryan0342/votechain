import { useRef, useState } from 'react';
import { electionApi } from '../api/endpoints';
import { candidateLockReason } from '../utils/electionRules';
import { fileToSymbolImage } from '../utils/symbolImage';
import { Avatar, Button, Drawer, ErrorAlert, Field } from './ui';

const EMPTY = { name: '', party: '', symbol: '', symbolImage: '', manifesto: '' };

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
          symbolImage: candidate.symbolImage || '',
          manifesto: candidate.manifesto || '',
        }
      : {}),
  }));
  const [error, setError] = useState(null);
  const [saving, setSaving] = useState(false);
  const [imageError, setImageError] = useState('');
  const fileInput = useRef(null);

  const set = (key) => (event) => setForm({ ...form, [key]: event.target.value });

  const save = async (event) => {
    event?.preventDefault();
    setSaving(true);
    setError(null);
    const body = {
      name: form.name.trim(),
      party: form.party.trim(),
      symbol: form.symbol.trim(),
      // '' removes a picture that was set before.
      symbolImage: form.symbolImage,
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

  const pickImage = async (event) => {
    const file = event.target.files?.[0];
    event.target.value = '';
    if (!file) return;
    setImageError('');
    try {
      setForm((current) => ({ ...current, symbolImage: '' }));
      const symbolImage = await fileToSymbolImage(file);
      setForm((current) => ({ ...current, symbolImage }));
    } catch (err) {
      setImageError(err.message);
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
          {form.symbolImage ? (
            <img className="symbol-preview" src={form.symbolImage} alt="Election symbol" />
          ) : (
            <Avatar name={form.name || '?'} size={64} tone="secondary" />
          )}
          <div className="stack" style={{ gap: 8 }}>
            <p>
              Add the election symbol as a picture. Voters see it on the ballot next to the candidate.
              PNG, JPG, WebP or SVG; it is shrunk to 256 px.
            </p>
            <div className="row" style={{ gap: 8 }}>
              <Button type="button" variant="secondary" onClick={() => fileInput.current?.click()}>
                {form.symbolImage ? 'Change picture' : 'Upload symbol picture'}
              </Button>
              {form.symbolImage && (
                <Button type="button" variant="secondary" onClick={() => setForm({ ...form, symbolImage: '' })}>
                  Remove
                </Button>
              )}
            </div>
            {imageError && <p className="field-error">{imageError}</p>}
            <input ref={fileInput} type="file" accept="image/*" hidden onChange={pickImage} />
          </div>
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
