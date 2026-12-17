import { useEffect, useState } from 'react';
import { useOutletContext, useParams } from 'react-router-dom';
import { adminApi } from '../api/endpoints';
import {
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
import { FaceRegistered, VoterAvatar } from './VotersPage';

/** What the server's face comparison found, in plain words. */
function faceMatchText({ status, score, attempts }) {
  const similarity = score === undefined ? '' : ` (similarity ${score.toFixed(2)}; 0.40 or more is a match)`;
  switch (status) {
    case 'match':
      return `Same person${similarity}`;
    case 'mismatch':
      return `Different person${similarity}, ${attempts} ${attempts === 1 ? 'selfie' : 'selfies'} tried`;
    case 'unclear':
      return score === undefined
        ? 'No clear face in one of the photos. Please compare them yourself.'
        : `Not sure${similarity}. Please compare the photos yourself.`;
    case 'no_portrait':
      return 'Not compared: there is no photo on the voter list.';
    default:
      return 'The automatic check could not run. Please compare the photos yourself.';
  }
}

/**
 * Identity image loaded with the admin's token (the API never exposes public
 * URLs for CNIC images). Click to view full size.
 */
function DocumentImage({ voterId, document, label, available, portrait = false }) {
  const [src, setSrc] = useState(null);
  const [error, setError] = useState(null);
  const [zoomed, setZoomed] = useState(false);

  useEffect(() => {
    if (!available) return undefined;

    let objectUrl = null;
    let cancelled = false;
    setSrc(null);
    setError(null);

    (document === 'registryPortrait' ? adminApi.registryPortrait(voterId) : adminApi.voterDocument(voterId, document))
      .then((blob) => {
        if (cancelled) return;
        objectUrl = URL.createObjectURL(blob);
        setSrc(objectUrl);
      })
      .catch((err) => !cancelled && setError(err));

    return () => {
      cancelled = true;
      if (objectUrl) URL.revokeObjectURL(objectUrl);
    };
  }, [voterId, document, available]);

  const frameClass = `doc-frame${portrait ? ' doc-frame-portrait' : ''}`;
  let body;

  if (!available) {
    body = (
      <div className={`${frameClass} doc-placeholder`}>
        <Icon name="image_not_supported" />
        Not uploaded
      </div>
    );
  } else if (error) {
    body = (
      <div className={`${frameClass} doc-placeholder`}>
        <Icon name="broken_image" />
        Could not load image
      </div>
    );
  } else if (!src) {
    body = (
      <div className={`${frameClass} doc-placeholder`}>
        <span className="spinner" />
      </div>
    );
  } else {
    body = (
      <button type="button" className={`${frameClass} doc-button`} onClick={() => setZoomed(true)} aria-label={`View ${label} full size`}>
        <img src={src} alt={label} />
      </button>
    );
  }

  return (
    <div className="doc-tile">
      <span className="doc-tile-label">{label}</span>
      {body}
      {zoomed && src && (
        <div className="lightbox" role="dialog" aria-modal="true" aria-label={label} onClick={() => setZoomed(false)}>
          <img src={src} alt={label} />
          <Button variant="secondary" icon="close" onClick={() => setZoomed(false)}>
            Close
          </Button>
        </div>
      )}
    </div>
  );
}

/** The review state a voter is in right now, in the words of the status list. */
function currentStatus(voter) {
  if (voter.verificationStatus === 'verified') return 'approved';
  if (voter.verificationStatus === 'rejected') return 'rejected';
  if (voter.verificationStatus === 'pending') return 'pending';
  return 'not_started';
}

const STATUS_CHOICES = [
  { value: 'approved', label: 'Approved (verified)', help: 'The voter is verified and can vote in published elections.' },
  { value: 'rejected', label: 'Rejected', help: 'The voter cannot vote; they may submit their documents again.' },
  { value: 'pending', label: 'Pending review', help: 'Puts the voter back in the review queue.' },
  { value: 'not_started', label: 'Not submitted (reset)', help: 'Clears the review so the voter can start verification again.' },
];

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
  const [editing, setEditing] = useState(false);
  const [newStatus, setNewStatus] = useState('approved');
  const [statusReason, setStatusReason] = useState('');
  const [confirmStatus, setConfirmStatus] = useState(false);
  const [confirmDelete, setConfirmDelete] = useState(false);

  useEffect(() => {
    setVoter(null);
    setError(null);
    setActionError(null);
    setRejecting(false);
    setReason('');
    setEditing(false);
    adminApi
      .getVoter(id)
      .then(({ voter: data }) => setVoter(data))
      .catch(setError);
  }, [id]);

  const applyUpdate = (updated) => {
    // Updates carry the account only, not what was loaded along with it.
    setVoter(({ documents, registryHasPortrait, faceMatch }) => ({
      documents,
      registryHasPortrait,
      faceMatch,
      ...updated,
    }));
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

  const openEdit = (current) => {
    const first = STATUS_CHOICES.find((choice) => choice.value !== currentStatus(current));
    setNewStatus(first.value);
    setStatusReason('');
    setActionError(null);
    setEditing(true);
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
  } else if (voter && editing) {
    footer = (
      <div className="reject-box">
        <ErrorAlert error={actionError} />
        <Field
          label="New verification status"
          as="select"
          value={newStatus}
          onChange={(e) => setNewStatus(e.target.value)}
        >
          {STATUS_CHOICES.filter((choice) => choice.value !== currentStatus(voter)).map((choice) => (
            <option key={choice.value} value={choice.value}>
              {choice.label}
            </option>
          ))}
        </Field>
        <p className="text-secondary">{STATUS_CHOICES.find((c) => c.value === newStatus)?.help}</p>
        {newStatus === 'rejected' && (
          <Field
            label="Reason for rejection (shown to the voter)"
            as="textarea"
            rows={3}
            maxLength={500}
            value={statusReason}
            onChange={(e) => setStatusReason(e.target.value)}
          />
        )}
        <div className="drawer-footer-row">
          <Button variant="secondary" onClick={() => setEditing(false)}>
            Cancel
          </Button>
          <Button
            disabled={newStatus === 'rejected' && !statusReason.trim()}
            onClick={() => setConfirmStatus(true)}
          >
            Review change
          </Button>
        </div>
      </div>
    );
  } else if (voter && voter.verificationStatus === 'verified' && !editing) {
    footer = (
      <>
        <ErrorAlert error={actionError} />
        <div className="notice-row">
          <Icon name="verified" />
          Approved. If the photos do not match, you can reject this voter.
        </div>
        <div className="drawer-footer-row">
          <Button size="lg" variant="danger-outline" icon="block" onClick={() => openEdit(voter)}>
            Reject
          </Button>
        </div>
      </>
    );
  } else if (voter) {
    footer = (
      <>
        <ErrorAlert error={actionError} />
        <div className="notice-row">
          <Icon name="info" />
          {voter.verificationStatus === 'not_started'
            ? 'This voter has not submitted identity verification yet.'
            : 'Quick review actions are only available while verification is pending.'}
        </div>
        <div className="drawer-footer-row">
          <Button variant="secondary" icon="edit" onClick={() => openEdit(voter)}>
            Change status
          </Button>
          <Button variant="danger-outline" icon="delete" onClick={() => setConfirmDelete(true)}>
            Delete voter
          </Button>
        </div>
      </>
    );
  }

  return (
    <>
    <Drawer
      label="Voter details"
      title={voter ? voter.fullName : 'Voter'}
      subtitle={voter && <span className="mono text-success">ID: {voter._id.slice(-8).toUpperCase()}</span>}
      leading={voter && <VoterAvatar voter={voter} size={48} tone="primary" />}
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
              <DocumentImage voterId={voter._id} document="cnicFront" label="CNIC Front" available={Boolean(voter.documents?.cnicFront)} />
              <DocumentImage voterId={voter._id} document="cnicBack" label="CNIC Back" available={Boolean(voter.documents?.cnicBack)} />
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
            <div className="doc-grid">
              <DocumentImage voterId={voter._id} document="registryPortrait" label="Voter list photo" available={Boolean(voter.registryHasPortrait)} portrait />
              <DocumentImage voterId={voter._id} document="selfie" label="Live selfie" available={Boolean(voter.documents?.selfie)} portrait />
            </div>
            <p className="text-secondary selfie-note" style={{ marginTop: 8 }}>
              {voter.registryHasPortrait
                ? 'Compare the voter list photo (left) and the live selfie (right) with the photo on the CNIC shown above. All three should be the same person.'
                : 'There is no photo on the voter list for this person. Compare the live selfie (right) with the photo on the CNIC shown above before approving.'}
            </p>
            <dl className="info-panel info-grid">
              <div>
                <dt>Face</dt>
                <dd>
                  <FaceRegistered value={voter.faceRegistered} />
                </dd>
              </div>
              {voter.faceMatch && (
                <div className="wide">
                  <dt>Selfie compared with the voter list photo</dt>
                  <dd className={voter.faceMatch.status === 'match' ? 'text-success' : undefined}>
                    {faceMatchText(voter.faceMatch)}
                  </dd>
                </div>
              )}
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

      {confirmStatus && voter && (
        <ConfirmModal
          title="Change verification status?"
          message={`${voter.fullName} will be set to “${STATUS_CHOICES.find((c) => c.value === newStatus)?.label}”.`}
          confirmLabel="Change status"
          variant={newStatus === 'rejected' ? 'destructive' : 'primary'}
          onClose={() => setConfirmStatus(false)}
          onConfirm={async () => {
            const { voter: updated } = await adminApi.setVoterStatus(
              voter._id,
              newStatus,
              newStatus === 'rejected' ? statusReason.trim() : undefined,
            );
            setConfirmStatus(false);
            setEditing(false);
            applyUpdate(updated);
          }}
        />
      )}

      {confirmDelete && voter && (
        <ConfirmModal
          title="Delete this voter?"
          message={`${voter.fullName} (${voter.email}) and their uploaded documents will be permanently deleted. A voter who has already voted cannot be deleted.`}
          confirmLabel="Delete voter"
          variant="destructive"
          onClose={() => setConfirmDelete(false)}
          onConfirm={async () => {
            await adminApi.deleteVoter(voter._id);
            setConfirmDelete(false);
            refresh();
            close();
          }}
        />
      )}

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
