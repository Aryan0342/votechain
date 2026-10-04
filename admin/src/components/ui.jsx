import { useCallback, useEffect, useId, useState } from 'react';
import { Link } from 'react-router-dom';
import { initials } from '../utils/format';

export function Icon({ name, filled = false, className = '' }) {
  return (
    <span className={`icon${filled ? ' icon-filled' : ''} ${className}`} aria-hidden="true">
      {name}
    </span>
  );
}

/**
 * @param {{ variant?: 'primary'|'secondary'|'tonal'|'destructive'|'danger-outline'|'ghost', size?: 'sm'|'md'|'lg' }} props
 */
export function Button({
  variant = 'primary',
  size = 'md',
  icon,
  iconRight,
  block = false,
  loading = false,
  children,
  disabled,
  type = 'button',
  className = '',
  ...props
}) {
  return (
    <button
      type={type}
      className={`btn btn-${variant} btn-${size}${block ? ' btn-block' : ''} ${className}`}
      disabled={disabled || loading}
      {...props}
    >
      {loading ? <span className="spinner spinner-sm" /> : icon && <Icon name={icon} />}
      {children}
      {iconRight && !loading && <Icon name={iconRight} />}
    </button>
  );
}

/** Square icon-only button; `label` is required for accessibility. */
export function IconButton({ icon, label, tone = 'default', className = '', ...props }) {
  return (
    <button
      type="button"
      className={`icon-btn icon-btn-${tone} ${className}`}
      aria-label={label}
      title={props.title || label}
      {...props}
    >
      <Icon name={icon} />
    </button>
  );
}

export function Card({ title, subtitle, actions, flush = false, className = '', children }) {
  return (
    <section className={`card${flush ? ' card-flush' : ''} ${className}`}>
      {(title || actions) && (
        <div className="card-header">
          <div className="card-heading">
            {title && <h2 className="card-title">{title}</h2>}
            {subtitle && <p className="card-subtitle">{subtitle}</p>}
          </div>
          {actions && <div className="card-actions">{actions}</div>}
        </div>
      )}
      {children}
    </section>
  );
}

const BADGES = {
  // Election phases
  active: { tone: 'success', label: 'Active', dot: true },
  upcoming: { tone: 'info', label: 'Upcoming' },
  draft: { tone: 'muted', label: 'Draft' },
  ended: { tone: 'muted', label: 'Ended' },
  closed: { tone: 'muted', label: 'Closed' },
  // Voter statuses
  approved: { tone: 'success', label: 'Approved' },
  verified: { tone: 'success', label: 'Verified' },
  pending: { tone: 'warning', label: 'Pending' },
  rejected: { tone: 'error', label: 'Rejected' },
  not_started: { tone: 'muted', label: 'Not submitted' },
};

export function StatusBadge({ status, label }) {
  const config = BADGES[status] || { tone: 'muted', label: String(status).replace(/_/g, ' ') };
  return (
    <span className={`badge badge-${config.tone}`}>
      {config.dot && <span className="badge-dot" aria-hidden="true" />}
      {label || config.label}
    </span>
  );
}

/** Thin horizontal meter; `value` is a 0–1 fraction. */
export function ProgressBar({ value, tone = 'primary', label }) {
  const percent = Math.max(0, Math.min(1, Number(value) || 0)) * 100;
  return (
    <div
      className={`progress progress-${tone}`}
      role="meter"
      aria-label={label}
      aria-valuemin={0}
      aria-valuemax={100}
      aria-valuenow={Math.round(percent)}
    >
      <span style={{ width: `${percent}%` }} />
    </div>
  );
}

export function StatCard({ label, value, icon, hint, progress, tone = 'default', to, children }) {
  const body = (
    <div className={`card stat-card stat-card-${tone}`}>
      <div className="stat-top">
        <span className="stat-label">{label}</span>
        {icon && <Icon name={icon} className="stat-icon" />}
      </div>
      <div className="stat-value">{value}</div>
      {progress !== undefined && <ProgressBar value={progress} tone={tone === 'accent' ? 'accent' : 'primary'} label={label} />}
      {hint && <div className="stat-hint">{hint}</div>}
      {children}
    </div>
  );

  return to ? (
    <Link to={to} className="stat-link">
      {body}
    </Link>
  ) : (
    body
  );
}

