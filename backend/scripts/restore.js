/**
 * Puts a backup made by `npm run backup` back into the database.
 *
 * It only ADDS what is missing (matched by _id): nothing that exists now is
 * overwritten or deleted, so it is safe to run on a database that is half
 * empty. It counts first and only writes when you add --yes.
 *
 *   npm run restore -- backups\votechain-2026-10-04_1530.vcbak
 *   npm run restore -- backups\votechain-2026-10-04_1530.vcbak --password "a long secret" --yes
 *
 * After it, open the admin panel: votes cast since the backup are put back from
 * the blockchain with the "Restore votes from blockchain" button on each election.
 */
const fs = require('fs');
const mongoose = require('mongoose');
const { connectDatabase, disconnectDatabase } = require('../src/config/database');
const { unpack } = require('./lib/backupFile');

function arg(name) {
  const index = process.argv.indexOf(`--${name}`);
  return index > -1 ? process.argv[index + 1] : undefined;
}

async function main() {
  const file = process.argv[2] && !process.argv[2].startsWith('--') ? process.argv[2] : undefined;
  if (!file) throw new Error('Usage: npm run restore -- <backup file> [--password "..."] [--yes]');

  const backup = unpack(fs.readFileSync(file), arg('password') || process.env.BACKUP_PASSWORD);
  const confirmed = process.argv.includes('--yes');

  await connectDatabase();
  const database = mongoose.connection.db;

  console.log(`Backup from ${backup.createdAt}`);
  let total = 0;

  for (const [name, documents] of Object.entries(backup.data)) {
    const collection = database.collection(name);
    const ids = documents.map((document) => document._id);
    const present = ids.length
      ? new Set((await collection.find({ _id: { $in: ids } }, { projection: { _id: 1 } }).toArray()).map((d) => String(d._id)))
      : new Set();
    const missing = documents.filter((document) => !present.has(String(document._id)));

    console.log(`  ${name}: ${documents.length} in the backup, ${missing.length} missing from the database`);
    total += missing.length;

    if (confirmed && missing.length) {
      // Unordered, so one clash does not stop the rest.
      await collection.insertMany(missing, { ordered: false }).catch((error) => {
        if (error.code !== 11000 && !error.writeErrors) throw error;
      });
    }
  }

  console.log(
    confirmed
      ? `\nRestored ${total} documents.`
      : `\nNothing was written. ${total} documents would be restored: run again with --yes.`,
  );
}

main()
  .catch((error) => {
    console.error(error.message || error);
    process.exitCode = 1;
  })
  .finally(disconnectDatabase);
