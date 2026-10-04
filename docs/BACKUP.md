# Backups and recovery

Three layers, from "someone deleted a few votes" to "someone emptied the whole database".

## 1. The blockchain (votes)
Every vote is also on Ethereum Sepolia. The admin panel compares the database with the blockchain
every 5 minutes and shows a red banner naming the election when votes are missing. On the election's
Results card, **Restore votes from blockchain** rebuilds them (needs the voters and candidates to
still exist, because the blockchain only holds hashes).

## 2. Live backup database (everything, automatic)
Set `BACKUP_MONGODB_URI` on the backend (Railway) to a **second** MongoDB: another free Atlas cluster
in a different project/account (best), or a MongoDB service added to the Railway project.

Every minute the app:
* copies new or changed voters, elections (with candidates), votes and identity photos to the backup,
* removes from the backup whatever the **admin panel** deletes (so deleting a voter or election in the
  app really deletes it and it does not come back),
* puts back into the main database anything that is in the backup but missing from it. That is data
  nobody deleted through the app, for example someone deleting collections in the Atlas website. The
  admin panel shows a banner saying what was restored.

Only the first copy needs time; do not enable the backup AFTER the data was already deleted.

## 3. Manual file backup
`npm run backup -- --password "secret"` writes one encrypted file; `npm run restore -- <file> --yes`
adds back what is missing. Run it before risky work, and keep the file off the server.

## Test data
`npm run reset-elections` (dry run) / `-- --yes` clears elections and votes on purpose. When
`BACKUP_MONGODB_URI` is set it clears the backup as well, otherwise the backup would bring them back.

## Make deleting in Atlas harder
In Atlas, give the app its own database user with a custom role that allows `find`, `insert` and
`update` but not `remove`/`dropCollection`, and use your admin login only when you need it.
