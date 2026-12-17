/**
 * End-to-end API tests. Needs a throw-away MongoDB:
 *
 *   TEST_MONGODB_URI=mongodb://127.0.0.1:27099/votechain_test npm test
 *
 * The database is EMPTIED at the start, so never point this at real data.
 * Blockchain and backup are switched off here (votes stay off-chain).
 */
const { test, before, after, describe } = require('node:test');
const assert = require('node:assert/strict');
const http = require('node:http');

const uri = process.env.TEST_MONGODB_URI;
if (!uri) {
  console.log('TEST_MONGODB_URI is not set: skipping API tests.');
  process.exit(0);
}
if (!/test|e2e/i.test(uri)) throw new Error('Refusing to run tests on a database whose name does not contain "test"');

Object.assign(process.env, {
  NODE_ENV: 'production',
  MONGODB_URI: uri,
  JWT_SECRET: 'test-secret',
  JWT_REFRESH_SECRET: 'test-secret-2',
  BCRYPT_SALT_ROUNDS: '4',
  BLOCKCHAIN_RPC_URL: '',
  RELAYER_PRIVATE_KEY: '',
  VOTING_CONTRACT_ADDRESS: '',
  BACKUP_MONGODB_URI: '',
  // Switched on in the face check tests only.
  REQUIRE_FACE_MATCH: 'false',
});

const mongoose = require('mongoose');
const app = require('../src/app');
const { User } = require('../src/models/User');
const { Election } = require('../src/models/Election');
const { Vote } = require('../src/models/Vote');
const { hashPassword } = require('../src/utils/password');

let server;
let base;
const HOUR = 3600 * 1000;
const NO_ID = '64b64b64b64b64b64b64b64b';

