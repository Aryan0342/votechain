import { useEffect, useMemo, useRef, useState } from 'react';
import { candidateApi, electionApi } from '../api/endpoints';
import { candidateLockReason } from '../utils/electionRules';
import { fileToSymbolImage } from '../utils/symbolImage';
import { Avatar, Button, ConfirmModal, Drawer, ErrorAlert, Field, Icon } from './ui';

const EMPTY = { name: '', party: '', symbol: '', symbolImage: '', manifesto: '' };
const LIMITS = { name: 120, party: 120, symbol: 60, manifesto: 2000 };

const sameName = (a, b) => a.trim().toLowerCase() === b.trim().toLowerCase();

/** "48 KB" / "1.2 MB" for the picture that was chosen. */
function fileSize(bytes) {
  if (bytes < 1024 * 1024) return `${Math.max(1, Math.round(bytes / 1024))} KB`;
  return `${(bytes / (1024 * 1024)).toFixed(1)} MB`;
}

/**
 * Add / edit candidate side panel.
 * Pass `elections` to let the admin choose the election when adding; the
 * election is optional: with none chosen the candidate is saved to the
 * candidate list and can be put on any election later ("Add existing").
 * Pass `profile` to edit a candidate from that list.
 * @param {{ election?: object, elections?: object[], candidate?: object, profile?: object, onClose: Function, onSaved: (election: object|null, options?: { keepOpen?: boolean, profile?: object }) => void }} props
 */
