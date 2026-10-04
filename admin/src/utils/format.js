const dateTimeFormat = new Intl.DateTimeFormat(undefined, {
  dateStyle: 'medium',
  timeStyle: 'short',
});

const dateFormat = new Intl.DateTimeFormat(undefined, { dateStyle: 'medium' });

export function formatDateTime(value) {
  return value ? dateTimeFormat.format(new Date(value)) : '—';
}

export function formatDate(value) {
  return value ? dateFormat.format(new Date(value)) : '—';
}

/** ISO string → value for <input type="datetime-local"> in local time. */
export function toLocalInput(value) {
  if (!value) return '';
  const date = new Date(value);
  const offset = date.getTimezoneOffset() * 60000;
  return new Date(date.getTime() - offset).toISOString().slice(0, 16);
}

/** <input type="datetime-local"> value → ISO string. */
export function fromLocalInput(value) {
  return value ? new Date(value).toISOString() : '';
}

export function initials(name = '') {
  return name
    .split(/\s+/)
    .filter(Boolean)
    .slice(0, 2)
    .map((part) => part[0].toUpperCase())
    .join('');
}

const numberFormat = new Intl.NumberFormat();
const shortDateFormat = new Intl.DateTimeFormat(undefined, { month: 'short', day: 'numeric' });
const timeFormat = new Intl.DateTimeFormat(undefined, { timeStyle: 'short' });

export function formatNumber(value) {
  return numberFormat.format(Number(value) || 0);
}

/** "1 vote" / "2 votes": the count with the right form of the noun. */
export function plural(count, one, many = `${one}s`) {
  return `${formatNumber(count)} ${Number(count) === 1 ? one : many}`;
}

/** CNIC for a list: the middle digits hidden, "71501-•••••••-5". */
export function maskCnic(cnic) {
  if (!cnic) return '—';
  const parts = String(cnic).split('-');
  if (parts.length !== 3) return cnic;
  return `${parts[0]}-${'•'.repeat(parts[1].length)}-${parts[2]}`;
}

/** e.g. "Nov 12" */
export function formatShortDate(value) {
  return value ? shortDateFormat.format(new Date(value)) : '—';
}

export function formatTime(value) {
  return value ? timeFormat.format(new Date(value)) : '';
}

const UNITS = [
  ['year', 365 * 86400e3],
  ['month', 30 * 86400e3],
  ['day', 86400e3],
  ['hour', 3600e3],
  ['minute', 60e3],
];

const relativeFormat = new Intl.RelativeTimeFormat(undefined, { numeric: 'auto' });

/** e.g. "2 hours ago", "in 3 days" */
export function formatRelative(value, now = Date.now()) {
  if (!value) return '—';
  const diff = new Date(value).getTime() - now;
  const abs = Math.abs(diff);
  if (abs < 60e3) return 'just now';
  const [unit, ms] = UNITS.find(([, size]) => abs >= size);
  return relativeFormat.format(Math.round(diff / ms), unit);
}

/** First and last characters of a long hash: "3fa9c1…9be0d2". */
export function shortHash(hash, size = 8) {
  if (!hash) return '—';
  return hash.length <= size * 2 + 1 ? hash : `${hash.slice(0, size)}…${hash.slice(-size)}`;
}