/**
 * Labelled form control. `as` may be 'input' (default), 'textarea' or 'select'.
 */
export function Field({ label, error, hint, as = 'input', icon, trailing, children, className = '', inputRef, ...props }) {
  const id = useId();
  const Control = as;

  return (
    <div className={`field ${className}`}>
      {label && (
        <label className="field-label" htmlFor={id}>
          {label}
        </label>
      )}
      <div className={`field-control${icon ? ' has-icon' : ''}${trailing ? ' has-trailing' : ''}`}>
        {icon && <Icon name={icon} className="field-icon" />}
        <Control id={id} ref={inputRef} className="field-input" aria-invalid={Boolean(error)} {...props}>
          {children}
        </Control>
        {trailing}
      </div>
      {hint && !error && <span className="field-hint">{hint}</span>}
      {error && <span className="field-error">{error}</span>}
    </div>
  );
}

export function PasswordField(props) {
  const [visible, setVisible] = useState(false);
  return (
    <Field
      {...props}
      type={visible ? 'text' : 'password'}
      trailing={
        <button
          type="button"
          className="field-trailing"
          aria-label={visible ? 'Hide password' : 'Show password'}
          onClick={() => setVisible(!visible)}
        >
          <Icon name={visible ? 'visibility_off' : 'visibility'} />
        </button>
      }
    />
  );
}

export function SearchField({ className = '', ...props }) {
  return (
    <div className={`search-field ${className}`}>
      <Icon name="search" />
      <input className="field-input" type="search" {...props} />
    </div>
  );
}

/** Pill-shaped filter chips (Stitch "All Voters / Pending Approval (n) …"). */
export function FilterChips({ options, value, onChange, label }) {
  return (
    <div className="chips" role="group" aria-label={label}>
      {options.map((option) => (
        <button
          key={option.value}
          type="button"
          className="chip"
          aria-pressed={value === option.value}
          onClick={() => onChange(option.value)}
        >
          {option.label}
          {option.count !== undefined && option.count !== null && <span className="chip-count">{option.count}</span>}
        </button>
      ))}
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
          {option.icon && <Icon name={option.icon} />}
          {option.label}
        </button>
      ))}
    </div>
  );
}

export function PageHeader({ title, subtitle, eyebrow, back, actions }) {
  return (
    <header className="page-header-wrap">
      {back && (
        <Link to={back.to} className="back-link">
          <Icon name="arrow_back" /> {back.label}
        </Link>
      )}
      {eyebrow && <div className="eyebrow">{eyebrow}</div>}
      <div className="page-header">
        <div className="page-heading">
          <h1 className="page-title">{title}</h1>
          {subtitle && <div className="page-subtitle">{subtitle}</div>}
        </div>
        {actions && <div className="page-actions">{actions}</div>}
      </div>
    </header>
  );
}

export function Avatar({ name, size = 40, tone = 'secondary', image }) {
  // A candidate's election symbol picture, when there is one.
  if (image) {
    return (
      <img
        className="avatar-image"
        src={image}
        alt=""
        style={{ width: size, height: size }}
      />
    );
  }

  return (
    <span
      className={`avatar avatar-${tone}`}
      style={{ width: size, height: size, fontSize: Math.round(size * 0.38) }}
      aria-hidden="true"
    >
      {initials(name) || '?'}
    </span>
  );
}

export function Pagination({ page, totalPages, total, pageSize, noun = 'items', onChange }) {
  if (!total) return null;
  const first = (page - 1) * pageSize + 1;
  const last = Math.min(total, page * pageSize);

  const start = Math.max(1, Math.min(page - 2, totalPages - 4));
  const pages = [];
  for (let n = start; n <= Math.min(totalPages, start + 4); n += 1) pages.push(n);

  return (
    <div className="pagination">
      <span className="pagination-info">
        Showing {first}–{last} of {total} {noun}
      </span>
      {totalPages > 1 && (
        <div className="pagination-pages">
          <IconButton icon="chevron_left" label="Previous page" disabled={page <= 1} onClick={() => onChange(page - 1)} />
          {pages.map((n) => (
            <button
              key={n}
              type="button"
              className="page-btn"
              aria-current={n === page ? 'page' : undefined}
              onClick={() => onChange(n)}
            >
              {n}
            </button>
          ))}
          <IconButton icon="chevron_right" label="Next page" disabled={page >= totalPages} onClick={() => onChange(page + 1)} />
        </div>
      )}
    </div>
  );
}