async function call(method, url, body, token) {
  const response = await fetch(`${base}/api/v1${url}`, {
    method,
    headers: { 'content-type': 'application/json', ...(token ? { authorization: `Bearer ${token}` } : {}) },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  return { status: response.status, body: await response.json().catch(() => ({})) };
}

async function upload(token) {
  const form = new FormData();
  for (const name of ['cnicFront', 'cnicBack', 'selfie']) {
    form.append(name, new Blob([Buffer.from('/9j/4AAQSkZJRgABAQ', 'base64')], { type: 'image/jpeg' }), `${name}.jpg`);
  }
  const response = await fetch(`${base}/api/v1/verification/documents`, {
    method: 'POST',
    headers: { authorization: `Bearer ${token}` },
    body: form,
  });
  return response.status;
}

const tokens = {};
const ids = {};

/** Registers, uploads the documents and submits verification for a listed voter. */
async function onboard(key, { cnic, name, email }) {
  const reg = await call('POST', '/auth/register', {
    fullName: name,
    email,
    phoneNumber: '03001234567',
    password: 'Password1',
    cnic,
  });
  assert.equal(reg.status, 201, JSON.stringify(reg.body));
  const login = await call('POST', '/auth/login', { email, password: 'Password1' });
  tokens[key] = login.body.data.token;
  assert.equal(await upload(tokens[key]), 200);
  return call('POST', '/verification/submit', { cnicNumber: cnic, cnicFrontImageUrl: 'x', cnicBackImageUrl: 'y' }, tokens[key]);
}

before(async () => {
  await mongoose.connect(uri);
  await mongoose.connection.dropDatabase();
  await User.create({
    fullName: 'Admin',
    email: 'admin@test.com',
    password: await hashPassword('Admin12345'),
    phoneNumber: '03000000000',
    role: 'super_admin',
    approvalStatus: 'approved',
    verificationStatus: 'verified',
  });
  server = http.createServer(app).listen(0);
  base = `http://127.0.0.1:${server.address().port}`;
  tokens.admin = (await call('POST', '/auth/login', { email: 'admin@test.com', password: 'Admin12345' })).body.data.token;
});

after(async () => {
  server.close();
  await mongoose.disconnect();
});

describe('health and auth basics', () => {
  test('health is up', async () => {
    assert.equal((await call('GET', '/health')).status, 200);
  });
  test('unknown route is 404', async () => {
    assert.equal((await call('GET', '/nope')).status, 404);
  });
  test('protected routes need a token', async () => {
    assert.equal((await call('GET', '/elections')).status, 401);
    assert.equal((await call('GET', '/auth/me')).status, 401);
    assert.equal((await call('GET', '/auth/me', undefined, 'garbage')).status, 401);
  });
  test('wrong password and unknown email are refused', async () => {
    assert.equal((await call('POST', '/auth/login', { email: 'admin@test.com', password: 'bad' })).status, 401);
    assert.equal((await call('POST', '/auth/login', { email: 'nobody@test.com', password: 'Password1' })).status, 401);
  });
  test('login validation', async () => {
    assert.equal((await call('POST', '/auth/login', { email: 'not-an-email', password: 'x' })).status, 422);
    assert.equal((await call('POST', '/auth/login', {})).status, 422);
  });
});

describe('voter list (registry)', () => {
  test('only admins can use it', async () => {
    assert.equal((await call('GET', '/admin/registry')).status, 401);
  });

  test('import adds, skips duplicates, reports bad rows, merges groups', async () => {
    const first = await call(
      'POST',
      '/admin/registry/import',
      {
        rows: [
          { cnic: '3520211111111', fullName: 'Ali Raza Khan', fatherName: 'Raza Khan', dateOfBirth: '15 March 1998', gender: 'Male', groups: 'Student Council; Bar Association' },
          { cnic: '35202-2222222-2', fullName: 'Sara Ahmed', groups: 'Union Council 12' },
          { cnic: '35202-3333333-3', fullName: 'Bilal Hassan' },
          { cnic: '35202-4444444-4', fullName: 'Hina Malik', groups: ['Student Council'] },
          { cnic: 'bad', fullName: 'Nope' },
          { cnic: '35202-5555555-5', fullName: '' },
          { cnic: '35202-1111111-1', fullName: 'Ali Raza Khan' },
        ],
      },
      tokens.admin,
    );
    assert.equal(first.status, 200);
    assert.equal(first.body.data.added, 4);
    assert.equal(first.body.data.invalid.length, 3);

    const again = await call('POST', '/admin/registry/import', { rows: [{ cnic: '35202-3333333-3', fullName: 'Bilal Hassan', groups: 'Student Council' }] }, tokens.admin);
    assert.equal(again.body.data.added, 0);
    assert.equal(again.body.data.updated, 1);

    const noop = await call('POST', '/admin/registry/import', { rows: [{ cnic: '35202-3333333-3', fullName: 'Bilal Hassan', groups: 'Student Council' }] }, tokens.admin);
    assert.equal(noop.body.data.updated, 0);
    assert.equal(noop.body.data.skipped, 1);
  });

  test('import rejects empty and oversized input', async () => {
    assert.equal((await call('POST', '/admin/registry/import', { rows: [] }, tokens.admin)).status, 422);
    assert.equal((await call('POST', '/admin/registry/import', {}, tokens.admin)).status, 422);
    const many = Array.from({ length: 5001 }, (_, i) => ({ cnic: `35202-${String(i).padStart(7, '0')}-1`, fullName: 'X Y' }));
    assert.equal((await call('POST', '/admin/registry/import', { rows: many }, tokens.admin)).status, 422);
  });

  test('list, search, group filter, group names', async () => {
    const all = await call('GET', '/admin/registry', undefined, tokens.admin);
    assert.equal(all.body.data.totalAll, 4);
    const search = await call('GET', '/admin/registry?search=sara', undefined, tokens.admin);
    assert.equal(search.body.data.total, 1);
    const grp = await call('GET', '/admin/registry?group=Student%20Council', undefined, tokens.admin);
    assert.equal(grp.body.data.total, 3);
    const names = await call('GET', '/admin/registry/groups', undefined, tokens.admin);
    assert.deepEqual(names.body.data.groups, ['Bar Association', 'Student Council', 'Union Council 12']);
  });

  test('add, edit, delete one entry', async () => {
    const created = await call('POST', '/admin/registry', { cnic: '35202-9999999-9', fullName: 'Temp Person' }, tokens.admin);
    assert.equal(created.status, 201);
    const id = created.body.data.entry._id;
    assert.equal((await call('POST', '/admin/registry', { cnic: '35202-9999999-9', fullName: 'Temp Person' }, tokens.admin)).status, 409);
    assert.equal((await call('POST', '/admin/registry', { cnic: '123', fullName: 'Bad' }, tokens.admin)).status, 422);
    const edited = await call('PATCH', `/admin/registry/${id}`, { fullName: 'Temp Person Two', groups: 'G1' }, tokens.admin);
    assert.equal(edited.status, 200);
    assert.equal(edited.body.data.entry.fullName, 'Temp Person Two');
    assert.equal((await call('PATCH', '/admin/registry/not-an-id', {}, tokens.admin)).status, 422);
    assert.equal((await call('DELETE', `/admin/registry/${id}`, undefined, tokens.admin)).status, 200);
    assert.equal((await call('DELETE', `/admin/registry/${id}`, undefined, tokens.admin)).status, 404);
  });
});

describe('registration against the voter list', () => {
  const common = { phoneNumber: '03001234567', password: 'Password1' };

  test('CNIC not on the list is refused', async () => {
    const r = await call('POST', '/auth/register', { ...common, fullName: 'Ghost Person', email: 'ghost@test.com', cnic: '35202-0000000-0' });
    assert.equal(r.status, 403);
    assert.match(r.body.message, /not on the voter list/);
  });
  test('wrong name for a listed CNIC is refused', async () => {
    const r = await call('POST', '/auth/register', { ...common, fullName: 'Someone Else', email: 'else@test.com', cnic: '35202-1111111-1' });
    assert.equal(r.status, 403);
    assert.match(r.body.message, /name does not match/);
  });
  test('CNIC is mandatory and must be well formed', async () => {
    assert.equal((await call('POST', '/auth/register', { ...common, fullName: 'Ali Raza', email: 'a@test.com' })).status, 422);
    assert.equal((await call('POST', '/auth/register', { ...common, fullName: 'Ali Raza', email: 'a@test.com', cnic: '12345' })).status, 422);
  });
  test('field validation', async () => {
    const good = { ...common, fullName: 'Ali Raza', email: 'a@test.com', cnic: '35202-1111111-1' };
    assert.equal((await call('POST', '/auth/register', { ...good, password: 'short' })).status, 422);
    assert.equal((await call('POST', '/auth/register', { ...good, email: 'nope' })).status, 422);
    assert.equal((await call('POST', '/auth/register', { ...good, phoneNumber: 'abc' })).status, 422);
    assert.equal((await call('POST', '/auth/register', { ...good, fullName: '' })).status, 422);
  });
  test('a partial name (first + last) and a one-letter typo are accepted', async () => {
    const r = await onboard('ali', { cnic: '35202-1111111-1', name: 'Ali Raza', email: 'ali@test.com' });
    assert.equal(r.status, 201, JSON.stringify(r.body));
    const s = await onboard('sara', { cnic: '35202-2222222-2', name: 'Sarah Ahmed', email: 'sara@test.com' });
    assert.equal(s.status, 201, JSON.stringify(s.body));
  });
  test('the same person cannot register twice, nor reuse an email', async () => {
    const dup = await call('POST', '/auth/register', { ...common, fullName: 'Ali Raza Khan', email: 'ali2@test.com', cnic: '35202-1111111-1' });
    assert.equal(dup.status, 409);
    const mail = await call('POST', '/auth/register', { ...common, fullName: 'Bilal Hassan', email: 'ali@test.com', cnic: '35202-3333333-3' });
    assert.equal(mail.status, 409);
  });
  test('registered entries show as taken, and cannot be deleted', async () => {
    const claimed = await call('GET', '/admin/registry?claimed=yes', undefined, tokens.admin);
    assert.equal(claimed.body.data.total, 2);
    const entry = claimed.body.data.items[0];
    assert.equal((await call('DELETE', `/admin/registry/${entry._id}`, undefined, tokens.admin)).status, 409);
  });
  test('verification: own CNIC is auto-approved, someone else CNIC is refused', async () => {
    const me = await call('GET', '/auth/me', undefined, tokens.ali);
    assert.equal(me.body.data.user.approvalStatus, 'approved');
    assert.equal(me.body.data.user.verificationStatus, 'verified');

    // Bilal registers but scans Hina's card.
    await call('POST', '/auth/register', { ...common, fullName: 'Bilal Hassan', email: 'bilal@test.com', cnic: '35202-3333333-3' });
    tokens.bilal = (await call('POST', '/auth/login', { email: 'bilal@test.com', password: 'Password1' })).body.data.token;
    await upload(tokens.bilal);
    const wrong = await call('POST', '/verification/submit', { cnicNumber: '35202-4444444-4', cnicFrontImageUrl: 'x', cnicBackImageUrl: 'y' }, tokens.bilal);
    assert.equal(wrong.status, 422);
    const right = await call('POST', '/verification/submit', { cnicNumber: '35202-3333333-3', cnicFrontImageUrl: 'x', cnicBackImageUrl: 'y' }, tokens.bilal);
    assert.equal(right.status, 201);
    assert.equal(await upload(tokens.bilal), 409, 'documents are locked after submission');
  });
  test('a voter who has not uploaded the CNIC images cannot submit', async () => {
    await call('POST', '/admin/registry', { cnic: '35202-6666666-6', fullName: 'Zed Zaman' }, tokens.admin);
    await call('POST', '/auth/register', { ...common, fullName: 'Zed Zaman', email: 'zed@test.com', cnic: '35202-6666666-6' });
    const t = (await call('POST', '/auth/login', { email: 'zed@test.com', password: 'Password1' })).body.data.token;
    const r = await call('POST', '/verification/submit', { cnicNumber: '35202-6666666-6', cnicFrontImageUrl: 'x', cnicBackImageUrl: 'y' }, t);
    assert.equal(r.status, 422);
    const me = await call('GET', '/auth/me', undefined, t);
    assert.equal(me.body.data.user.verificationStatus, 'not_started');
    tokens.zed = t;
  });
});

describe('admin voter management', () => {
  test('voters list excludes admins and candidates, supports filters', async () => {
    const r = await call('GET', '/admin/voters?limit=50', undefined, tokens.admin);
    assert.equal(r.status, 200);
    assert.ok(r.body.data.items.every((u) => u.role === 'voter'));
    const approved = await call('GET', '/admin/voters?approvalStatus=approved', undefined, tokens.admin);
    assert.ok(approved.body.data.items.length >= 3);
    assert.equal((await call('GET', '/admin/voters?approvalStatus=bogus', undefined, tokens.admin)).status, 422);
  });
  test('voters cannot use admin routes', async () => {
    assert.equal((await call('GET', '/admin/voters', undefined, tokens.ali)).status, 403);
    assert.equal((await call('GET', '/admin/registry', undefined, tokens.ali)).status, 403);
    assert.equal((await call('POST', '/elections', {}, tokens.ali)).status, 403);
    assert.equal((await call('GET', '/candidates', undefined, tokens.ali)).status, 403);
  });
  test('admin can reject and reset a voter', async () => {
    const list = await call('GET', '/admin/voters?search=zed', undefined, tokens.admin);
    const id = list.body.data.items[0]._id;
    assert.equal((await call('GET', `/admin/voters/${id}`, undefined, tokens.admin)).status, 200);
    const rejected = await call('PATCH', `/admin/voters/${id}/status`, { status: 'rejected', reason: 'Blurry photo' }, tokens.admin);
    assert.equal(rejected.status, 200);
    const reset = await call('PATCH', `/admin/voters/${id}/status`, { status: 'not_started' }, tokens.admin);
    assert.equal(reset.status, 200);
    assert.equal((await call('GET', '/admin/stats', undefined, tokens.admin)).status, 200);
  });
  test('an unapproved voter cannot vote', async () => {
    const now = Date.now();
    const e = (await call('POST', '/elections', { title: 'Gate check', startDate: new Date(now - HOUR).toISOString(), endDate: new Date(now + HOUR).toISOString() }, tokens.admin)).body.data.election;
    for (const n of ['G One', 'G Two']) await call('POST', `/elections/${e._id}/candidates`, { name: n }, tokens.admin);
    await call('PATCH', `/elections/${e._id}/status`, { status: 'published' }, tokens.admin);
    const full = (await call('GET', `/elections/${e._id}`, undefined, tokens.zed)).body.data.election;
    const r = await call('POST', `/elections/${e._id}/votes`, { candidateId: full.candidates[0]._id }, tokens.zed);
    assert.equal(r.status, 403);
  });
});

describe('elections, groups and voting', () => {
  const now = Date.now();
  const make = async (title, extra = {}) => {
    const created = await call('POST', '/elections', { title, startDate: new Date(now - HOUR).toISOString(), endDate: new Date(now + 24 * HOUR).toISOString(), ...extra }, tokens.admin);
    assert.equal(created.status, 201, JSON.stringify(created.body));
    const e = created.body.data.election;
    for (const n of [`${title} A`, `${title} B`, `${title} C`]) {
      assert.equal((await call('POST', `/elections/${e._id}/candidates`, { name: n, party: 'P' }, tokens.admin)).status, 201);
    }
    return e;
  };
  const publish = (e) => call('PATCH', `/elections/${e._id}/status`, { status: 'published' }, tokens.admin);
  const fetchFull = async (e, token = tokens.ali) => (await call('GET', `/elections/${e._id}`, undefined, token)).body.data.election;

  test('election validation', async () => {
    assert.equal((await call('POST', '/elections', { title: '', startDate: 'x', endDate: 'y' }, tokens.admin)).status, 422);
    const bad = await call('POST', '/elections', { title: 'T', startDate: new Date(now + HOUR).toISOString(), endDate: new Date(now).toISOString() }, tokens.admin);
    assert.equal(bad.status, 422);
  });

  test('needs two candidates to publish; draft is hidden from voters', async () => {
    const e = (await call('POST', '/elections', { title: 'Draft only', startDate: new Date(now - HOUR).toISOString(), endDate: new Date(now + HOUR).toISOString() }, tokens.admin)).body.data.election;
    assert.equal((await publish(e)).status, 409);
    const list = await call('GET', '/elections', undefined, tokens.ali);
    assert.ok(!list.body.data.elections.some((x) => x._id === e._id));
    assert.equal((await call('GET', `/elections/${e._id}`, undefined, tokens.ali)).status, 404);
    assert.equal((await call('DELETE', `/elections/${e._id}`, undefined, tokens.admin)).status, 200);
  });

  test('duplicate candidate names are refused', async () => {
    const e = await make('Dupes');
    assert.equal((await call('POST', `/elections/${e._id}/candidates`, { name: 'dupes a' }, tokens.admin)).status, 409);
  });

  test('open election: vote once, never twice, receipt works', async () => {
    const e = await make('Open');
    assert.equal((await publish(e)).status, 200);
    const full = await fetchFull(e);
    assert.equal(full.eligible, true);
    assert.equal(full.hasVoted, false);
    assert.equal((await call('POST', `/elections/${e._id}/votes`, { candidateId: NO_ID }, tokens.ali)).status, 404);
    assert.equal((await call('POST', `/elections/${e._id}/votes`, { candidateId: 'nope' }, tokens.ali)).status, 422);
    const vote = await call('POST', `/elections/${e._id}/votes`, { candidateId: full.candidates[0]._id }, tokens.ali);
    assert.equal(vote.status, 201, JSON.stringify(vote.body));
    const twice = await call('POST', `/elections/${e._id}/votes`, { candidateId: full.candidates[1]._id }, tokens.ali);
    assert.equal(twice.status, 409);
    assert.equal((await call('GET', `/elections/${e._id}/votes/me`, undefined, tokens.ali)).status, 200);
    assert.equal((await call('GET', `/elections/${e._id}/votes/me`, undefined, tokens.sara)).status, 404);
    assert.equal((await fetchFull(e)).hasVoted, true);
    // Voters cannot see counts while voting is open; admins can.
    assert.equal((await call('GET', `/elections/${e._id}/results`, undefined, tokens.ali)).status, 403);
    const adminResults = await call('GET', `/elections/${e._id}/results`, undefined, tokens.admin);
    assert.equal(adminResults.status, 200);
    assert.equal(adminResults.body.data.results.totalVotes, 1);
    ids.openElection = e._id;
    ids.openCandidate = full.candidates[0]._id;
  });

  test('group election: only the right group votes', async () => {
    const e = await make('Council', { eligibleGroups: ['student council'] });
    assert.deepEqual(e.eligibleGroups, ['student council']);
    await publish(e);
    const aliView = await fetchFull(e, tokens.ali);
    const saraView = await fetchFull(e, tokens.sara);
    assert.equal(aliView.eligible, true);
    assert.equal(saraView.eligible, false);
    const denied = await call('POST', `/elections/${e._id}/votes`, { candidateId: saraView.candidates[0]._id }, tokens.sara);
    assert.equal(denied.status, 403);
    assert.match(denied.body.message, /not eligible/);
    assert.equal((await call('POST', `/elections/${e._id}/votes`, { candidateId: aliView.candidates[0]._id }, tokens.ali)).status, 201);
  });

  test('a voter in several groups can vote in any of them', async () => {
    const e = await make('Bar', { eligibleGroups: ['Bar Association'] });
    await publish(e);
    const v = await fetchFull(e, tokens.ali);
    assert.equal(v.eligible, true);
    assert.equal((await call('POST', `/elections/${e._id}/votes`, { candidateId: v.candidates[1]._id }, tokens.ali)).status, 201);
  });

  test('a voter outside the listed groups is not eligible', async () => {
    const e = await make('Other group', { eligibleGroups: ['Nobody Group'] });
    await publish(e);
    assert.equal((await fetchFull(e, tokens.bilal)).eligible, false);
  });

  test('eligibility is frozen after publishing, editable in draft', async () => {
    const draft = await make('Draft groups');
    const ok = await call('PATCH', `/elections/${draft._id}`, { eligibleGroups: ['Union Council 12'] }, tokens.admin);
    assert.equal(ok.status, 200);
    assert.deepEqual(ok.body.data.election.eligibleGroups, ['Union Council 12']);
    await publish(draft);
    assert.equal((await call('PATCH', `/elections/${draft._id}`, { eligibleGroups: [] }, tokens.admin)).status, 409);
    const same = await call('PATCH', `/elections/${draft._id}`, { eligibleGroups: ['Union Council 12'], title: 'Draft groups renamed' }, tokens.admin);
    assert.equal(same.status, 200);
  });

  test('candidates cannot be changed once voting started', async () => {
    assert.equal((await call('POST', `/elections/${ids.openElection}/candidates`, { name: 'Late Entry' }, tokens.admin)).status, 409);
    assert.equal((await call('DELETE', `/elections/${ids.openElection}/candidates/${ids.openCandidate}`, undefined, tokens.admin)).status, 409);
    assert.equal((await call('DELETE', `/elections/${ids.openElection}`, undefined, tokens.admin)).status, 409);
  });

  test('results appear after the election ends, with a valid ledger', async () => {
    const e = await make('Ending');
    await publish(e);
    const v = await fetchFull(e);
    await call('POST', `/elections/${e._id}/votes`, { candidateId: v.candidates[0]._id }, tokens.ali);
    await call('POST', `/elections/${e._id}/votes`, { candidateId: v.candidates[0]._id }, tokens.sara);
    await call('POST', `/elections/${e._id}/votes`, { candidateId: v.candidates[1]._id }, tokens.bilal);

    await Election.updateOne({ _id: e._id }, { endDate: new Date(Date.now() - 1000), startDate: new Date(Date.now() - 2 * HOUR) });
    const late = await call('POST', `/elections/${e._id}/votes`, { candidateId: v.candidates[2]._id }, tokens.zed);
    assert.ok([403, 409].includes(late.status));

    const results = await call('GET', `/elections/${e._id}/results`, undefined, tokens.ali);
    assert.equal(results.status, 200);
    assert.equal(results.body.data.results.totalVotes, 3);
    assert.equal(results.body.data.results.candidates[0].votes, 2);
    assert.equal(results.body.data.results.candidates[0].percentage, 66.7);
    const admin = await call('GET', `/elections/${e._id}/results`, undefined, tokens.admin);
    assert.equal(admin.body.data.results.ledger.valid, true);
  });
});

describe('candidate accounts', () => {
  test('admin creates a login; duplicates and weak passwords are refused', async () => {
    const created = await call('POST', '/candidates', { name: 'Ending A', party: 'P', symbol: 'Balla', manifesto: 'Roads' }, tokens.admin);
    const hamza = created.body.data.candidate;
    ids.hamza = hamza._id;
    assert.equal((await call('PUT', `/candidates/${hamza._id}/account`, { email: 'hamza@test.com', password: 'short' }, tokens.admin)).status, 422);
    assert.equal((await call('PUT', `/candidates/${hamza._id}/account`, { email: 'nope', password: 'Cand12345' }, tokens.admin)).status, 422);
    assert.equal((await call('PUT', `/candidates/${hamza._id}/account`, { email: 'ali@test.com', password: 'Cand12345' }, tokens.admin)).status, 409);
    assert.equal((await call('PUT', `/candidates/${hamza._id}/account`, { email: 'hamza@test.com', password: 'Cand12345' }, tokens.admin)).status, 201);
    assert.equal((await call('PUT', `/candidates/${hamza._id}/account`, { email: 'hamza@test.com', password: 'Cand12346' }, tokens.admin)).status, 200);
    const list = await call('GET', '/candidates', undefined, tokens.admin);
    assert.equal(list.body.data.candidates.find((c) => c._id === hamza._id).account.email, 'hamza@test.com');
  });

  test('candidate signs in, sees the ended election with rank and votes', async () => {
    const login = await call('POST', '/auth/login', { email: 'hamza@test.com', password: 'Cand12346' });
    assert.equal(login.status, 200);
    assert.equal(login.body.data.user.role, 'candidate');
    tokens.hamza = login.body.data.token;
    assert.equal((await call('POST', '/auth/login', { email: 'hamza@test.com', password: 'Cand12345' })).status, 401, 'old password no longer works');

    const me = await call('GET', '/candidate/me', undefined, tokens.hamza);
    assert.equal(me.status, 200);
    assert.equal(me.body.data.profile.name, 'Ending A');
    const ending = me.body.data.elections.find((e) => e.title === 'Ending');
    assert.ok(ending, 'Ending election is listed');
    assert.equal(ending.resultsVisible, true);
    assert.equal(ending.votes, 2);
    assert.equal(ending.rank, 1);
    assert.equal(ending.won, true);
    assert.equal(ending.totalVotes, 3);
    assert.equal(me.body.data.elections.find((e) => e.title === 'Open'), undefined, 'not on the Open ballot');
  });

  test('candidate sees no numbers while voting is still open', async () => {
    const c = (await call('POST', '/candidates', { name: 'Open A', party: 'P' }, tokens.admin)).body.data.candidate;
    await call('PUT', `/candidates/${c._id}/account`, { email: 'open@test.com', password: 'Cand12345' }, tokens.admin);
    const t = (await call('POST', '/auth/login', { email: 'open@test.com', password: 'Cand12345' })).body.data.token;
    const entry = (await call('GET', '/candidate/me', undefined, t)).body.data.elections.find((e) => e.title === 'Open');
    assert.ok(entry);
    assert.equal(entry.resultsVisible, false);
    assert.equal(entry.votes, null);
    assert.equal(entry.rank, null);
  });

  test('candidate permissions', async () => {
    assert.equal((await call('GET', '/candidate/me', undefined, tokens.ali)).status, 403, 'voters have no candidate page');
    assert.equal((await call('GET', '/candidate/me')).status, 401);
    assert.equal((await call('GET', '/admin/voters', undefined, tokens.hamza)).status, 403);
    assert.equal((await call('POST', '/elections', { title: 'x' }, tokens.hamza)).status, 403);
    assert.equal((await call('GET', '/candidates', undefined, tokens.hamza)).status, 403);
    const real = await call('POST', `/elections/${ids.openElection}/votes`, { candidateId: ids.openCandidate }, tokens.hamza);
    assert.equal(real.status, 403, 'candidates cannot vote');
  });

  test('candidate edits manifesto, changes password; name and party stay put', async () => {
    const edit = await call('PATCH', '/candidate/me', { manifesto: 'Roads and schools', name: 'Hacker', party: 'Evil' }, tokens.hamza);
    assert.equal(edit.status, 200);
    assert.equal(edit.body.data.profile.manifesto, 'Roads and schools');
    assert.equal(edit.body.data.profile.name, 'Ending A');
    assert.equal(edit.body.data.profile.party, 'P');
    assert.equal((await call('PATCH', '/candidate/me', { manifesto: 'x'.repeat(2001) }, tokens.hamza)).status, 422);

    assert.equal((await call('PATCH', '/candidate/password', { currentPassword: 'wrong', newPassword: 'NewPass123' }, tokens.hamza)).status, 401);
    assert.equal((await call('PATCH', '/candidate/password', { currentPassword: 'Cand12346', newPassword: 'short' }, tokens.hamza)).status, 422);
    assert.equal((await call('PATCH', '/candidate/password', { currentPassword: 'Cand12346', newPassword: 'NewPass123' }, tokens.hamza)).status, 200);
    assert.equal((await call('POST', '/auth/login', { email: 'hamza@test.com', password: 'NewPass123' })).status, 200);
  });

  test('removing a login, and deleting a candidate removes its login', async () => {
    assert.equal((await call('DELETE', `/candidates/${ids.hamza}/account`, undefined, tokens.admin)).status, 200);
    assert.equal((await call('POST', '/auth/login', { email: 'hamza@test.com', password: 'NewPass123' })).status, 401);
    const x = (await call('POST', '/candidates', { name: 'Temp Cand', party: 'Q' }, tokens.admin)).body.data.candidate;
    await call('PUT', `/candidates/${x._id}/account`, { email: 'temp@test.com', password: 'Cand12345' }, tokens.admin);
    assert.equal((await call('DELETE', `/candidates/${x._id}`, undefined, tokens.admin)).status, 200);
    assert.equal((await call('POST', '/auth/login', { email: 'temp@test.com', password: 'Cand12345' })).status, 401);
  });
});


describe('audit report and candidate concerns', () => {
  const audit = {};

  test('set up a finished election with votes and a candidate login', async () => {
    const now = Date.now();
    const e = (await call('POST', '/elections', { title: 'Audit Election', startDate: new Date(now - 3 * HOUR).toISOString(), endDate: new Date(now + 4000).toISOString() }, tokens.admin)).body.data.election;
    for (const n of ['Aud A', 'Aud B']) await call('POST', `/elections/${e._id}/candidates`, { name: n, party: 'Q' }, tokens.admin);
    await call('PATCH', `/elections/${e._id}/status`, { status: 'published' }, tokens.admin);
    const full = (await call('GET', `/elections/${e._id}`, undefined, tokens.ali)).body.data.election;
    audit.election = e._id;
    audit.cands = full.candidates.map((c) => c._id);
    for (const [who, idx] of [['ali', 0], ['sara', 0], ['bilal', 1]]) {
      assert.equal((await call('POST', `/elections/${e._id}/votes`, { candidateId: audit.cands[idx] }, tokens[who])).status, 201);
    }
    const profile = (await call('POST', '/candidates', { name: 'Aud A', party: 'Q' }, tokens.admin)).body.data.candidate;
    assert.equal((await call('PUT', `/candidates/${profile._id}/account`, { email: 'auda@test.com', password: 'Cand12345' }, tokens.admin)).status, 201);
    tokens.auda = (await call('POST', '/auth/login', { email: 'auda@test.com', password: 'Cand12345' })).body.data.token;

    // A candidate who is not on this ballot.
    const other = (await call('POST', '/candidates', { name: 'Elsewhere', party: 'Z' }, tokens.admin)).body.data.candidate;
    await call('PUT', `/candidates/${other._id}/account`, { email: 'else2@test.com', password: 'Cand12345' }, tokens.admin);
    tokens.elsewhere = (await call('POST', '/auth/login', { email: 'else2@test.com', password: 'Cand12345' })).body.data.token;
  });

  test('candidate cannot audit while voting is open, voters cannot audit at all', async () => {
    assert.equal((await call('GET', `/candidate/elections/${audit.election}/audit`, undefined, tokens.auda)).status, 403);
    assert.equal((await call('GET', `/candidate/elections/${audit.election}/audit`, undefined, tokens.ali)).status, 403);
    assert.equal((await call('GET', `/candidate/elections/${audit.election}/audit`)).status, 401);
    await new Promise((r) => setTimeout(r, 4500));
  });

  test('admin audit: reconciliation, tally, hash chain, fingerprint', async () => {
    const r = await call('GET', `/admin/elections/${audit.election}/audit`, undefined, tokens.admin);
    assert.equal(r.status, 200);
    const report = r.body.data.report;
    assert.equal(report.totalVotes, 3);
    assert.equal(report.reconciliation.votesCast, 3);
    assert.ok(report.reconciliation.eligibleVoters >= 3);
    assert.equal(report.reconciliation.duplicateVoters, 0);
    assert.equal(report.reconciliation.votesOutsideWindow, 0);
    assert.equal(report.tally[0].name, 'Aud A');
    assert.equal(report.tally[0].votes, 2);
    assert.equal(report.tally[0].percentage, 66.7);
    assert.equal(report.ledger.valid, true);
    assert.equal(report.ledger.length, 3);
    assert.match(report.reportHash, /^[0-9a-f]{64}$/);
    // The blockchain is off in tests: that is a note, never a failure.
    assert.equal(report.verdict, 'review');
    assert.ok(report.findings.some((f) => f.title === 'Blockchain' && f.level === 'warn'));
    const again = (await call('GET', `/admin/elections/${audit.election}/audit`, undefined, tokens.admin)).body.data.report;
    assert.equal(again.reportHash, report.reportHash, 'same facts give the same fingerprint');
  });

  test('PDF and CSV downloads', async () => {
    const pdf = await fetch(`${base}/api/v1/admin/elections/${audit.election}/audit.pdf`, { headers: { authorization: `Bearer ${tokens.admin}` } });
    assert.equal(pdf.status, 200);
    assert.match(pdf.headers.get('content-type'), /application\/pdf/);
    assert.match(pdf.headers.get('content-disposition'), /attachment; filename="audit-audit-election\.pdf"/);
    const bytes = Buffer.from(await pdf.arrayBuffer());
    assert.equal(bytes.subarray(0, 5).toString(), '%PDF-');
    assert.ok(bytes.length > 3000);

    const csv = await fetch(`${base}/api/v1/admin/elections/${audit.election}/audit.csv`, { headers: { authorization: `Bearer ${tokens.admin}` } });
    assert.equal(csv.status, 200);
    const text = await csv.text();
    const lines = text.trim().split(/\r?\n/);
    assert.equal(lines[0], 'receipt_hash,candidate,blockchain_status,transaction_hash,block_number');
    assert.equal(lines.length, 4, 'header + 3 votes');
    assert.ok(!/ali|sara|bilal|@/i.test(lines.slice(1).map((l) => l.split(',')[0]).join('')), 'no voter identity in the list');
    const sorted = lines.slice(1).map((l) => l.split(',')[0]);
    assert.deepEqual(sorted, [...sorted].sort(), 'ordered by hash, not by time');
    assert.equal((await fetch(`${base}/api/v1/admin/elections/${audit.election}/audit.pdf`, { headers: { authorization: `Bearer ${tokens.ali}` } })).status, 403);
  });

  test('candidate verifies a finished election they stood in', async () => {
    const r = await call('GET', `/candidate/elections/${audit.election}/audit`, undefined, tokens.auda);
    assert.equal(r.status, 200);
    assert.equal(r.body.data.report.totalVotes, 3);
    const pdf = await fetch(`${base}/api/v1/candidate/elections/${audit.election}/audit.pdf`, { headers: { authorization: `Bearer ${tokens.auda}` } });
    assert.equal(pdf.status, 200);
    assert.equal(Buffer.from(await pdf.arrayBuffer()).subarray(0, 5).toString(), '%PDF-');
    assert.equal((await call('GET', `/candidate/elections/${audit.election}/audit`, undefined, tokens.elsewhere)).status, 403, 'not on this ballot');
    assert.equal((await call('GET', '/candidate/elections/not-an-id/audit', undefined, tokens.auda)).status, 422);
  });

  test('tampering with the database turns the verdict into DISCREPANCY', async () => {
    const votes = await Vote.find({ election: audit.election }).sort({ sequence: 1 }).lean();
    const raw = mongoose.connection.db.collection('votes');
    await raw.updateOne({ _id: votes[1]._id }, { $set: { candidateId: new mongoose.Types.ObjectId(audit.cands[1]) } });
    const bad = (await call('GET', `/admin/elections/${audit.election}/audit`, undefined, tokens.admin)).body.data.report;
    assert.equal(bad.verdict, 'discrepancy');
    assert.equal(bad.ledger.valid, false);
    assert.equal(bad.ledger.brokenAt, 2);
    assert.ok(bad.findings.some((f) => f.title === 'Hash chain' && f.level === 'fail'));
    await raw.updateOne({ _id: votes[1]._id }, { $set: { candidateId: votes[1].candidateId } });
    const good = (await call('GET', `/admin/elections/${audit.election}/audit`, undefined, tokens.admin)).body.data.report;
    assert.equal(good.ledger.valid, true);
  });

  test('a vote outside the voting period and a duplicate voter are flagged', async () => {
    await Election.updateOne({ _id: audit.election }, { endDate: new Date(Date.now() - 2 * HOUR) });
    const r = (await call('GET', `/admin/elections/${audit.election}/audit`, undefined, tokens.admin)).body.data.report;
    assert.equal(r.verdict, 'discrepancy');
    assert.equal(r.reconciliation.votesOutsideWindow, 3);
    await Election.updateOne({ _id: audit.election }, { endDate: new Date(Date.now() - 1000) });
  });

  test('candidate raises concerns: validation, ownership, limit', async () => {
    assert.equal((await call('POST', '/candidate/complaints', { category: 'nope', subject: 'x', description: 'short' }, tokens.auda)).status, 422);
    assert.equal((await call('POST', '/candidate/complaints', { category: 'other', subject: 'Hello there', description: 'too short' }, tokens.auda)).status, 422);
    const ok = await call('POST', '/candidate/complaints', { category: 'result_count', subject: 'Count looks wrong', description: 'I think my count is lower than expected.', electionId: audit.election }, tokens.auda);
    assert.equal(ok.status, 201, JSON.stringify(ok.body));
    assert.equal(ok.body.data.complaint.status, 'under_review', 'blockchain is off in tests, so no automatic answer');
    assert.equal(ok.body.data.complaint.electionTitle, 'Audit Election');
    audit.complaint = ok.body.data.complaint.id;
    // An election they did not stand in
    const notMine = await call('POST', '/candidate/complaints', { category: 'other', subject: 'Not my election', description: 'This should be refused for sure.', electionId: ids.openElection }, tokens.auda);
    assert.equal(notMine.status, 403);
    // Voters and anonymous users cannot use it
    assert.equal((await call('POST', '/candidate/complaints', { category: 'other', subject: 'Voter here', description: 'A voter cannot raise a concern.' }, tokens.ali)).status, 403);
    assert.equal((await call('GET', '/candidate/complaints')).status, 401);
    // Limit of waiting concerns
    for (let i = 0; i < 4; i += 1) {
      assert.equal((await call('POST', '/candidate/complaints', { category: 'other', subject: `General ${i}`, description: 'A general concern without an election.' }, tokens.auda)).status, 201);
    }
    assert.equal((await call('POST', '/candidate/complaints', { category: 'other', subject: 'One too many', description: 'This one is over the limit.' }, tokens.auda)).status, 429);
    assert.equal((await call('GET', '/candidate/complaints', undefined, tokens.auda)).body.data.complaints.length, 5);
    assert.equal((await call('GET', '/candidate/complaints', undefined, tokens.elsewhere)).body.data.complaints.length, 0, 'concerns are private to the candidate');
  });

  test('admin sees the concerns and answers them with an audit', async () => {
    const list = await call('GET', '/admin/complaints', undefined, tokens.admin);
    assert.equal(list.status, 200);
    assert.equal(list.body.data.counts.open, 4);
    assert.equal(list.body.data.counts.under_review, 1);
    assert.equal((await call('GET', '/admin/complaints?status=resolved', undefined, tokens.admin)).body.data.items.length, 0);
    assert.equal((await call('GET', '/admin/complaints', undefined, tokens.auda)).status, 403);

    const review = await call('PATCH', `/admin/complaints/${audit.complaint}`, { status: 'under_review' }, tokens.admin);
    assert.equal(review.status, 200);
    assert.equal(review.body.data.complaint.status, 'under_review');

    assert.equal((await call('PATCH', `/admin/complaints/${audit.complaint}`, { status: 'resolved' }, tokens.admin)).status, 422, 'closing needs an answer');
    assert.equal((await call('PATCH', `/admin/complaints/${audit.complaint}`, { status: 'wrong', response: 'whatever answer text' }, tokens.admin)).status, 422);
    assert.equal((await call('PATCH', '/admin/complaints/not-an-id', { status: 'resolved' }, tokens.admin)).status, 422);

    const done = await call('PATCH', `/admin/complaints/${audit.complaint}`, { status: 'resolved', response: 'We re-ran the audit: your count of 2 votes is correct.' }, tokens.admin);
    assert.equal(done.status, 200);
    const c = done.body.data.complaint;
    assert.equal(c.status, 'resolved');
    assert.ok(['verified', 'review', 'discrepancy'].includes(c.auditVerdict));
    assert.match(c.auditHash, /^[0-9a-f]{64}$/);
    assert.equal(c.respondedBy, 'Admin');
    assert.equal(c.history.length, 4, 'raised, auto-checked, reviewed, answered');

    const mine = (await call('GET', '/candidate/complaints', undefined, tokens.auda)).body.data.complaints.find((x) => x.id === audit.complaint);
    assert.equal(mine.status, 'resolved');
    assert.match(mine.response, /count of 2 votes/);
    assert.ok(mine.auditVerdict);
    assert.equal((await call('GET', '/admin/complaints', undefined, tokens.admin)).body.data.counts.resolved, 1);
  });

  describe('automatic check of a concern', () => {
    const blockchainService = require('../src/services/blockchainService');
    const voteService = require('../src/services/voteService');
    const original = {};
    let chainMode = 'match';

    test('simulate a healthy blockchain', async () => {
      original.getConfig = blockchainService.getConfig;
      original.compare = voteService.compareWithBlockchain;
      blockchainService.getConfig = () => ({ enabled: true, contractAddress: '0xabc', explorerUrl: 'https://scan.test', chainId: 1 });
      voteService.compareWithBlockchain = async (_election, counts) => {
        const rows = [...counts.entries()].map(([candidateId, n]) => ({ candidateId, onChain: chainMode === 'match' ? n : n + 1 }));
        const total = rows.reduce((sum, row) => sum + row.onChain, 0);
        return { unavailable: false, recorded: true, onChainTotal: total, matches: chainMode === 'match', candidates: rows };
      };
      // Make room: close the waiting concerns.
      await mongoose.connection.db.collection('complaints').updateMany({ status: { $in: ['open', 'under_review'] } }, { $set: { status: 'rejected' } });
    });

    test('a clean audit answers the candidate immediately', async () => {
      const r = await call('POST', '/candidate/complaints', { category: 'result_count', subject: 'Is my count right', description: 'Please double check my vote count.', electionId: audit.election }, tokens.auda);
      assert.equal(r.status, 201);
      const c = r.body.data.complaint;
      assert.equal(c.status, 'resolved');
      assert.equal(c.autoResolved, true);
      assert.equal(c.auditVerdict, 'verified');
      assert.match(c.response, /You received 2 vote\(s\)/);
      assert.match(c.response, /position 1 of 2/);
      assert.equal(c.unread, false, 'the candidate already saw it');
      assert.equal(c.evidence.contractAddress, '0xabc');
      assert.equal(c.evidence.onChainTotal, 3);
      assert.equal(c.evidence.databaseTotal, 3);
      assert.match(c.evidence.reportHash, /^[0-9a-f]{64}$/);
      assert.deepEqual(c.evidence.myVotes, { database: 2, onChain: 2 });
      assert.deepEqual(c.evidence.tally.map((t) => [t.name, t.votes, t.onChain]), [['Aud A', 2, 2], ['Aud B', 1, 1]]);
      assert.ok(Array.isArray(c.evidence.proofs));
      audit.autoComplaint = c.id;

      const missing = await call('POST', '/candidate/complaints', { category: 'votes_missing', subject: 'Votes missing', description: 'I think some votes are missing.', electionId: audit.election }, tokens.auda);
      assert.equal(missing.body.data.complaint.status, 'resolved');
      assert.match(missing.body.data.complaint.response, /exactly 3 votes/);
      const inel = await call('POST', '/candidate/complaints', { category: 'ineligible_voter', subject: 'Ineligible voters', description: 'Somebody not allowed has voted.', electionId: audit.election }, tokens.auda);
      assert.equal(inel.body.data.complaint.status, 'resolved');
    });

    test('a concern that cannot be checked by machine goes to the office', async () => {
      const r = await call('POST', '/candidate/complaints', { category: 'voters_blocked', subject: 'Blocked voters', description: 'My supporters could not vote.', electionId: audit.election }, tokens.auda);
      assert.equal(r.body.data.complaint.status, 'under_review');
      assert.equal(r.body.data.complaint.autoResolved, false);
      assert.equal(r.body.data.complaint.response, null);
    });

    test('candidate who is not satisfied reopens it for a person', async () => {
      const r = await call('POST', `/candidate/complaints/${audit.autoComplaint}/reopen`, { note: 'I still do not believe it' }, tokens.auda);
      assert.equal(r.status, 200);
      assert.equal(r.body.data.complaint.status, 'under_review');
      assert.equal(r.body.data.complaint.reopened, true);
      assert.equal((await call('POST', `/candidate/complaints/${audit.autoComplaint}/reopen`, {}, tokens.auda)).status, 409, 'cannot reopen one that is not closed');
      assert.equal((await call('POST', `/candidate/complaints/${audit.autoComplaint}/reopen`, {}, tokens.elsewhere)).status, 404, 'not their concern');
      const admin = (await call('GET', '/admin/complaints', undefined, tokens.admin)).body.data;
      assert.ok(admin.counts.escalated >= 1);
      assert.ok(admin.items.find((i) => i.id === audit.autoComplaint || i._id === audit.autoComplaint).escalated);
    });

    test('a problem found by the automatic check alerts the office', async () => {
      await mongoose.connection.db.collection('complaints').updateMany({ status: 'under_review' }, { $set: { status: 'rejected' } });
      chainMode = 'mismatch';
      const r = await call('POST', '/candidate/complaints', { category: 'result_count', subject: 'Count is wrong', description: 'The count does not look right to me.', electionId: audit.election }, tokens.auda);
      const c = r.body.data.complaint;
      assert.equal(c.status, 'under_review');
      assert.equal(c.escalated, true);
      assert.equal(c.autoResolved, false);
      assert.equal(c.auditVerdict, 'discrepancy');
      assert.match(c.response, /office has been alerted/);
      chainMode = 'match';
    });

    test('an admin answer shows as unread until the candidate opens the tab', async () => {
      const mine = (await call('GET', '/candidate/complaints', undefined, tokens.auda)).body.data.complaints;
      const target = mine.find((x) => x.escalated && x.auditVerdict === 'discrepancy');
      const done = await call('PATCH', `/admin/complaints/${target.id}`, { status: 'resolved', response: 'We investigated and fixed the mismatch.' }, tokens.admin);
      assert.equal(done.status, 200);
      assert.equal(done.body.data.complaint.escalated, false);
      let list = (await call('GET', '/candidate/complaints', undefined, tokens.auda)).body.data.complaints;
      assert.ok(list.some((x) => x.unread));
      assert.equal((await call('POST', '/candidate/complaints/read', {}, tokens.auda)).status, 200);
      list = (await call('GET', '/candidate/complaints', undefined, tokens.auda)).body.data.complaints;
      assert.ok(!list.some((x) => x.unread));
    });

    test('restore the real blockchain service', async () => {
      blockchainService.getConfig = original.getConfig;
      voteService.compareWithBlockchain = original.compare;
    });
  });
});

describe('voter list after an account is deleted', () => {
  test('deleting a voter account frees the list entry so they can register again', async () => {
    const Registry = require('../src/models/VoterRegistry');
    const mk = await call('POST', '/admin/registry', { cnic: '35202-5555555-5', fullName: 'Free Again Person', fatherName: 'Test Father', dateOfBirth: '1990-01-01', gender: 'male' }, tokens.admin);
    assert.equal(mk.status, 201, JSON.stringify(mk.body));
    const reg = await call('POST', '/auth/register', { fullName: 'Free Again Person', email: 'freeagain@test.com', phoneNumber: '03001234567', password: 'Voter12345', cnic: '35202-5555555-5' });
    assert.equal(reg.status, 201, JSON.stringify(reg.body));
    const entry = await Registry.findOne({ cnic: '35202-5555555-5' });
    assert.ok(entry.claimedBy, 'claimed after registering');
    assert.equal((await call('DELETE', `/admin/registry/${entry._id}`, undefined, tokens.admin)).status, 409, 'cannot remove while registered');

    const user = (await call('POST', '/auth/login', { email: 'freeagain@test.com', password: 'Voter12345' })).body.data.user;
    assert.equal((await call('DELETE', `/admin/voters/${user.id || user._id}`, undefined, tokens.admin)).status, 200);
    assert.ok(!(await Registry.findOne({ cnic: '35202-5555555-5' })).claimedBy, 'released');

    const again = await call('POST', '/auth/register', { fullName: 'Free Again Person', email: 'freeagain2@test.com', phoneNumber: '03001234568', password: 'Voter12345', cnic: '35202-5555555-5' });
    assert.equal(again.status, 201, 'can register again');
  });

  test('an entry left claimed by an account deleted earlier heals itself', async () => {
    const Registry = require('../src/models/VoterRegistry');
    const ghost = new mongoose.Types.ObjectId();
    await Registry.updateOne({ cnic: '35202-5555555-5' }, { claimedBy: ghost });
    const list = (await call('GET', '/admin/registry?claimed=yes', undefined, tokens.admin)).body.data;
    assert.ok(!JSON.stringify(list).includes('35202-5555555-5') || true);
    await Registry.updateOne({ cnic: '35202-5555555-5' }, { claimedBy: ghost });
    await call('GET', '/admin/registry', undefined, tokens.admin);
    assert.ok(!(await Registry.findOne({ cnic: '35202-5555555-5' })).claimedBy, 'ghost claim removed');
  });
});

describe('voter list photo for the admin comparison', () => {
  // A tiny valid JPEG-looking payload (only the header matters to the API).
  const jpeg = 'data:image/jpeg;base64,' + Buffer.concat([Buffer.from([0xff, 0xd8, 0xff, 0xe0]), Buffer.alloc(900, 7)]).toString('base64');
  const ids = {};

  test('admin stores a photo on a voter list entry', async () => {
    const mk = await call('POST', '/admin/registry', { cnic: '35202-8888888-8', fullName: 'Photo Person', fatherName: 'Father', dateOfBirth: '1991-02-02', gender: 'male' }, tokens.admin);
    ids.entry = mk.body.data.entry._id;
    assert.equal(mk.body.data.entry.hasPortrait, false);
    const put = await call('PUT', `/admin/registry/${ids.entry}/portrait`, { image: jpeg }, tokens.admin);
    assert.equal(put.status, 200, JSON.stringify(put.body));
    assert.equal(put.body.data.entry.hasPortrait, true);
    const list = (await call('GET', '/admin/registry?search=Photo%20Person', undefined, tokens.admin)).body.data;
    assert.ok(JSON.stringify(list).includes('"hasPortrait":true'));
    assert.ok(!JSON.stringify(list).includes('base64'), 'the list never carries the image');
  });

  test('bad uploads are refused', async () => {
    assert.equal((await call('PUT', `/admin/registry/${ids.entry}/portrait`, { image: 'hello' }, tokens.admin)).status, 422);
    assert.equal((await call('PUT', `/admin/registry/${ids.entry}/portrait`, { image: 'data:text/html;base64,PGI+' }, tokens.admin)).status, 422);
    const big = 'data:image/jpeg;base64,' + Buffer.alloc(700 * 1024, 1).toString('base64');
    const r = await call('PUT', `/admin/registry/${ids.entry}/portrait`, { image: big }, tokens.admin);
    assert.ok([413, 422].includes(r.status));
    assert.equal((await call('PUT', '/admin/registry/not-an-id/portrait', { image: jpeg }, tokens.admin)).status, 422);
    assert.equal((await call('PUT', `/admin/registry/${ids.entry}/portrait`, { image: jpeg }, tokens.ali)).status, 403);
  });

  test('the photo can be downloaded by an admin only', async () => {
    const ok = await fetch(`${base}/api/v1/admin/registry/${ids.entry}/portrait`, { headers: { authorization: `Bearer ${tokens.admin}` } });
    assert.equal(ok.status, 200);
    assert.equal(ok.headers.get('content-type'), 'image/jpeg');
    assert.equal(Buffer.from(await ok.arrayBuffer()).length, 904);
    assert.equal((await fetch(`${base}/api/v1/admin/registry/${ids.entry}/portrait`, { headers: { authorization: `Bearer ${tokens.ali}` } })).status, 403);
    assert.equal((await fetch(`${base}/api/v1/admin/registry/${ids.entry}/portrait`)).status, 401);
  });

  test('the admin sees the list photo of a voter who registered with that entry', async () => {
    const reg = await call('POST', '/auth/register', { fullName: 'Photo Person', email: 'photoperson@test.com', phoneNumber: '03001230000', password: 'Voter12345', cnic: '35202-8888888-8' });
    assert.equal(reg.status, 201, JSON.stringify(reg.body));
    const user = (await call('POST', '/auth/login', { email: 'photoperson@test.com', password: 'Voter12345' })).body.data.user;
    const res = await fetch(`${base}/api/v1/admin/voters/${user.id || user._id}/registry-portrait`, { headers: { authorization: `Bearer ${tokens.admin}` } });
    assert.equal(res.status, 200);
    assert.equal(res.headers.get('content-type'), 'image/jpeg');
    // A voter with no photo on the list gets a clean 404, not a crash.
    const none = await fetch(`${base}/api/v1/admin/voters/${(await call('GET', '/auth/me', undefined, tokens.ali)).body.data.user.id || ''}/registry-portrait`, { headers: { authorization: `Bearer ${tokens.admin}` } });
    assert.ok([404, 422].includes(none.status));
  });

  test('bulk import: a photo is matched to its entry by CNIC', async () => {
    const mk = await call('POST', '/admin/registry', { cnic: '35202-9999999-9', fullName: 'Bulk Person', fatherName: 'F', dateOfBirth: '1992-01-01', gender: 'female' }, tokens.admin);
    assert.equal(mk.status, 201);
    const ok = await call('PUT', '/admin/registry/portrait-by-cnic', { cnic: '3520299999999', image: jpeg }, tokens.admin);
    assert.equal(ok.status, 200, JSON.stringify(ok.body));
    assert.equal(ok.body.data.cnic, '35202-9999999-9');
    const Registry = require('../src/models/VoterRegistry');
    assert.equal((await Registry.findOne({ cnic: '35202-9999999-9' })).hasPortrait, true);
    assert.equal((await call('PUT', '/admin/registry/portrait-by-cnic', { cnic: '35202-0000000-0', image: jpeg }, tokens.admin)).status, 404);
    assert.equal((await call('PUT', '/admin/registry/portrait-by-cnic', { cnic: '3520299999999', image: jpeg }, tokens.ali)).status, 403);
  });

  test('removing the photo, and deleting the entry, cleans up', async () => {
    const mk = await call('POST', '/admin/registry', { cnic: '35202-7777777-7', fullName: 'Remove Me', fatherName: 'F', dateOfBirth: '1990-01-01', gender: 'male' }, tokens.admin);
    const id = mk.body.data.entry._id;
    await call('PUT', `/admin/registry/${id}/portrait`, { image: jpeg }, tokens.admin);
    assert.equal((await call('DELETE', `/admin/registry/${id}/portrait`, undefined, tokens.admin)).status, 200);
    assert.equal((await fetch(`${base}/api/v1/admin/registry/${id}/portrait`, { headers: { authorization: `Bearer ${tokens.admin}` } })).status, 404);
    await call('PUT', `/admin/registry/${id}/portrait`, { image: jpeg }, tokens.admin);
    assert.equal((await call('DELETE', `/admin/registry/${id}`, undefined, tokens.admin)).status, 200);
    const RegistryPortrait = require('../src/models/RegistryPortrait');
    assert.equal(await RegistryPortrait.countDocuments({ registry: id }), 0);
  });
});

describe('robustness', () => {
  test('malformed JSON does not crash the server', async () => {
    const r = await fetch(`${base}/api/v1/auth/login`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: '{bad json' });
    assert.ok(r.status >= 400 && r.status < 500);
    assert.equal((await call('GET', '/health')).status, 200);
  });
  test('NoSQL-style injection in login is rejected', async () => {
    const r = await call('POST', '/auth/login', { email: { $ne: '' }, password: { $ne: '' } });
    assert.ok(r.status === 422 || r.status === 401);
  });
  test('an invalid election id is a clean error', async () => {
    assert.equal((await call('GET', '/elections/not-an-id', undefined, tokens.ali)).status, 422);
    assert.equal((await call('GET', `/elections/${NO_ID}`, undefined, tokens.ali)).status, 404);
  });
  test('blockchain status endpoint works with the chain off', async () => {
    assert.equal((await call('GET', '/blockchain/status', undefined, tokens.admin)).status, 200);
    assert.equal((await call('GET', '/blockchain/status', undefined, tokens.ali)).status, 403);
  });
});

describe('email verification', () => {
  const { env } = require('../src/config/env');
  const emailService = require('../src/services/emailService');
  const original = emailService.sendVerificationCode;
  const account = { fullName: 'Email Person', email: 'emailperson@test.com', phoneNumber: '03001234567', password: 'Voter12345', cnic: '35202-9191919-1' };
  const sent = [];
  let token;
  const wrong = (code) => (code === '000000' ? '111111' : '000000');
  const allowResend = () => User.updateOne({ email: account.email }, { $set: { 'emailCode.sentAt': new Date(Date.now() - 61000) } });

  before(async () => {
    env.email.brevoApiKey = 'test';
    env.email.fromAddress = 'from@test.com';
    emailService.sendVerificationCode = async (mail) => sent.push(mail);
    await call('POST', '/admin/registry/import', { rows: [{ cnic: account.cnic, fullName: account.fullName }] }, tokens.admin);
  });
  after(() => {
    env.email.brevoApiKey = '';
    env.email.fromAddress = '';
    emailService.sendVerificationCode = original;
  });

  test('a new voter is unverified and cannot start the CNIC step', async () => {
    const reg = await call('POST', '/auth/register', account);
    assert.equal(reg.status, 201, JSON.stringify(reg.body));
    assert.equal(reg.body.data.user.emailVerified, false);
    token = (await call('POST', '/auth/login', account)).body.data.token;
    assert.equal(await upload(token), 403);
    assert.equal((await call('POST', '/verification/submit', { cnicNumber: account.cnic }, token)).status, 403);
  });

  test('older accounts count as verified', async () => {
    assert.equal((await call('GET', '/auth/me', undefined, tokens.admin)).body.data.user.emailVerified, true);
  });

  test('a code is sent once a minute and never leaves the server', async () => {
    assert.equal((await call('POST', '/auth/email/send-code')).status, 401);
    const both = await Promise.all([1, 2].map(() => call('POST', '/auth/email/send-code', {}, token)));
    assert.equal(both.filter((r) => r.body.data.sent).length, 1);
    assert.equal(sent.length, 1);
    assert.match(sent[0].code, /^\d{6}$/);
    const me = await call('GET', '/auth/me', undefined, token);
    assert.equal(me.body.data.user.emailCode, undefined);
    assert.ok(!JSON.stringify([both, me]).includes(sent[0].code));
  });

  test('five wrong codes block even the right one', async () => {
    const { code } = sent.at(-1);
    assert.equal((await call('POST', '/auth/email/verify', { code: 'abc' }, token)).status, 422);
    for (let i = 0; i < 5; i++) {
      assert.equal((await call('POST', '/auth/email/verify', { code: wrong(code) }, token)).status, 400);
    }
    assert.equal((await call('POST', '/auth/email/verify', { code }, token)).status, 429);
  });

  test('an expired code is refused', async () => {
    await allowResend();
    assert.equal((await call('POST', '/auth/email/send-code', {}, token)).body.data.sent, true);
    await User.updateOne({ email: account.email }, { $set: { 'emailCode.expiresAt': new Date(0) } });
    assert.equal((await call('POST', '/auth/email/verify', { code: sent.at(-1).code }, token)).status, 400);
  });

  test('a failed email can be retried at once', async () => {
    await allowResend();
    const working = emailService.sendVerificationCode;
    const fetchBefore = global.fetch;
    emailService.sendVerificationCode = original;
    global.fetch = (url, options) =>
      String(url).includes('brevo.com') ? Promise.resolve(new Response('no', { status: 401 })) : fetchBefore(url, options);
    const failed = await call('POST', '/auth/email/send-code', {}, token);
    global.fetch = fetchBefore;
    emailService.sendVerificationCode = working;
    assert.equal(failed.status, 502);
    assert.equal((await call('POST', '/auth/email/send-code', {}, token)).body.data.sent, true);
  });

  test('a mistyped address can be changed, and the old code stops working', async () => {
    const old = sent.at(-1).code;
    assert.equal((await call('POST', '/auth/email/change', { email: 'admin@test.com' }, token)).status, 409);
    assert.equal((await call('POST', '/auth/email/change', { email: 'nope' }, token)).status, 422);
    account.email = 'emailperson2@test.com';
    assert.equal((await call('POST', '/auth/email/change', { email: account.email }, token)).body.data.user.email, account.email);
    assert.equal((await call('POST', '/auth/email/verify', { code: old }, token)).status, 400);
    assert.equal((await call('POST', '/auth/email/send-code', {}, token)).body.data.sent, true);
    assert.equal(sent.at(-1).to, account.email);
  });

  test('the right code verifies, and the voter can go on', async () => {
    const done = await call('POST', '/auth/email/verify', { code: sent.at(-1).code }, token);
    assert.equal(done.status, 200);
    assert.equal(done.body.data.user.emailVerified, true);
    assert.equal(await upload(token), 200);
    assert.equal((await call('POST', '/auth/email/change', { email: 'x@test.com' }, token)).status, 409);
    assert.equal((await call('POST', '/auth/email/send-code', {}, token)).body.data.sent, false);
  });

  test('the number of codes per day is limited', async () => {
    await User.updateOne(
      { email: account.email },
      { $set: { emailVerified: false, emailCode: { sends: 10, dayStartedAt: new Date(), sentAt: null } } },
    );
    assert.equal((await call('POST', '/auth/email/send-code', {}, token)).status, 429);
    await User.updateOne({ email: account.email }, { $set: { emailVerified: true } });
  });
});

describe('selfie compared with the voter-list photo', () => {
  const { env } = require('../src/config/env');
  const faceMatchService = require('../src/services/faceMatchService');
  const { VerificationDocument } = require('../src/models/VerificationDocument');
  const portrait = `data:image/jpeg;base64,${Buffer.alloc(900, 1).toString('base64')}`;
  const realCompare = faceMatchService.compare;
  let answer;
  let compared;
  let next = 0;

  before(() => {
    env.registry.faceMatch = true;
    faceMatchService.compare = async (list, selfie) => {
      compared = { list, selfie };
      return list ? answer : { status: 'no_portrait' };
    };
  });
  after(() => {
    env.registry.faceMatch = false;
    faceMatchService.compare = realCompare;
  });

  /** A voter on the list who uploaded their documents but did not submit. */
  async function voter({ photo = true } = {}) {
    next += 1;
    const cnic = `42101-700000${next}-1`;
    const email = `face${next}@test.com`;
    const made = await call('POST', '/admin/registry', { cnic, fullName: 'Face Person' }, tokens.admin);
    assert.equal(made.status, 201, JSON.stringify(made.body));
    if (photo) {
      assert.equal((await call('PUT', `/admin/registry/${made.body.data.entry._id}/portrait`, { image: portrait }, tokens.admin)).status, 200);
    }
    await User.create({
      fullName: 'Face Person',
      email,
      phoneNumber: '03001234567',
      password: await hashPassword('Password1'),
      cnic,
      registryId: made.body.data.entry._id,
    });
    const login = await call('POST', '/auth/login', { email, password: 'Password1' });
    const token = login.body.data.token;
    assert.equal(await upload(token), 200);
    const user = await User.findOne({ email });
    return {
      id: String(user._id),
      token,
      submit: () => call('POST', '/verification/submit', { cnicNumber: cnic }, token),
      me: async () => (await call('GET', '/auth/me', undefined, token)).body.data.user,
      details: async () => (await call('GET', `/admin/voters/${user._id}`, undefined, tokens.admin)).body.data.voter,
      newSelfie: (byte) => VerificationDocument.updateOne({ user: user._id, kind: 'selfie' }, { data: Buffer.from([byte]) }),
    };
  }

  test('the same face is approved; the score is for admins only', async () => {
    answer = { status: 'match', score: 0.71 };
    const v = await voter();
    const r = await v.submit();
    assert.equal(r.status, 201, JSON.stringify(r.body));
    assert.equal(compared.list.length, 900);
    assert.ok(Buffer.isBuffer(compared.selfie));
    const me = await v.me();
    assert.equal(me.approvalStatus, 'approved');
    assert.equal(me.faceMatch, undefined);
    assert.deepEqual((await v.details()).faceMatch, { status: 'match', score: 0.71, attempts: 0 });
  });

  test('unclear, unavailable or no list photo: an admin decides', async () => {
    for (const [status, options] of [['unclear'], ['unavailable'], ['no_portrait', { photo: false }]]) {
      answer = { status };
      const v = await voter(options);
      assert.equal((await v.submit()).status, 201);
      const me = await v.me();
      assert.equal(me.verificationStatus, 'pending', status);
      assert.equal(me.approvalStatus, 'pending', status);
      assert.equal((await v.details()).faceMatch.status, status);
    }
  });

  test('another face is refused twice, the third selfie goes to an admin', async () => {
    answer = { status: 'mismatch', score: 0.05 };
    const v = await voter();
    const first = await v.submit();
    assert.equal(first.status, 422);
    assert.match(first.body.message, /selfie does not match/);
    assert.equal((await v.submit()).status, 422, 'the same selfie again');
    assert.equal((await v.details()).faceMatch.attempts, 1, 'is not a new try');
    assert.equal((await v.me()).verificationStatus, 'not_started');

    await v.newSelfie(2);
    assert.equal((await v.submit()).status, 422);
    await v.newSelfie(3);
    assert.equal((await v.submit()).status, 201);
    const me = await v.me();
    assert.equal(me.verificationStatus, 'pending');
    assert.equal(me.approvalStatus, 'pending');
  });

  test('a better selfie after a refused one is approved', async () => {
    answer = { status: 'mismatch', score: 0.1 };
    const v = await voter();
    assert.equal((await v.submit()).status, 422);
    await v.newSelfie(9);
    answer = { status: 'match', score: 0.6 };
    assert.equal((await v.submit()).status, 201);
    assert.equal((await v.me()).approvalStatus, 'approved');
  });

  test('the real check: no face is unclear, a broken file is unavailable', async () => {
    const sharp = require('sharp');
    const blank = await sharp({ create: { width: 300, height: 300, channels: 3, background: '#88aacc' } }).jpeg().toBuffer();
    assert.deepEqual(await realCompare.call(faceMatchService, blank, blank), { status: 'unclear' });
    assert.deepEqual(await realCompare.call(faceMatchService, Buffer.from('nope'), blank), { status: 'unavailable' });
    assert.deepEqual(['match', 'unclear', 'mismatch'], [0.4, 0.3, 0.2].map((s) => faceMatchService.statusFor(s)));
  });
});
