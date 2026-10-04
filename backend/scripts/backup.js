/**
 * Saves the whole database (voters, elections with candidates, votes, uploaded
 * documents, ...) to ONE file you can keep anywhere. This is the safety net for
 * the day data is deleted by mistake: the blockchain only holds hashes and
 * vote counts, not names or voters, so it cannot give that data back.
 *
 *   npm run backup                              -> backups/votechain-2026-10-04_1530.vcbak
 *   npm run backup -- --out D:\safe\today.vcbak
 *   npm run backup -- --password "a long secret"   (encrypts the file)
 *
 * The file contains password hashes, CNIC numbers and CNIC photos: keep it
 * private, and use --password (or set BACKUP_PASSWORD) so it is encrypted.
 * Uses MONGODB_URI from backend/.env or the environment.
 */
const fs = require('fs');
const path = require('path');
const mongoose = require('mongoose');
const { connectDatabase, disconnectDatabase } = require('../src/config/database');
const { pack } = require('./lib/backupFile');

function arg(name) {
  const index = process.argv.indexOf(`--${name}`);
  return index > -1 ? process.argv[index + 1] : undefined;
}

async function main() {
  await connectDatabase();

  const database = mongoose.connection.db;
  const collections = (await database.listCollections().toArray())
    .map((collection) => collection.name)
    .filter((name) => !name.startsWith('system.'));

  const data = {};
  const counts = {};
  for (const name of collections) {
    data[name] = await database.collection(name).find({}).toArray();
    counts[name] = data[name].length;
  }

  const password = arg('password') || process.env.BACKUP_PASSWORD;
  const bytes = pack(
    { format: 'votechain-backup', version: 1, createdAt: new Date().toISOString(), data },
    password,
  );

  const stamp = new Date().toISOString().slice(0, 16).replace('T', '_').replace(':', '');
  const out = arg('out') || path.join('backups', `votechain-${stamp}.vcbak`);
  fs.mkdirSync(path.dirname(path.resolve(out)), { recursive: true });
  fs.writeFileSync(out, bytes);

  console.log(`Saved ${path.resolve(out)} (${(bytes.length / 1024).toFixed(0)} KB, ${password ? 'encrypted' : 'NOT encrypted'})`);
  Object.entries(counts).forEach(([name, count]) => console.log(`  ${name}: ${count}`));
}

main()
  .catch((error) => {
    console.error(error.message || error);
    process.exitCode = 1;
  })
  .finally(disconnectDatabase);
