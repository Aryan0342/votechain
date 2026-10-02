import { useState } from 'react';
import { Navigate } from 'react-router-dom';
import { useAuth } from '../auth/AuthContext';
import LoginIllustration from '../components/LoginIllustration';
import { BrandMark, Button, Field, Icon, PasswordField } from '../components/ui';

export default function LoginPage() {
  const { user, login, notice } = useAuth();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [submitting, setSubmitting] = useState(false);

  if (user) {
    return <Navigate to="/" replace />;
  }

  const handleSubmit = async (event) => {
    event.preventDefault();
    setError('');
    setSubmitting(true);

    try {
      await login(email.trim(), password);
    } catch (err) {
      setError(err.message);
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div className="login-page">
      <section className="login-hero" aria-hidden="true">
        <div className="login-logo">
          <BrandMark />
          VoteChain
        </div>
        <div className="login-visual">
          <div className="login-visual-frame">
            <LoginIllustration />
          </div>
        </div>
        <div className="login-hero-copy">
          <h2>Institutional Grade Governance</h2>
          <p>
            Verified voters, controlled elections and a hash-chained vote ledger that makes every
            ballot tamper-evident.
          </p>
        </div>
      </section>

      <section className="login-panel">
        <div className="login-form-wrap">
          <div className="login-logo login-mobile-logo">
            <BrandMark />
            VoteChain
          </div>

          <header className="login-header">
            <h1>VoteChain Admin Portal</h1>
            <p>Secure access for Election Administrators.</p>
          </header>

          <div className="login-card">
            <form className="stack" style={{ gap: 20 }} onSubmit={handleSubmit} noValidate>
              {notice && (
                <div className="alert alert-info">
                  <Icon name="info" />
                  <span>{notice}</span>
                </div>
              )}
              {error && (
                <div className="alert alert-error" role="alert">
                  <Icon name="error" />
                  <span>{error}</span>
                </div>
              )}
              <Field
                label="Administrator Email"
                type="email"
                icon="mail"
                placeholder="admin@votechain.app"
                autoComplete="username"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                required
                autoFocus
              />
              <PasswordField
                label="Secure Password"
                icon="lock"
                placeholder="Enter your password"
                autoComplete="current-password"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                required
              />
              <Button
                type="submit"
                size="lg"
                block
                iconRight="chevron_right"
                loading={submitting}
                disabled={!email || !password}
              >
                {submitting ? 'Verifying credentials…' : 'Access Secure Portal'}
              </Button>
            </form>
          </div>

          <footer className="stack" style={{ gap: 20 }}>
            <div className="login-badges">
              <div>
                <Icon name="verified_user" filled />
                Role-based access
              </div>
              <div>
                <Icon name="link" />
                Tamper-evident vote ledger
              </div>
            </div>
            <p className="login-footnote">
              Authorized personnel only. Voter and administrator accounts are separate; voter accounts cannot
              sign in here.
            </p>
          </footer>
        </div>
      </section>
    </div>
  );
}
