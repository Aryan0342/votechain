import { useState } from 'react';
import { Navigate } from 'react-router-dom';
import { useAuth } from '../auth/AuthContext';
import { BrandMark, Button, Field } from '../components/ui';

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
      <div className="card login-card">
        <div className="login-brand">
          <BrandMark />
          <div>
            <h1 className="page-title">VoteChain Admin</h1>
            <p className="page-subtitle" style={{ margin: '4px 0 0' }}>
              Sign in with an administrator account
            </p>
          </div>
        </div>

        <form className="stack" onSubmit={handleSubmit} noValidate>
          {notice && <div className="alert alert-info">{notice}</div>}
          {error && (
            <div className="alert alert-error" role="alert">
              {error}
            </div>
          )}
          <Field
            label="Email"
            type="email"
            autoComplete="username"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            required
            autoFocus
          />
          <Field
            label="Password"
            type="password"
            autoComplete="current-password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            required
          />
          <Button type="submit" block loading={submitting} disabled={!email || !password}>
            Sign in
          </Button>
        </form>
      </div>
    </div>
  );
}
