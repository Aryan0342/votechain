import { useEffect, useState } from 'react';
import { useOutletContext, useParams } from 'react-router-dom';
import { adminApi } from '../api/endpoints';
import {
  Avatar,
  Button,
  ConfirmModal,
  Drawer,
  ErrorAlert,
  Field,
  Icon,
  Loading,
  SectionLabel,
  StatusBadge,
} from '../components/ui';
import { formatDateTime } from '../utils/format';
import { FaceRegistered } from './VotersPage';

function isWebImage(url) {
  return /^https?:\/\//i.test(url || '');
}

function CnicImage({ label, url }) {
  return (
    <div className="doc-tile">
      <span className="doc-tile-label">{label}</span>
      {isWebImage(url) ? (
        <a href={url} target="_blank" rel="noreferrer" className="doc-frame">
          <img src={url} alt={`CNIC ${label.toLowerCase()}`} />
        </a>
      ) : (
        <div className="doc-frame doc-placeholder">
          <Icon name={url ? 'phonelink_lock' : 'image_not_supported'} />
          {url ? 'Not uploaded — kept on voter’s device' : 'No image submitted'}
        </div>
      )}
    </div>
  );
}

function History({ voter }) {
  const events = [{ icon: 'person_add', title: 'Account registered', at: voter.createdAt }];

  if (voter.verificationSubmittedAt) {
    events.push({ icon: 'upload_file', tone: 'warning', title: 'Verification submitted', at: voter.verificationSubmittedAt });
  }

  if (voter.reviewedAt) {
    const approved = voter.approvalStatus === 'approved';
    events.push({
      icon: approved ? 'verified' : 'block',
      tone: approved ? 'success' : 'error',
      title: approved ? 'Approved by admin' : 'Rejected by admin',
      at: voter.reviewedAt,
    });
  }

  return (
    <ol className="timeline">
      {events.map((event) => (
        <li key={event.title}>
          <span className={`icon tone-${event.tone || 'default'}`} aria-hidden="true">
            {event.icon}
          </span>
          <div>
            <strong>{event.title}</strong>
            <span>{formatDateTime(event.at)}</span>
          </div>
        </li>
      ))}
    </ol>
  );
}

