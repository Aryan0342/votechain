import { useState } from 'react';
import { complaintApi } from '../api/endpoints';
import { saveBlob } from '../utils/download';
import { formatDateTime } from '../utils/format';
import { Button, Card, ErrorAlert, Icon } from './ui';

const VERDICTS = {
  verified: { tone: 'success', icon: 'verified', label: 'Verified' },
  review: { tone: 'warning', icon: 'info', label: 'Verified with notes' },
  discrepancy: { tone: 'error', icon: 'gpp_bad', label: 'Discrepancy found' },
};
const LEVEL_ICON = { ok: 'check_circle', warn: 'info', fail: 'cancel' };

/** Runs the independent audit of an election and offers the PDF / CSV downloads. */
export default function AuditCard({ electionId, title }) {
  const [report, setReport] = useState(null);
  const [busy, setBusy] = useState(null);
  const [error, setError] = useState(null);

  const run = async () => {
    setBusy('run');
    setError(null);
    try {
      setReport((await complaintApi.audit(electionId)).report);
    } catch (err) {
      setError(err);
    } finally {
      setBusy(null);
    }
  };

  const download = async (extension) => {
    setBusy(extension);
    setError(null);
    try {
      saveBlob(await complaintApi.auditFile(electionId, extension), `audit-${title.replace(/[^a-z0-9]+/gi, '-').toLowerCase()}.${extension}`);
    } catch (err) {
      setError(err);
    } finally {
      setBusy(null);
    }
  };

  const verdict = report && (VERDICTS[report.verdict] || VERDICTS.review);

  return (
    <Card
      title="Audit and verification"
      subtitle="Re-checks every vote, the hash chain and the blockchain. Share the PDF with candidates."
      actions={
        <div className="row" style={{ gap: 8 }}>
          <Button variant="secondary" icon="fact_check" onClick={run} disabled={busy !== null}>
            {busy === 'run' ? 'Checking…' : report ? 'Run again' : 'Run audit'}
          </Button>
          <Button variant="secondary" icon="picture_as_pdf" onClick={() => download('pdf')} disabled={busy !== null}>
            PDF report
          </Button>
          <Button variant="secondary" icon="table_view" onClick={() => download('csv')} disabled={busy !== null}>
            Vote list (CSV)
          </Button>
        </div>
      }
    >
      <ErrorAlert error={error} />
      {!report && !error && <p className="text-secondary">Press “Run audit” to check this election now.</p>}
      {report && (
        <div className="stack" style={{ gap: 12 }}>
          <div className={`alert alert-${verdict.tone}`} style={{ display: 'flex', gap: 10, alignItems: 'center' }}>
            <Icon name={verdict.icon} filled />
            <div>
              <strong>{verdict.label}</strong>
              <div>{report.summary}</div>
            </div>
          </div>
          <ul className="stack" style={{ gap: 6, listStyle: 'none', padding: 0, margin: 0 }}>
            {report.findings.map((finding) => (
              <li key={finding.title} style={{ display: 'flex', gap: 8 }}>
                <Icon name={LEVEL_ICON[finding.level]} filled />
                <span>
                  <strong>{finding.title}.</strong> <span className="text-secondary">{finding.detail}</span>
                </span>
              </li>
            ))}
          </ul>
          <p className="text-secondary" style={{ fontSize: 12 }}>
            Checked {formatDateTime(report.generatedAt)} · fingerprint <span className="mono">{report.reportHash.slice(0, 16)}…</span>
          </p>
        </div>
      )}
    </Card>
  );
}
