import { useCallback, useEffect, useState } from 'react';
import { complaintApi } from '../api/endpoints';
import { Button, Card, EmptyState, ErrorAlert, Field, FilterChips, Loading, Modal, PageHeader, StatusBadge } from '../components/ui';
import { formatDateTime } from '../utils/format';

const CATEGORIES = {
  result_count: 'Result count looks wrong',
  ineligible_voter: 'Someone ineligible voted',
  voters_blocked: 'Voters were blocked',
  votes_missing: 'Votes are missing',
  other: 'Something else',
};
const STATUS_LABEL = { open: 'Open', under_review: 'Under review', resolved: 'Resolved', rejected: 'Rejected' };
const BADGE = { open: 'pending', under_review: 'upcoming', resolved: 'approved', rejected: 'rejected' };

function ComplaintModal({ complaint, onClose, onSaved }) {
  const [status, setStatus] = useState(complaint.status === 'open' ? 'under_review' : complaint.status);
  const [response, setResponse] = useState(complaint.response || '');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState(null);
  const closing = status === 'resolved' || status === 'rejected';

  const save = async () => {
    setBusy(true);
    setError(null);
    try {
      await complaintApi.respond(complaint.id || complaint._id, { status, response });
      onSaved();
    } catch (err) {
      setError(err);
    } finally {
      setBusy(false);
    }
  };

  return (
    <Modal
      title={complaint.subject}
      onClose={onClose}
      actions={
        <>
          <Button variant="secondary" onClick={onClose}>Cancel</Button>
          <Button onClick={save} disabled={busy}>{busy ? 'Saving…' : closing ? 'Send answer and close' : 'Save'}</Button>
        </>
      }
    >
      <p className="text-secondary">
        {complaint.candidateName} · {CATEGORIES[complaint.category]} · {formatDateTime(complaint.createdAt)}
        {complaint.electionTitle ? ` · ${complaint.electionTitle}` : ''}
      </p>
      <p style={{ whiteSpace: 'pre-wrap', margin: '12px 0' }}>{complaint.description}</p>
      {complaint.response && complaint.respondedBy === 'System' && (
        <div className="alert alert-info" style={{ marginBottom: 12 }}>
          <span><strong>Automatic answer:</strong> {complaint.response}</span>
        </div>
      )}
      {complaint.reopened && <p className="text-secondary">The candidate was not satisfied and asked for a manual review.</p>}
      <ErrorAlert error={error} />
      <div className="stack" style={{ gap: 12 }}>
        <Field label="Status" as="select" value={status} onChange={(e) => setStatus(e.target.value)}>
          <option value="under_review">Under review</option>
          <option value="resolved">Resolved</option>
          <option value="rejected">Rejected</option>
        </Field>
        <Field
          label="Answer to the candidate"
          as="textarea"
          rows={5}
          value={response}
          onChange={(e) => setResponse(e.target.value)}
          hint={closing && complaint.electionTitle ? 'Closing runs an audit of the election and attaches its result to your answer. Write in simple words.' : 'Write in simple words, the candidate sees this in the app.'}
        />
      </div>
    </Modal>
  );
}

export default function ComplaintsPage() {
  const [filter, setFilter] = useState('');
  const [data, setData] = useState(null);
  const [error, setError] = useState(null);
  const [selected, setSelected] = useState(null);

  const load = useCallback(async () => {
    try {
      setData(await complaintApi.list({ status: filter }));
      setError(null);
    } catch (err) {
      setError(err);
    }
  }, [filter]);

  useEffect(() => { load(); }, [load]);

  const counts = data?.counts || {};
  const total = Object.values(counts).reduce((a, b) => a + b, 0);

  return (
    <>
      <PageHeader title="Candidate concerns" subtitle="Concerns raised by candidates from their app. Answer in simple words." />
      <ErrorAlert error={error} />
      <FilterChips
        label="Status"
        value={filter}
        onChange={setFilter}
        options={[
          { value: '', label: 'All', count: total },
          { value: 'open', label: 'Open', count: counts.open },
          { value: 'under_review', label: 'Under review', count: counts.under_review },
          { value: 'resolved', label: 'Resolved', count: counts.resolved },
          { value: 'rejected', label: 'Rejected', count: counts.rejected },
          { value: 'escalated', label: 'Needs attention', count: counts.escalated },
        ]}
      />
      <div style={{ marginTop: 16 }}>
        {!data ? (
          <Loading />
        ) : data.items.length === 0 ? (
          <EmptyState icon="support_agent" title="No concerns here">Concerns raised by candidates will appear in this list.</EmptyState>
        ) : (
          <Card flush>
            <div className="stack" style={{ gap: 0 }}>
              {data.items.map((item) => (
                <button key={item._id || item.id} type="button" className="list-row" style={{ textAlign: 'left', padding: 16, borderBottom: '1px solid var(--outline-variant, #e5e7eb)', background: 'none', border: 0, cursor: 'pointer' }} onClick={() => setSelected(item)}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', gap: 12 }}>
                    <strong>{item.subject}</strong>
                    <span style={{ display: 'flex', gap: 6 }}>
                      {item.escalated && <StatusBadge status="rejected" label="Needs attention" />}
                      {item.autoResolved && <StatusBadge status="verified" label="Auto-checked" />}
                      <StatusBadge status={BADGE[item.status]} label={STATUS_LABEL[item.status]} />
                    </span>
                  </div>
                  <div className="text-secondary" style={{ fontSize: 13 }}>
                    {item.candidateName} · {CATEGORIES[item.category]} · {formatDateTime(item.createdAt)}
                    {item.electionTitle ? ` · ${item.electionTitle}` : ''}
                  </div>
                </button>
              ))}
            </div>
          </Card>
        )}
      </div>
      {selected && (
        <ComplaintModal
          complaint={selected}
          onClose={() => setSelected(null)}
          onSaved={() => { setSelected(null); load(); }}
        />
      )}
    </>
  );
}