export default function VoterDrawer() {
  const { id } = useParams();
  const { refresh, close } = useOutletContext();
  const [voter, setVoter] = useState(null);
  const [error, setError] = useState(null);
  const [actionError, setActionError] = useState(null);
  const [confirmApprove, setConfirmApprove] = useState(false);
  const [rejecting, setRejecting] = useState(false);
  const [reason, setReason] = useState('');
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    setVoter(null);
    setError(null);
    setActionError(null);
    setRejecting(false);
    setReason('');
    adminApi
      .getVoter(id)
      .then(({ voter: data }) => setVoter(data))
      .catch(setError);
  }, [id]);

  const applyUpdate = (updated) => {
    setVoter(updated);
    setRejecting(false);
    setReason('');
    refresh();
  };

  const reject = async () => {
    setBusy(true);
    setActionError(null);
    try {
      const { voter: updated } = await adminApi.rejectVoter(voter._id, reason.trim());
      applyUpdate(updated);
    } catch (err) {
      setActionError(err);
    } finally {
      setBusy(false);
    }
  };

  const awaitingReview = voter?.verificationStatus === 'pending';

  let footer = null;
  if (voter && awaitingReview && !rejecting) {
    footer = (
      <>
        <ErrorAlert error={actionError} />
        <div className="drawer-footer-row">
          <Button size="lg" icon="check" onClick={() => setConfirmApprove(true)}>
            Approve
          </Button>
          <Button size="lg" variant="danger-outline" icon="block" onClick={() => setRejecting(true)}>
            Reject
          </Button>
        </div>
      </>
    );
  } else if (voter && awaitingReview && rejecting) {
    footer = (
      <div className="reject-box">
        <ErrorAlert error={actionError} />
        <Field
          label="Reason for rejection (shown to the voter)"
          as="textarea"
          rows={3}
          maxLength={500}
          placeholder="e.g. CNIC photo is blurry or details do not match"
          value={reason}
          onChange={(e) => setReason(e.target.value)}
          autoFocus
        />
        <div className="drawer-footer-row">
          <Button variant="secondary" onClick={() => setRejecting(false)}>
            Cancel
          </Button>
          <Button variant="destructive" icon="block" loading={busy} disabled={!reason.trim()} onClick={reject}>
            Confirm reject
          </Button>
        </div>
      </div>
    );
  } else if (voter) {
    footer = (
      <div className="notice-row">
        <Icon name="info" />
        {voter.verificationStatus === 'not_started'
          ? 'This voter has not submitted identity verification yet.'
          : 'Review actions are only available while verification is pending.'}
      </div>
    );
  }

  return (
    <>
    <Drawer
      label="Voter details"
      title={voter ? voter.fullName : 'Voter'}
      subtitle={voter && <span className="mono text-success">ID: {voter._id.slice(-8).toUpperCase()}</span>}
      leading={voter && <Avatar name={voter.fullName} size={48} tone="primary" />}
      onClose={close}
      footer={footer}
    >
      <ErrorAlert error={error} />
      {!voter && !error && <Loading />}

      {voter && (
        <>
          <div className="row" style={{ gap: 8 }}>
            <StatusBadge
              status={voter.verificationStatus}
              label={voter.verificationStatus === 'pending' ? 'Pending review' : undefined}
            />
            <StatusBadge status={voter.approvalStatus} label={`Approval: ${voter.approvalStatus}`} />
          </div>

          {voter.rejectionReason && (
            <div className="alert alert-error">
              <Icon name="report" />
              <span>
                <strong>Rejection reason:</strong> {voter.rejectionReason}
              </span>
            </div>
          )}

          <section>
            <SectionLabel icon="badge">Identity Documents</SectionLabel>
            <div className="doc-grid">
              <CnicImage label="CNIC Front" url={voter.cnicFrontImageUrl} />
              <CnicImage label="CNIC Back" url={voter.cnicBackImageUrl} />
            </div>
          </section>

          <section>
            <SectionLabel icon="description">Submitted Information</SectionLabel>
            <dl className="info-panel info-grid">
              <div>
                <dt>Full name</dt>
                <dd>{voter.fullName}</dd>
              </div>
              <div>
                <dt>CNIC number</dt>
                <dd className="mono">{voter.cnic || '—'}</dd>
              </div>
              <div className="wide">
                <dt>Email</dt>
                <dd>{voter.email}</dd>
              </div>
              <div>
                <dt>Phone</dt>
                <dd>{voter.phoneNumber || '—'}</dd>
              </div>
              <div>
                <dt>Registered</dt>
                <dd>{formatDateTime(voter.createdAt)}</dd>
              </div>
            </dl>
          </section>

          <section>
            <SectionLabel icon="fingerprint">Biometric Verification</SectionLabel>
            <dl className="info-panel info-grid">
              <div>
                <dt>Face</dt>
                <dd>
                  <FaceRegistered value={voter.faceRegistered} />
                </dd>
              </div>
              <div>
                <dt>Submitted</dt>
                <dd>{formatDateTime(voter.verificationSubmittedAt)}</dd>
              </div>
            </dl>
          </section>

          <section>
            <SectionLabel icon="history">Verification History</SectionLabel>
            <History voter={voter} />
          </section>
        </>
      )}
    </Drawer>

      {confirmApprove && voter && (
        <ConfirmModal
          title="Approve this voter?"
          message={`${voter.fullName}${voter.cnic ? ` (${voter.cnic})` : ''} will be marked as verified and can vote in published elections.`}
          confirmLabel="Approve"
          onClose={() => setConfirmApprove(false)}
          onConfirm={async () => {
            const { voter: updated } = await adminApi.approveVoter(voter._id);
            setConfirmApprove(false);
            applyUpdate(updated);
          }}
        />
      )}
    </>
  );
}
