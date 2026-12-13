import VoterTabs from '../components/VoterTabs';
import { useCallback, useEffect, useRef, useState } from 'react';
import { readSheet } from 'read-excel-file/browser';
import { registryApi } from '../api/endpoints';
import { resizeToDataUri } from '../utils/image';
import {
  Button,
  Card,
  ConfirmModal,
  EmptyState,
  ErrorAlert,
  Field,
  FilterChips,
  Icon,
  IconButton,
  Loading,
  Modal,
  PageHeader,
  Pagination,
  SearchField,
  StatCard,
} from '../components/ui';
import { formatNumber } from '../utils/format';

const PAGE_SIZE = 15;
const COLUMNS = ['cnic', 'fullName', 'fatherName', 'dateOfBirth', 'gender', 'groups'];

/** Turns pasted or uploaded CSV / tab separated text into voter list rows. */
function parseRows(text) {
  const lines = text
    .split(/\r?\n/)
    .map((line) => line.trim())
    .filter(Boolean);
  if (lines.length === 0) return [];

  const split = (line) => line.split(/\t|,(?=(?:[^"]*"[^"]*")*[^"]*$)/).map((cell) => cell.trim().replace(/^"|"$/g, ''));
  const first = split(lines[0]).map((cell) => cell.toLowerCase());
  const hasHeader = first.includes('cnic') || first.includes('name') || first.includes('fullname');

  const alias = {
    name: 'fullName',
    'full name': 'fullName',
    fullname: 'fullName',
    father: 'fatherName',
    'father name': 'fatherName',
    fathername: 'fatherName',
    dob: 'dateOfBirth',
    'date of birth': 'dateOfBirth',
    dateofbirth: 'dateOfBirth',
    group: 'groups',
  };
  const keys = hasHeader ? first.map((cell) => alias[cell] || cell) : COLUMNS;

  return (hasHeader ? lines.slice(1) : lines).map((line) => {
    const cells = split(line);
    return Object.fromEntries(keys.map((key, index) => [key, cells[index] || '']));
  });
}

function EntryModal({ entry, onClose, onSaved }) {
  const [form, setForm] = useState({
    cnic: entry?.cnic || '',
    fullName: entry?.fullName || '',
    fatherName: entry?.fatherName || '',
    dateOfBirth: entry?.dateOfBirth || '',
    gender: entry?.gender || '',
    groups: (entry?.groups || []).join('; '),
  });
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState(null);
  // `photo`: undefined = unchanged, a data URI = new photo, null = remove.
  const [photo, setPhoto] = useState(undefined);
  const [current, setCurrent] = useState(null);
  const set = (key) => (event) => setForm({ ...form, [key]: event.target.value });

  useEffect(() => {
    if (!entry?.hasPortrait) return undefined;
    let url = null;
    let cancelled = false;
    registryApi
      .portrait(entry._id)
      .then((blob) => {
        if (cancelled) return;
        url = URL.createObjectURL(blob);
        setCurrent(url);
      })
      .catch(() => {});
    return () => {
      cancelled = true;
      if (url) URL.revokeObjectURL(url);
    };
  }, [entry]);

  const choosePhoto = async (event) => {
    const file = event.target.files?.[0];
    if (!file) return;
    try {
      setPhoto(await resizeToDataUri(file));
      setError(null);
    } catch (err) {
      setError(err);
    }
  };

  const save = async (event) => {
    event.preventDefault();
    setBusy(true);
    setError(null);
    try {
      let id = entry?._id;
      if (entry) await registryApi.update(entry._id, form);
      else id = (await registryApi.create(form)).entry._id;
      if (photo) await registryApi.setPortrait(id, photo);
      else if (photo === null && entry?.hasPortrait) await registryApi.clearPortrait(id);
      onSaved();
    } catch (err) {
      setError(err);
      setBusy(false);
    }
  };

  return (
    <Modal
      title={entry ? 'Edit voter list entry' : 'Add to voter list'}
      onClose={onClose}
      actions={
        <>
          <Button variant="secondary" onClick={onClose}>
            Cancel
          </Button>
          <Button loading={busy} onClick={save}>
            {entry ? 'Save' : 'Add voter'}
          </Button>
        </>
      }
    >
      <form className="stack" style={{ gap: 16 }} onSubmit={save}>
        <ErrorAlert error={error} />
        <Field label="CNIC number" placeholder="35202-1234567-1" value={form.cnic} onChange={set('cnic')} disabled={Boolean(entry?.claimedBy)} required />
        <Field label="Full name (as on the CNIC)" value={form.fullName} onChange={set('fullName')} required />
        <Field label="Father's name" value={form.fatherName} onChange={set('fatherName')} />
        <div className="grid-2">
          <Field label="Date of birth" placeholder="15 March 1998" value={form.dateOfBirth} onChange={set('dateOfBirth')} />
          <Field label="Gender" as="select" value={form.gender} onChange={set('gender')}>
            <option value="">—</option>
            <option>Male</option>
            <option>Female</option>
            <option>Other</option>
          </Field>
        </div>
        <Field
          label="Groups"
          placeholder="Student Council; Union Council 12"
          hint="Separate several groups with a semicolon. An election can be limited to some groups."
          value={form.groups}
          onChange={set('groups')}
        />
        <div className="stack" style={{ gap: 8 }}>
          <span className="field-label">Photo for comparison</span>
          <div className="row" style={{ gap: 12, alignItems: 'center' }}>
            {(photo || (photo === undefined && current)) ? (
              <img
                src={photo || current}
                alt="Voter list photo"
                style={{ width: 72, height: 96, objectFit: 'cover', borderRadius: 8, border: '1px solid var(--color-border-strong)' }}
              />
            ) : (
              <div className="doc-placeholder" style={{ width: 72, height: 96, borderRadius: 8, display: 'grid', placeItems: 'center' }}>
                <Icon name="account_circle" />
              </div>
            )}
            <div className="stack" style={{ gap: 6 }}>
              <label className="btn btn-secondary" style={{ cursor: 'pointer' }}>
                <Icon name="upload" /> {photo || current ? 'Change photo' : 'Add photo'}
                <input type="file" accept="image/*" hidden onChange={choosePhoto} />
              </label>
              {(photo || (photo === undefined && current)) && (
                <Button variant="secondary" onClick={() => { setPhoto(null); setCurrent(null); }}>
                  Remove photo
                </Button>
              )}
              <span className="text-secondary" style={{ fontSize: 12 }}>
                The admin compares this with the voter's live selfie before approving.
              </span>
            </div>
          </div>
        </div>
        <button type="submit" hidden />
      </form>
    </Modal>
  );
}

/** Many photos at once: each file is named after the person's CNIC. */
function PhotosModal({ onClose, onDone }) {
  const [files, setFiles] = useState([]);
  const [busy, setBusy] = useState(false);
  const [progress, setProgress] = useState(0);
  const [result, setResult] = useState(null);

  const cnicOf = (file) => {
    const digits = file.name.replace(/\.[^.]+$/, '').replace(/\D/g, '');
    return digits.length === 13 ? `${digits.slice(0, 5)}-${digits.slice(5, 12)}-${digits.slice(12)}` : null;
  };

  const run = async () => {
    setBusy(true);
    const out = { saved: 0, notOnList: [], badName: [], failed: [] };
    for (let i = 0; i < files.length; i += 1) {
      const file = files[i];
      const cnic = cnicOf(file);
      if (!cnic) out.badName.push(file.name);
      else {
        try {
          await registryApi.setPortraitByCnic(cnic, await resizeToDataUri(file));
          out.saved += 1;
        } catch (err) {
          if (err.status === 404) out.notOnList.push(file.name);
          else out.failed.push(`${file.name}: ${err.message}`);
        }
      }
      setProgress(i + 1);
    }
    setResult(out);
    setBusy(false);
  };

  return (
    <Modal
      title="Import photos"
      onClose={result ? onDone : onClose}
      actions={
        result ? (
          <Button onClick={onDone}>Done</Button>
        ) : (
          <>
            <Button variant="secondary" onClick={onClose} disabled={busy}>Cancel</Button>
            <Button icon="upload" loading={busy} disabled={files.length === 0} onClick={run}>
              {busy ? `${progress} / ${files.length}` : `Upload ${files.length || ''} photos`}
            </Button>
          </>
        )
      }
    >
      {result ? (
        <div className="stack" style={{ gap: 8 }}>
          <p><strong>{result.saved}</strong> photos saved.</p>
          {result.notOnList.length > 0 && (
            <p className="text-secondary">Not on the voter list ({result.notOnList.length}): {result.notOnList.slice(0, 8).join(', ')}</p>
          )}
          {result.badName.length > 0 && (
            <p className="text-secondary">File name is not a CNIC ({result.badName.length}): {result.badName.slice(0, 8).join(', ')}</p>
          )}
          {result.failed.length > 0 && <p className="text-secondary">Failed: {result.failed.slice(0, 5).join('; ')}</p>}
        </div>
      ) : (
        <div className="stack" style={{ gap: 12 }}>
          <p className="text-secondary">
            Name every photo file after the person's CNIC, for example <span className="mono">35202-1234567-1.jpg</span> or{' '}
            <span className="mono">3520212345671.jpg</span>. Select all the photos at once.
          </p>
          <input type="file" accept="image/*" multiple onChange={(e) => setFiles([...e.target.files])} />
          {files.length > 0 && (
            <p className="text-secondary">
              {files.length} files chosen, {files.filter((f) => cnicOf(f)).length} with a valid CNIC name.
            </p>
          )}
        </div>
      )}
    </Modal>
  );
}

function ImportModal({ onClose, onDone }) {
  const [text, setText] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState(null);
  const [result, setResult] = useState(null);
  const fileRef = useRef(null);
  const rows = parseRows(text);

  const readFile = async (event) => {
    const file = event.target.files?.[0];
    event.target.value = '';
    if (!file) return;
    setError(null);

    try {
      if (/\.xlsx$/i.test(file.name)) {
        // The first sheet of an Excel file, one line per row, cells separated by tabs.
        const sheet = await readSheet(file);
        const longDate = (date) =>
          date.toLocaleDateString('en-GB', { day: '2-digit', month: 'long', year: 'numeric', timeZone: 'UTC' });
        const cell = (value) => {
          if (value instanceof Date) return longDate(value);
          const text = String(value ?? '').trim();
          return /^\d{4}-\d{2}-\d{2}T/.test(text) ? longDate(new Date(text)) : text;
        };
        setText(sheet.map((row) => row.map(cell).join('\t')).join('\n'));
      } else {
        setText(await file.text());
      }
    } catch {
      setError(new Error('This file could not be read. Use an .xlsx or .csv file.'));
    }
  };

  const run = async () => {
    setBusy(true);
    setError(null);
    try {
      setResult(await registryApi.importRows(rows));
      onDone();
    } catch (err) {
      setError(err);
    } finally {
      setBusy(false);
    }
  };

  return (
    <Modal
      title="Import voter list"
      onClose={onClose}
      actions={
        result ? (
          <Button onClick={onClose}>Done</Button>
        ) : (
          <>
            <Button variant="secondary" onClick={onClose}>
              Cancel
            </Button>
            <Button icon="upload" loading={busy} disabled={rows.length === 0} onClick={run}>
              Import {rows.length ? formatNumber(rows.length) : ''} {rows.length === 1 ? 'person' : 'people'}
            </Button>
          </>
        )
      }
    >
      <ErrorAlert error={error} />
      {result ? (
        <div className="stack" style={{ gap: 16 }}>
          <p>
            <strong>{formatNumber(result.added)}</strong> added, <strong>{formatNumber(result.skipped)}</strong> already on the list{result.updated > 0 && <>, <strong>{formatNumber(result.updated)}</strong> got a new group</>}
            {result.invalid.length > 0 && (
              <>
                , <strong>{formatNumber(result.invalid.length)}</strong> could not be read
              </>
            )}
            .
          </p>
          {result.invalid.slice(0, 8).map((item) => (
            <p key={item.row} className="text-secondary">
              Row {item.row}: {item.reason}
            </p>
          ))}
        </div>
      ) : (
        <div className="stack" style={{ gap: 16 }}>
          <div className="stack" style={{ gap: 6 }}>
            <p className="text-secondary" style={{ margin: 0 }}>
              Upload an Excel or CSV file, or paste the rows below. One person per row.
            </p>
            <p style={{ margin: 0 }}>
              <strong>Required:</strong> <code>CNIC</code>, <code>Name</code>
              <br />
              <strong>Optional:</strong> <code>Father name</code>, <code>Date of birth</code>, <code>Gender</code>, <code>Group</code>
            </p>
            <ul className="text-secondary" style={{ margin: 0, paddingLeft: 18 }}>
              <li>A first row with column names is fine.</li>
              <li>Several groups for one person: separate with <code>;</code></li>
              <li>Someone already on the list is not duplicated, they just get the new group.</li>
            </ul>
          </div>
          <input ref={fileRef} type="file" accept=".xlsx,.csv,.txt,.tsv" onChange={readFile} hidden />
          <div>
            <Button variant="secondary" icon="attach_file" onClick={() => fileRef.current?.click()}>
              Choose an Excel or CSV file
            </Button>
          </div>
          <Field
            as="textarea"
            rows={9}
            label="Or paste the list here"
            placeholder={'35202-1234567-1, Ali Raza Khan, Raza Khan, 15 March 1998, Male, Student Council\n35201-7654321-9, Sara Ahmed'}
            value={text}
            onChange={(e) => setText(e.target.value)}
          />
        </div>
      )}
    </Modal>
  );
}

export default function VoterListPage() {
  const [data, setData] = useState(null);
  const [error, setError] = useState(null);
  const [search, setSearch] = useState('');
  const [query, setQuery] = useState('');
  const [claimed, setClaimed] = useState('all');
  const [group, setGroup] = useState('');
  const [groupNames, setGroupNames] = useState([]);
  const [page, setPage] = useState(1);
  const [version, setVersion] = useState(0);
  const [editing, setEditing] = useState(null);
  const [importing, setImporting] = useState(false);
  const [photos, setPhotos] = useState(false);
  const [removing, setRemoving] = useState(null);

  useEffect(() => {
    const timer = setTimeout(() => {
      setQuery(search.trim());
      setPage(1);
    }, 350);
    return () => clearTimeout(timer);
  }, [search]);

  useEffect(() => {
    setError(null);
    registryApi
      .list({ search: query, claimed: claimed === 'all' ? '' : claimed, group, page, limit: PAGE_SIZE })
      .then(setData)
      .catch(setError);
    registryApi
      .groups()
      .then(({ groups }) => setGroupNames(groups))
      .catch(() => setGroupNames([]));
  }, [query, claimed, group, page, version]);

  const refresh = useCallback(() => setVersion((v) => v + 1), []);

  return (
    <>
      <VoterTabs />
      <PageHeader
        title="Voter List"
        subtitle="Only people on this list can create a voter account. The CNIC and the name they enter must match the list."
        actions={
          <>
            <Button variant="secondary" icon="photo_library" onClick={() => setPhotos(true)}>
              Import photos
            </Button>
            <Button variant="secondary" icon="upload_file" onClick={() => setImporting(true)}>
              Import list
            </Button>
            <Button icon="person_add" onClick={() => setEditing({})}>
              Add voter
            </Button>
          </>
        }
      />

      <ErrorAlert error={error} />

      {data && (
        <div className="stat-grid">
          <StatCard label="On the list" value={formatNumber(data.totalAll)} hint="People allowed to register" />
          <StatCard label="Registered" value={formatNumber(data.claimedCount)} tone="highlight" hint="Already have an app account" />
          <StatCard
            label="Not registered yet"
            value={formatNumber(Math.max(data.totalAll - data.claimedCount, 0))}
            hint="On the list, no account yet"
          />
        </div>
      )}

      <Card flush>
        <div className="toolbar">
          <FilterChips
            label="Filter the voter list"
            value={claimed}
            onChange={(value) => {
              setClaimed(value);
              setPage(1);
            }}
            options={[
              { value: 'all', label: 'Everyone' },
              { value: 'yes', label: 'Registered' },
              { value: 'no', label: 'Not registered' },
            ]}
          />
          {groupNames.length > 0 && (
            <Field
              as="select"
              aria-label="Filter by group"
              value={group}
              onChange={(e) => {
                setGroup(e.target.value);
                setPage(1);
              }}
            >
              <option value="">All groups</option>
              {groupNames.map((name) => (
                <option key={name} value={name}>
                  {name}
                </option>
              ))}
            </Field>
          )}
          <div className="spacer" />
          <SearchField
            placeholder="Search name or CNIC…"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            aria-label="Search the voter list"
          />
        </div>

        {!data && !error && <Loading />}
        {data && data.items.length === 0 && (
          <EmptyState icon="fact_check" title={data.totalAll === 0 ? 'The voter list is empty' : 'No one matches'}>
            {data.totalAll === 0
              ? 'Import your list first. Until then nobody can register in the app.'
              : 'Try another search or filter.'}
          </EmptyState>
        )}
        {data && data.items.length > 0 && (
          <>
            <div className="table-wrap">
              <table className="table">
                <thead>
                  <tr>
                    <th>Name</th>
                    <th>CNIC</th>
                    <th>Date of birth</th>
                    <th>Gender</th>
                    <th>Groups</th>
                    <th>Account</th>
                    <th className="actions">Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {data.items.map((entry) => (
                    <tr key={entry._id}>
                      <td>
                        <div className="cell-title">{entry.fullName}</div>
                        <div className="cell-sub">{entry.fatherName ? `S/D of ${entry.fatherName}` : '—'}</div>
                        {entry.hasPortrait && (
                          <span className="badge badge-success" style={{ marginTop: 4 }}>
                            <Icon name="photo_camera" /> Photo
                          </span>
                        )}
                      </td>
                      <td className="mono nowrap">{entry.cnic}</td>
                      <td className="nowrap">{entry.dateOfBirth || '—'}</td>
                      <td>{entry.gender || '—'}</td>
                      <td style={{ minWidth: 150 }}>
                        {entry.groups?.length ? (
                          <div className="row" style={{ gap: 4, flexWrap: 'wrap' }}>
                            {entry.groups.map((group) => (
                              <span key={group} className="badge badge-muted">
                                {group}
                              </span>
                            ))}
                          </div>
                        ) : (
                          '—'
                        )}
                      </td>
                      <td>
                        <span className={`badge badge-${entry.claimedBy ? 'success' : 'muted'}`}>
                          {entry.claimedBy ? 'Registered' : 'Not yet'}
                        </span>
                      </td>
                      <td className="actions">
                        <IconButton icon="edit" label={`Edit ${entry.fullName}`} onClick={() => setEditing(entry)} />
                        <IconButton
                          icon="delete"
                          tone="danger"
                          label={`Remove ${entry.fullName}`}
                          title={entry.claimedBy ? 'Already registered. Delete the voter account first.' : `Remove ${entry.fullName}`}
                          disabled={Boolean(entry.claimedBy)}
                          onClick={() => setRemoving(entry)}
                        />
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
            <Pagination page={data.page} totalPages={data.totalPages} total={data.total} pageSize={PAGE_SIZE} noun="people" onChange={setPage} />
          </>
        )}
      </Card>

      {editing && (
        <EntryModal
          entry={editing._id ? editing : null}
          onClose={() => setEditing(null)}
          onSaved={() => {
            setEditing(null);
            refresh();
          }}
        />
      )}
      {photos && <PhotosModal onClose={() => setPhotos(false)} onDone={() => { setPhotos(false); refresh(); }} />}
      {importing && <ImportModal onClose={() => setImporting(false)} onDone={refresh} />}
      {removing && (
        <ConfirmModal
          title="Remove from the voter list?"
          message={`${removing.fullName} will no longer be able to register.`}
          confirmLabel="Remove"
          variant="destructive"
          onClose={() => setRemoving(null)}
          onConfirm={async () => {
            await registryApi.remove(removing._id);
            setRemoving(null);
            refresh();
          }}
        />
      )}
    </>
  );
}
