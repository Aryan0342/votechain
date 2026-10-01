import { useEffect, useState } from 'react';
import { useParams } from 'react-router-dom';
import { adminApi } from '../api/endpoints';
import {
  Button,
  Card,
  ErrorAlert,
  Field,
  Loading,
  Modal,
  PageHeader,
  StatusBadge,
} from '../components/ui';
import { formatDateTime } from '../utils/format';

function isWebImage(url) {
  return /^https?:\/\//i.test(url || '');
}

function CnicImage({ label, url }) {
  return (
    <div className="stack" style={{ gap: 8 }}>
      <span className="field-label">{label}</span>
      {isWebImage(url) ? (
        <a href={url} target="_blank" rel="noreferrer">
          <img
            src={url}
            alt={label}
            style={{ width: '100%', borderRadius: 12, border: '1px solid var(--color-border)' }}
          />
        </a>
      ) : (
        <div className="alert alert-info">
          {url ? 'Image is stored on the voter’s device only and was not uploaded.' : 'No image submitted.'}
        </div>
      )}
    </div>
  );
}

export default function VoterDetailPage() {
  const { id } = useParams();
  const [voter, setVoter] = useState(null);
  const [error, setError] = useState(null);
  const [actionError, setActionError] = useState(null);
  const [busy, setBusy] = useState('');
  const [confirmApprove, setConfirmApprove] = useState(false);
  const [rejecting, setRejecting] = useState(false);
  const [reason, setReason] = useState('');

  useEffect(() => {
    adminApi
      .getVoter(id)
      .then(({ voter: data }) => setVoter(data))
      .catch(setError);
  }, [id]);

  const runAction = async (kind, action) => {
    setBusy(kind);
    setActionError(null);
    try {
      const { voter: updated } = await action();
      setVoter(updated);
      setConfirmApprove(false);
      setRejecting(false);
      setReason('');
    } catch (err) {
      setActionError(err);
    } finally {
      setBusy('');
    }
  };

  if (error) return <ErrorAlert error={error} />;
  if (!voter) return <Loading />;

  const awaitingReview = voter.verificationStatus === 'pending';

  return (
    <>
      <PageHeader
        title={voter.fullName}
        subtitle={voter.email}
        back={{ to: '/voters', label: 'Voters' }}
        actions={
          awaitingReview && (
            <div className="row">
              <Button variant="secondary" icon="block" onClick={() => setRejecting(true)}>
                Reject
              </Button>
              <Button icon="verified" onClick={() => setConfirmApprove(true)}>
                Approve voter
              </Button>
            </div>
          )
        }
      />

      <ErrorAlert error={actionError} />

      <div className="grid-2" style={{ alignItems: 'start' }}>
        <Card title="Account">
          <dl className="detail-list">
            <dt>Full name</dt>
            <dd>{voter.fullName}</dd>
            <dt>Email</dt>
            <dd>{voter.email}</dd>
            <dt>Phone</dt>
            <dd>{voter.phoneNumber}</dd>
            <dt>Registered</dt>
            <dd>{formatDateTime(voter.createdAt)}</dd>
          </dl>
        </Card>

        <Card title="Verification">
          <dl className="detail-list">
            <dt>CNIC</dt>
            <dd className="mono">{voter.cnic || '—'}</dd>
            <dt>Verification</dt>
            <dd>
              <StatusBadge status={voter.verificationStatus} />
            </dd>
            <dt>Approval</dt>
            <dd>
              <StatusBadge status={voter.approvalStatus} />
            </dd>
            <dt>Face registered</dt>
            <dd>{voter.faceRegistered ? 'Yes' : 'No'}</dd>
            <dt>Submitted</dt>
            <dd>{formatDateTime(voter.verificationSubmittedAt)}</dd>
            {voter.reviewedAt && (
              <>
                <dt>Reviewed</dt>
                <dd>{formatDateTime(voter.reviewedAt)}</dd>
              </>
            )}
            {voter.rejectionReason && (
              <>
                <dt>Rejection reason</dt>
                <dd className="text-error">{voter.rejectionReason}</dd>
              </>
            )}
          </dl>
        </Card>
      </div>

      {voter.verificationStatus !== 'not_started' && (
        <Card title="CNIC images">
          <div className="grid-2">
            <CnicImage label="Front" url={voter.cnicFrontImageUrl} />
            <CnicImage label="Back" url={voter.cnicBackImageUrl} />
          </div>
        </Card>
      )}

      {confirmApprove && (
        <Modal
          title="Approve this voter?"
          onClose={() => setConfirmApprove(false)}
          actions={
            <>
              <Button variant="secondary" onClick={() => setConfirmApprove(false)}>
                Cancel
              </Button>
              <Button loading={busy === 'approve'} onClick={() => runAction('approve', () => adminApi.approveVoter(voter._id))}>
                Approve
              </Button>
            </>
          }
        >
          <p className="text-secondary" style={{ margin: 0 }}>
            {voter.fullName} ({voter.cnic}) will be marked as verified and can access the voter dashboard.
          </p>
        </Modal>
      )}

      {rejecting && (
        <Modal
          title="Reject verification"
          onClose={() => setRejecting(false)}
          actions={
            <>
              <Button variant="secondary" onClick={() => setRejecting(false)}>
                Cancel
              </Button>
              <Button
                variant="destructive"
                loading={busy === 'reject'}
                disabled={!reason.trim()}
                onClick={() => runAction('reject', () => adminApi.rejectVoter(voter._id, reason.trim()))}
              >
                Reject
              </Button>
            </>
          }
        >
          <p className="text-secondary" style={{ margin: 0 }}>
            The voter will see that verification failed and can submit again.
          </p>
          <Field
            label="Reason"
            multiline
            maxLength={500}
            placeholder="e.g. CNIC photo is blurry or details do not match"
            value={reason}
            onChange={(e) => setReason(e.target.value)}
            autoFocus
          />
        </Modal>
      )}
    </>
  );
}
