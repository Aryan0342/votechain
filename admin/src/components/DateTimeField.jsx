import { useId } from 'react';
import { formatDateTime } from '../utils/format';

const relativeFormat = new Intl.RelativeTimeFormat(undefined, { numeric: 'auto' });

const pad = (n) => String(n).padStart(2, '0');

/** Date → "YYYY-MM-DDTHH:mm" in local time (the form value format). */
export function toInputValue(date) {
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}T${pad(date.getHours())}:${pad(date.getMinutes())}`;
}

/** A local time `minutes` from now, rounded up to a tidy 5-minute mark. */
export function inMinutes(minutes) {
  const date = new Date(Date.now() + minutes * 60000);
  date.setSeconds(0, 0);
  date.setMinutes(Math.ceil(date.getMinutes() / 5) * 5);
  return date;
}

/** Tomorrow at the given hour, local time. */
export function tomorrowAt(hour) {
  const date = new Date();
  date.setDate(date.getDate() + 1);
  date.setHours(hour, 0, 0, 0);
  return date;
}

/** `from` (an input value or now) plus whole days, same clock time. */
export function addDays(from, days) {
  const date = from ? new Date(from) : inMinutes(0);
  date.setDate(date.getDate() + days);
  return date;
}

function relativeTo(date) {
  const minutes = Math.round((date.getTime() - Date.now()) / 60000);
  const abs = Math.abs(minutes);

  if (abs < 60) return relativeFormat.format(minutes, 'minute');
  if (abs < 60 * 48) return relativeFormat.format(Math.round(minutes / 60), 'hour');
  return relativeFormat.format(Math.round(minutes / 1440), 'day');
}

/**
 * Date + time picker as two clear boxes, quick presets and a readable preview.
 * `value` and `onChange` use "YYYY-MM-DDTHH:mm" (or '' when empty).
 * @param {{ label: string, value: string, onChange: (value: string) => void, presets?: Array<{ label: string, at: () => Date }>, disabled?: boolean }} props
 */
export default function DateTimeField({ label, value, onChange, presets = [], disabled = false }) {
  const dateId = useId();
  const timeId = useId();
  const [date, time] = value ? value.split('T') : ['', ''];
  const parsed = value ? new Date(value) : null;

  const change = (nextDate, nextTime) => {
    if (!nextDate) {
      onChange('');
      return;
    }
    onChange(`${nextDate}T${nextTime || '09:00'}`);
  };

  return (
    <div className="field">
      <span className="field-label">{label}</span>

      <div className="datetime-row">
        <div className="field-control">
          <input
            id={dateId}
            type="date"
            className="field-input"
            aria-label={`${label} date`}
            value={date}
            disabled={disabled}
            onChange={(event) => change(event.target.value, time)}
          />
        </div>
        <div className="field-control">
          <input
            id={timeId}
            type="time"
            className="field-input"
            aria-label={`${label} time`}
            value={time}
            disabled={disabled}
            onChange={(event) => change(date || toInputValue(new Date()).slice(0, 10), event.target.value)}
          />
        </div>
      </div>

      {presets.length > 0 && !disabled && (
        <div className="chips" role="group" aria-label={`${label} shortcuts`}>
          {presets.map((preset) => (
            <button
              key={preset.label}
              type="button"
              className="chip"
              onClick={() => onChange(toInputValue(preset.at()))}
            >
              {preset.label}
            </button>
          ))}
        </div>
      )}

      {parsed && !Number.isNaN(parsed.getTime()) && (
        <span className="field-hint">
          {formatDateTime(parsed)} · {relativeTo(parsed)}
        </span>
      )}
    </div>
  );
}
