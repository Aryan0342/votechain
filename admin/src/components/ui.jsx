import { useEffect, useId } from 'react';
import { Link } from 'react-router-dom';

export function Icon({ name, className = '' }) {
  return (
    <span className={`icon ${className}`} aria-hidden="true">
      {name}
    </span>
  );
}

export function Button({
  variant = 'primary',
  icon,
  block = false,
  loading = false,
  children,
  disabled,
  type = 'button',
  ...props
}) {
  return (
    <button
      type={type}
      className={`btn btn-${variant}${block ? ' btn-block' : ''}`}
      disabled={disabled || loading}
      {...props}
    >
      {loading ? <span className="spinner" style={{ width: 16, height: 16, borderWidth: 2 }} /> : icon && <Icon name={icon} />}
      {children}
    </button>
  );
}

export function Card({ title, flush = false, children, actions }) {
  return (
    <section className={`card${flush ? ' card-flush' : ''}`}>
      {(title || actions) && (
        <div className={`card-header${flush ? ' card-header-flush' : ''}`}>
          {title && <h2 className="card-title">{title}</h2>}
          <div className="spacer" />
          {actions}
        </div>
      )}
      {children}
    </section>
  );
}

const BADGE_VARIANTS = {
  approved: 'active',
  verified: 'active',
  active: 'active',
  pending: 'pending',
  upcoming: 'info',
  not_started: 'closed',
  draft: 'closed',
  ended: 'closed',
  closed: 'closed',
  rejected: 'failed',
};

export function StatusBadge({ status }) {
  const variant = BADGE_VARIANTS[status] || 'closed';
  return <span className={`badge badge-${variant}`}>{String(status).replace('_', ' ')}</span>;
}

export function StatCard({ label, value, hint, to }) {
  const body = (
    <div className="card" style={{ height: '100%' }}>
      <div className="stat-label">{label}</div>
      <div className="stat-value">{value}</div>
      {hint && <div className="stat-hint">{hint}</div>}
    </div>
  );

  return to ? (
    <Link to={to} style={{ textDecoration: 'none', color: 'inherit' }}>
      {body}
    </Link>
  ) : (
    body
  );
}

export function Field({ label, error, multiline = false, ...props }) {
  const id = useId();
  const Control = multiline ? 'textarea' : 'input';

  return (
    <div className="field">
      {label && (
        <label className="field-label" htmlFor={id}>
          {label}
        </label>
      )}
      <Control id={id} className="field-input" aria-invalid={Boolean(error)} {...props} />
      {error && <span className="field-error">{error}</span>}
    </div>
  );
}

export function SearchField(props) {
  return (
    <div className="search-field">
      <Icon name="search" />
      <input className="field-input" type="search" {...props} />
    </div>
  );
}

export function Segmented({ options, value, onChange, label }) {
  return (
    <div className="segmented" role="group" aria-label={label}>
      {options.map((option) => (
        <button
          key={option.value}
          type="button"
          aria-pressed={value === option.value}
          onClick={() => onChange(option.value)}
        >
          {option.label}
        </button>
      ))}
    </div>
  );
}

export function PageHeader({ title, subtitle, back, actions }) {
  return (
    <header>
      {back && (
        <Link to={back.to} className="back-link">
          <Icon name="arrow_back" /> {back.label}
        </Link>
      )}
      <div className="page-header">
        <div>
          <h1 className="page-title">{title}</h1>
          {subtitle && <p className="page-subtitle" style={{ margin: '4px 0 0' }}>{subtitle}</p>}
        </div>
        <div className="spacer" />
        {actions}
      </div>
    </header>
  );
}

export function Loading() {
  return (
    <div className="loading" role="status" aria-label="Loading">
      <span className="spinner" />
    </div>
  );
}

export function EmptyState({ icon = 'inbox', title, children }) {
  return (
    <div className="empty">
      <Icon name={icon} />
      <strong>{title}</strong>
      {children}
    </div>
  );
}

export function ErrorAlert({ error }) {
  if (!error) return null;
  return (
    <div className="alert alert-error" role="alert">
      {error.message || String(error)}
    </div>
  );
}

export function Modal({ title, onClose, children, actions }) {
  useEffect(() => {
    const onKey = (event) => event.key === 'Escape' && onClose();
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [onClose]);

  return (
    <div className="modal-backdrop" onMouseDown={(e) => e.target === e.currentTarget && onClose()}>
      <div className="modal" role="dialog" aria-modal="true" aria-label={title}>
        <h2 className="modal-title">{title}</h2>
        {children}
        {actions && <div className="modal-actions">{actions}</div>}
      </div>
    </div>
  );
}

export function BrandMark({ className = 'brand-mark' }) {
  return (
    <svg className={className} viewBox="0 0 32 32" aria-hidden="true">
      <path d="M16 2 4 7v8c0 7.4 5.1 13.6 12 15 6.9-1.4 12-7.6 12-15V7L16 2Z" fill="#16A34A" />
      <path
        d="m10.5 16.5 3.8 3.8 7.2-7.6"
        fill="none"
        stroke="#fff"
        strokeWidth="2.6"
        strokeLinecap="round"
        strokeLinejoin="round"
      />
    </svg>
  );
}