export default function CandidateDrawer({ election, elections, candidate, profile, onClose, onSaved }) {
  const editable = (elections || []).filter((item) => !candidateLockReason(item));
  const [electionId, setElectionId] = useState(election?._id || '');
  const editing = candidate || profile;

  const initial = useMemo(
    () => ({
      ...EMPTY,
      ...(editing
        ? {
            name: editing.name || '',
            party: editing.party || '',
            symbol: editing.symbol || '',
            symbolImage: editing.symbolImage || '',
            manifesto: editing.manifesto || '',
          }
        : {}),
    }),
    [editing],
  );
  const [form, setForm] = useState(initial);
  const [pictureInfo, setPictureInfo] = useState(null);
  const [error, setError] = useState(null);
  const [saving, setSaving] = useState(false);
  const [imageError, setImageError] = useState('');
  const [discarding, setDiscarding] = useState(false);
  const [added, setAdded] = useState([]);
  const fileInput = useRef(null);
  const nameInput = useRef(null);

  // After a candidate is saved the form is empty again: back to the name.
  useEffect(() => {
    if (added.length) nameInput.current?.focus();
  }, [added.length]);

  const set = (key) => (event) => setForm({ ...form, [key]: event.target.value });

  const chooseElection = Boolean(elections) && !editing;
  const targetElection = chooseElection ? (elections || []).find((item) => item._id === electionId) : election;

  const name = form.name.trim();
  const duplicate =
    name &&
    (targetElection?.candidates || []).some(
      (existing) => existing._id !== candidate?._id && sameName(existing.name, name),
    );
  const canSave = Boolean(name && !duplicate && !imageError);
  const dirty = JSON.stringify(form) !== JSON.stringify(initial);
  const justAdded = !editing && added.length > 0 ? added[added.length - 1] : null;

  const requestClose = () => {
    if (saving) return;
    if (dirty) setDiscarding(true);
    else onClose();
  };

  const save = async (event) => {
    event?.preventDefault();
    if (!canSave || saving) return;
    setSaving(true);
    setError(null);
    const body = {
      name,
      party: form.party.trim(),
      symbol: form.symbol.trim(),
      // '' removes a picture that was set before.
      symbolImage: form.symbolImage,
      manifesto: form.manifesto.trim(),
    };

    try {
      if (profile) {
        const { candidate: saved } = await candidateApi.update(profile._id, body);
        onSaved(null, { profile: saved });
        return;
      }

      if (candidate) {
        const { election: saved } = await electionApi.updateCandidate(electionId, candidate._id, body);
        onSaved(saved);
        return;
      }

      // Adding: stay open with an empty form, admins usually enter several in a row.
      if (electionId) {
        const { election: saved } = await electionApi.addCandidate(electionId, body);
        onSaved(saved, { keepOpen: true });
      } else {
        const { candidate: saved } = await candidateApi.create(body);
        onSaved(null, { keepOpen: true, profile: saved });
      }
      setAdded((current) => [...current, body.name]);
      setForm(EMPTY);
      setPictureInfo(null);
      setImageError('');
      setSaving(false);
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
      const symbolImage = await fileToSymbolImage(file);
      setForm((current) => ({ ...current, symbolImage }));
      setPictureInfo({ name: file.name, size: fileSize(file.size) });
    } catch (err) {
      setImageError(err.message);
    }
  };

  const removeImage = () => {
    setForm((current) => ({ ...current, symbolImage: '' }));
    setPictureInfo(null);
    setImageError('');
  };

  return (
    <>
      <Drawer
        title={editing ? 'Edit candidate' : 'Add candidate'}
        subtitle={
          profile
            ? 'Not on any election yet'
            : candidate || !chooseElection
              ? targetElection?.title
              : 'Save a candidate, and optionally put them on an election right away.'
        }
        onClose={requestClose}
        footer={
          <div className="drawer-footer-row">
            <Button variant="secondary" size="lg" onClick={requestClose} disabled={saving}>
              {added.length ? 'Done' : 'Cancel'}
            </Button>
            <Button size="lg" type="submit" form="candidate-form" loading={saving} disabled={!canSave}>
              {editing ? 'Save changes' : added.length ? 'Add another' : 'Add candidate'}
            </Button>
          </div>
        }
      >
        <form id="candidate-form" className="stack" style={{ gap: 20 }} onSubmit={save}>
          <fieldset className="form-fieldset" disabled={saving}>
            <ErrorAlert error={error} />

            {justAdded && (
              <div className="alert alert-success" role="status">
                <Icon name="check_circle" />
                <span>
                  Candidate added: <strong>{justAdded}</strong>
                  {added.length > 1 ? ` (${added.length} in this session)` : ''}. Add the next one, or press Done.
                </span>
              </div>
            )}

            {chooseElection && (
              <Field
                label="Election (optional)"
                as="select"
                value={electionId}
                onChange={(e) => setElectionId(e.target.value)}
                hint={
                  electionId
                    ? 'Only elections that have not started voting are listed.'
                    : 'Saved to your candidate list. Add them to any election later with “Add existing candidates”.'
                }
              >
                <option value="">No election yet (save to candidate list)</option>
                {editable.map((item) => (
                  <option key={item._id} value={item._id}>
                    {item.title} ({item.phase})
                  </option>
                ))}
              </Field>
            )}

            <Field
              label="Full name"
              placeholder="Candidate’s full name"
              inputRef={nameInput}
              value={form.name}
              onChange={set('name')}
              maxLength={LIMITS.name}
              error={duplicate ? `“${name}” is already a candidate in this election.` : undefined}
              hint={`${form.name.length} / ${LIMITS.name}`}
              autoFocus
              required
            />

            <div className="grid-2">
              <Field
                label="Political party"
                placeholder="e.g. Ilm Party"
                value={form.party}
                onChange={set('party')}
                maxLength={LIMITS.party}
                hint="Leave blank for an independent candidate."
              />
              <Field
                label="Election symbol"
                placeholder="e.g. Book"
                value={form.symbol}
                onChange={set('symbol')}
                maxLength={LIMITS.symbol}
                hint="The name of the symbol, as voters know it."
              />
            </div>

            <div className="field">
              <span className="field-label">Symbol picture</span>
              <div className="avatar-preview">
                {form.symbolImage ? (
                  <img className="symbol-preview" src={form.symbolImage} alt="Chosen election symbol" />
                ) : (
                  <Avatar name={form.name || '?'} size={72} tone="secondary" />
                )}
                <div className="stack" style={{ gap: 8, minWidth: 0 }}>
                  {form.symbolImage ? (
                    <p>
                      <strong>{pictureInfo?.name || 'Current picture'}</strong>
                      <br />
                      {pictureInfo ? `${pictureInfo.size} · resized to fit 256 × 256` : 'Shown to voters on the ballot'}
                    </p>
                  ) : (
                    <p>No picture yet. Voters will see the candidate’s initials instead.</p>
                  )}
                  <div className="row" style={{ gap: 8 }}>
                    <Button type="button" variant="secondary" onClick={() => fileInput.current?.click()}>
                      {form.symbolImage ? 'Replace picture' : 'Upload picture'}
                    </Button>
                    {form.symbolImage && (
                      <Button type="button" variant="secondary" onClick={removeImage}>
                        Remove
                      </Button>
                    )}
                  </div>
                  <input
                    ref={fileInput}
                    type="file"
                    accept="image/png,image/jpeg,image/webp,image/svg+xml"
                    hidden
                    onChange={pickImage}
                  />
                </div>
              </div>
              {imageError ? (
                <span className="field-error">{imageError}</span>
              ) : (
                <span className="field-hint">
                  PNG, JPG, WebP or SVG, up to 5 MB. A square picture works best; a transparent background is kept.
                </span>
              )}
            </div>

            <Field
              label="Manifesto (optional)"
              as="textarea"
              rows={5}
              placeholder="A short summary voters will see"
              value={form.manifesto}
              onChange={set('manifesto')}
              maxLength={LIMITS.manifesto}
              hint={`${form.manifesto.length} / ${LIMITS.manifesto}`}
            />
          </fieldset>
        </form>
      </Drawer>

      {discarding && (
        <ConfirmModal
          title="Discard your changes?"
          message="What you entered for this candidate has not been saved."
          confirmLabel="Discard"
          variant="destructive"
          onClose={() => setDiscarding(false)}
          onConfirm={() => {
            setDiscarding(false);
            onClose();
          }}
        />
      )}
    </>
  );
}