export function Loading({ inline = false }) {
  return (
    <div className={`loading${inline ? ' loading-inline' : ''}`} role="status" aria-label="Loading">
      <span className="spinner" />
    </div>
  );
}

export function EmptyState({ icon = 'inbox', title, children }) {
  return (
    <div className="empty">
      <Icon name={icon} />
      <strong>{title}</strong>
      {children && <div>{children}</div>}
    </div>
  );
}

export function ErrorAlert({ error }) {
  if (!error) return null;
  return (
    <div className="alert alert-error" role="alert">
      <Icon name="error" />
      <span>{error.message || String(error)}</span>
    </div>
  );
}

function useEscape(onClose) {
  useEffect(() => {
    const onKey = (event) => event.key === 'Escape' && onClose();
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [onClose]);
}

export function Modal({ title, onClose, children, actions }) {
  useEscape(onClose);

  return (
    <div className="modal-backdrop" onMouseDown={(e) => e.target === e.currentTarget && onClose()}>
      <div className="modal" role="dialog" aria-modal="true" aria-label={title}>
        <div className="modal-head">
          <h2 className="modal-title">{title}</h2>
          <IconButton icon="close" label="Close" onClick={onClose} />
        </div>
        {children}
        {actions && <div className="modal-actions">{actions}</div>}
      </div>
    </div>
  );
}

/** Confirmation dialog whose async `onConfirm` errors are shown inline. */
export function ConfirmModal({ title, message, confirmLabel, variant = 'primary', onConfirm, onClose }) {
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState(null);

  const confirm = async () => {
    setBusy(true);
    setError(null);
    try {
      await onConfirm();
    } catch (err) {
      setError(err);
      setBusy(false);
    }
  };

  return (
    <Modal
      title={title}
      onClose={onClose}
      actions={
        <>
          <Button variant="secondary" onClick={onClose}>
            Cancel
          </Button>
          <Button variant={variant} loading={busy} onClick={confirm}>
            {confirmLabel}
          </Button>
        </>
      }
    >
      <ErrorAlert error={error} />
      <p className="text-secondary">{message}</p>
    </Modal>
  );
}

/** Right-hand side panel (Stitch detail drawer); full screen on phones. */
export function Drawer({ title, subtitle, leading, onClose, footer, children, label }) {
  // A dialog opened above the drawer handles Escape itself.
  useEscape(useCallback(() => !document.querySelector('.modal-backdrop') && onClose(), [onClose]));

  useEffect(() => {
    document.body.classList.add('drawer-open');
    return () => document.body.classList.remove('drawer-open');
  }, []);

  return (
    <div className="drawer-layer">
      <div className="drawer-scrim" onMouseDown={onClose} aria-hidden="true" />
      <aside className="drawer" role="dialog" aria-modal="true" aria-label={label || title}>
        <div className="drawer-head">
          {leading}
          <div className="drawer-heading">
            <h2 className="drawer-title">{title}</h2>
            {subtitle && <div className="drawer-subtitle">{subtitle}</div>}
          </div>
          <IconButton icon="close" label="Close panel" onClick={onClose} />
        </div>
        <div className="drawer-body">{children}</div>
        {footer && <div className="drawer-footer">{footer}</div>}
      </aside>
    </div>
  );
}

export function SectionLabel({ icon, children, aside }) {
  return (
    <div className="section-label">
      {icon && <Icon name={icon} />}
      <span>{children}</span>
      {aside && <span className="section-label-aside">{aside}</span>}
    </div>
  );
}

export function BrandMark({ className = 'brand-mark' }) {
  return (
    <svg className={className} viewBox="0 0 32 32" aria-hidden="true">
      <path d="M16 2 4 7v8c0 7.4 5.1 13.6 12 15 6.9-1.4 12-7.6 12-15V7L16 2Z" style={{ fill: 'var(--color-primary)' }} />
      <path
        d="m10.5 16.5 3.8 3.8 7.2-7.6"
        fill="none"
        style={{ stroke: 'var(--color-on-primary)' }}
        strokeWidth="2.6"
        strokeLinecap="round"
        strokeLinejoin="round"
      />
    </svg>
  );
}
