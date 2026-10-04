import { useEffect, useMemo, useState } from 'react';
import { candidateApi, electionApi } from '../api/endpoints';
import { Avatar, Button, EmptyState, ErrorAlert, Loading, Modal, SearchField } from './ui';

const keyOf = (candidate) =>
  [candidate.name, candidate.party, candidate.symbol].map((part) => (part || '').trim().toLowerCase()).join('|');

/**
 * Pick candidates from other elections and add them to this one in one go.
 * Candidates are stored inside each election, so "existing" means copied
 * from an election that already has them (same name, party, symbol, manifesto).
 * @param {{ election: object, onClose: () => void, onSaved: (election: object) => void }} props
 */
export default function ExistingCandidatesModal({ election, onClose, onSaved }) {
  const [elections, setElections] = useState(null);
  const [profiles, setProfiles] = useState([]);
  const [selected, setSelected] = useState(() => new Set());
  const [search, setSearch] = useState('');
  const [error, setError] = useState(null);
  const [saving, setSaving] = useState(false);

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

  // One row per distinct candidate, skipping those already in this election.
  const candidates = useMemo(() => {
    const already = new Set(election.candidates.map(keyOf));
    const byKey = new Map();

    (elections || [])
      .filter((item) => item._id !== election._id)
      .forEach((item) => {
        item.candidates.forEach((candidate) => {
          const key = keyOf(candidate);
          if (already.has(key)) return;

          const entry = byKey.get(key) || { key, candidate, elections: [] };
          entry.elections.push(item.title);
          byKey.set(key, entry);
        });
      });

    // Candidates saved on their own, not necessarily on any election.
    profiles.forEach((candidate) => {
      const key = keyOf(candidate);
      if (already.has(key) || byKey.has(key)) return;
      byKey.set(key, { key, candidate, elections: [] });
    });

    return [...byKey.values()].sort((a, b) => a.candidate.name.localeCompare(b.candidate.name));
  }, [elections, profiles, election]);

  const term = search.trim().toLowerCase();
  const visible = candidates.filter(
    ({ candidate }) =>
      !term ||
      candidate.name.toLowerCase().includes(term) ||
      (candidate.party || '').toLowerCase().includes(term) ||
      (candidate.symbol || '').toLowerCase().includes(term),
  );

  const toggle = (key) =>
    setSelected((current) => {
      const next = new Set(current);
      if (next.has(key)) next.delete(key);
      else next.add(key);
      return next;
    });

  const add = async () => {
    setSaving(true);
    setError(null);
    let latest = null;

    try {
      for (const entry of candidates.filter((item) => selected.has(item.key))) {
        const { name, party, symbol, symbolImage, manifesto } = entry.candidate;
        const { election: saved } = await electionApi.addCandidate(election._id, {
          name,
          party: party || '',
          symbol: symbol || '',
          symbolImage: symbolImage || '',
          manifesto: manifesto || '',
        });
        latest = saved;
      }
      if (latest) onSaved(latest);
      else onClose();
    } catch (err) {
      setError(err);
      // Keep what was already added visible even if a later one failed.
      if (latest) onSaved(latest);
      setSaving(false);
    }
  };

  return (
    <Modal
      title="Add existing candidates"
      onClose={onClose}
      actions={
        <>
          <Button variant="secondary" onClick={onClose}>
            Cancel
          </Button>
          <Button icon="person_add" loading={saving} disabled={selected.size === 0} onClick={add}>
            {selected.size ? `Add ${selected.size} candidate${selected.size === 1 ? '' : 's'}` : 'Add candidates'}
          </Button>
        </>
      }
    >
      <div className="stack">
        <ErrorAlert error={error} />
        <p className="text-secondary">
          Choose from your candidate list and your other elections. They are copied into “{election.title}”.
        </p>

        {!elections && !error && <Loading />}

        {elections && candidates.length === 0 && (
          <EmptyState icon="group" title="No other candidates to add">
            Candidates you save, and those in your other elections, appear here.
          </EmptyState>
        )}

        {candidates.length > 0 && (
          <>
            <SearchField
              placeholder="Search by name, party or symbol…"
              value={search}
              onChange={(event) => setSearch(event.target.value)}
            />
            <div className="candidate-list" style={{ maxHeight: 340, overflowY: 'auto' }}>
              {visible.map(({ key, candidate, elections: usedIn }) => (
                <label className="candidate" key={key} style={{ cursor: 'pointer' }}>
                  <input
                    type="checkbox"
                    checked={selected.has(key)}
                    onChange={() => toggle(key)}
                    style={{ width: 18, height: 18, accentColor: 'var(--color-primary-light)' }}
                    aria-label={`Select ${candidate.name}`}
                  />
                  <Avatar name={candidate.name} size={40} image={candidate.symbolImage} />
                  <div className="candidate-body">
                    <strong>{candidate.name}</strong>
                    <p>
                      {[candidate.party || 'Independent', candidate.symbol && `Symbol: ${candidate.symbol}`]
                        .filter(Boolean)
                        .join(' · ')}
                    </p>
                    <p className="cell-sub">
                      {usedIn.length === 0
                        ? 'Saved in your candidate list'
                        : `In ${usedIn.length} election${usedIn.length === 1 ? '' : 's'}: ${usedIn.slice(0, 2).join(', ')}${usedIn.length > 2 ? '…' : ''}`}
                    </p>
                  </div>
                </label>
              ))}
              {visible.length === 0 && <EmptyState icon="search_off" title="No matches" />}
            </div>
          </>
        )}
      </div>
    </Modal>
  );
}
