import { useState } from 'react';
import { candidateApi } from '../api/endpoints';
import { Button, ErrorAlert, Field, Modal } from './ui';

/** A readable temporary password, e.g. "Vote-4821-kXq". */
function suggestPassword() {
  const letters = 'abcdefghjkmnpqrstuvwxyz';
  const pick = () => letters[Math.floor(Math.random() * letters.length)];
  const digits = String(Math.floor(1000 + Math.random() * 9000));
  return `Vote-${digits}-${pick()}${pick().toUpperCase()}${pick()}`;
}

/**
 * Gives a candidate a login to the VoteChain app, or sets a new password on the
 * existing one. The admin tells the candidate the email and password.
 */
export default function CandidateLoginModal({ profile, onClose, onSaved }) {
  const existing = profile.account;
  const [email, setEmail] = useState(existing?.email || '');
  const [password, setPassword] = useState(suggestPassword);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState(null);
  const [done, setDone] = useState(null);

  const save = async (event) => {
    event?.preventDefault();
    setBusy(true);
    setError(null);
    try {
      const { account } = await candidateApi.saveAccount(profile._id, { email, password });
      setDone({ email: account.email, password });
      onSaved({ email: account.email });
    } catch (err) {
      setError(err);
    } finally {
      setBusy(false);
    }
  };

  if (done) {
    return (
      <Modal title="Login ready" onClose={onClose} actions={<Button onClick={onClose}>Done</Button>}>
        <p className="text-secondary">
          Give these to {profile.name}. The password is not shown again, but you can set a new one any time.
        </p>
        <div className="stack" style={{ gap: 8, marginTop: 12 }}>
          <div>
            <span className="field-label">Email</span>
            <div className="mono">{done.email}</div>
          </div>
          <div>
            <span className="field-label">Password</span>
            <div className="mono">{done.password}</div>
          </div>
        </div>
      </Modal>
    );
  }

  return (
    <Modal
      title={existing ? `Reset login for ${profile.name}` : `Create login for ${profile.name}`}
      onClose={onClose}
      actions={
        <>
          <Button variant="secondary" onClick={onClose}>
            Cancel
          </Button>
          <Button loading={busy} disabled={!email || password.length < 8} onClick={save}>
            {existing ? 'Save new password' : 'Create login'}
          </Button>
        </>
      }
    >
      <form className="stack" style={{ gap: 16 }} onSubmit={save}>
        <ErrorAlert error={error} />
        <p className="text-secondary">
          The candidate signs in to the VoteChain app with this email. They see their profile, their elections and the result after
          voting ends. They cannot vote.
        </p>
        <Field label="Email" type="email" value={email} onChange={(e) => setEmail(e.target.value)} placeholder="candidate@email.com" />
        <Field
          label="Password"
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          hint="At least 8 characters. The candidate can change it in the app."
          trailing={
            <button type="button" className="field-trailing" aria-label="Suggest another password" onClick={() => setPassword(suggestPassword())}>
              <span className="icon" aria-hidden="true">
                autorenew
              </span>
            </button>
          }
        />
        <button type="submit" hidden />
      </form>
    </Modal>
  );
}
