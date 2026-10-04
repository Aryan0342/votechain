const mongoose = require('mongoose');
const { env } = require('../config/env');

/**
 * A live second copy of the database, and a way back from it.
 *
 * With BACKUP_MONGODB_URI set (a second MongoDB: another free Atlas cluster, or
 * a MongoDB service on Railway), the app keeps that database equal to the main
 * one, every minute:
 *
 *  - Anything new or changed in the main database is copied to the backup.
 *  - Anything the APP deletes (admin panel: delete voter / election) is removed
 *    from the backup at the same moment (see forget), so it never comes back.
 *  - Anything that is in the backup but missing from the main database was NOT
 *    deleted by the app, so it was lost (for example deleted by hand in the
 *    Atlas website). It is put back into the main database automatically.
 *
 * Without the variable nothing here runs.
 */
const SYNC_EVERY_MS = 60 * 1000;
const BATCH = 200;

/** Cheap "did this document change" value: no need to compare big images. */
function fingerprint(collection, doc) {
  if (collection === 'votes') {
    return `${doc.chainStatus || ''}|${doc.txHash || ''}|${doc.blockNumber || ''}|${doc.receiptHash || ''}`;
  }
  const when = doc.updatedAt || doc.uploadedAt || doc.createdAt || '';
  return when instanceof Date ? String(when.getTime()) : String(when);
}

class MirrorService {
  constructor() {
    // The backup must be a different database, or it would protect nothing.
    this.enabled = Boolean(env.backupMongodbUri) && env.backupMongodbUri !== env.mongodbUri;
    this.connection = null;
    // Documents the app deleted on purpose a moment ago: never "healed".
    this.forgotten = new Map();
    this.status = {
      enabled: this.enabled,
      lastSyncAt: null,
      lastError: null,
      healed: [],
      healedAt: null,
    };
  }

  async connect() {
    if (!this.enabled || this.connection) return;
    this.connection = await mongoose
      .createConnection(env.backupMongodbUri, { serverSelectionTimeoutMS: 15000 })
      .asPromise();
  }

  get primary() {
    return mongoose.connection.db;
  }

  get backup() {
    return this.connection.db;
  }

  /**
   * Tells the backup that the app itself deleted these documents, so the sync
   * does not treat them as lost. Call it BEFORE deleting from the main
   * database: if the delete then fails, the next sync copies them back.
   * @param {string} collection
   * @param {object} filter a MongoDB filter on the backup copy
   */
  async forget(collection, filter) {
    if (!this.enabled) return;
    try {
      await this.connect();
      const copy = this.backup.collection(collection);
      const until = Date.now() + 10 * 60 * 1000;
      const ids = [
        ...(await copy.find(filter, { projection: { _id: 1 } }).toArray()),
        ...(await this.primary.collection(collection).find(filter, { projection: { _id: 1 } }).toArray()),
      ];
      ids.forEach((doc) => this.forgotten.set(`${collection}:${doc._id}`, until));
      await copy.deleteMany(filter);
    } catch (error) {
      console.error('[Mirror] Could not remove from the backup:', error.message);
    }
  }

  /**
   * One pass: copy changes to the backup, and heal what was lost.
   * @returns {Promise<{ copied: number, healed: object[] }>}
   */
  async sync() {
    if (!this.enabled) return { copied: 0, healed: [] };
    await this.connect();

    const names = (await this.primary.listCollections().toArray())
      .map((collection) => collection.name)
      .filter((name) => !name.startsWith('system.'));
    const backupNames = (await this.backup.listCollections().toArray()).map((collection) => collection.name);
    const all = [...new Set([...names, ...backupNames])].filter((name) => !name.startsWith('system.'));

    let copied = 0;
    const healed = [];

    for (const name of all) {
      const main = this.primary.collection(name);
      const copy = this.backup.collection(name);

      const mainIndex = new Map();
      for await (const doc of main.find({}, { projection: { data: 0 } })) {
        mainIndex.set(String(doc._id), fingerprint(name, doc));
      }
      const backupIndex = new Map();
      for await (const doc of copy.find({}, { projection: { data: 0 } })) {
        backupIndex.set(String(doc._id), fingerprint(name, doc));
      }

      // 1) new or changed in the main database -> backup
      const toCopy = [...mainIndex].filter(([id, value]) => backupIndex.get(id) !== value).map(([id]) => id);
      for (let i = 0; i < toCopy.length; i += BATCH) {
        const ids = toCopy.slice(i, i + BATCH).map((id) => this.toId(id));
        const docs = await main.find({ _id: { $in: ids } }).toArray();
        if (docs.length) {
          await copy.bulkWrite(
            docs.map((doc) => ({ replaceOne: { filter: { _id: doc._id }, replacement: doc, upsert: true } })),
            { ordered: false },
          );
          copied += docs.length;
        }
      }

      // 2) in the backup, gone from the main database -> lost: put it back
      const now = Date.now();
      this.forgotten.forEach((until, key) => until < now && this.forgotten.delete(key));
      const lost = [...backupIndex.keys()].filter(
        (id) => !mainIndex.has(id) && !this.forgotten.has(`${name}:${id}`),
      );
      if (lost.length) {
        const docs = [];
        for (let i = 0; i < lost.length; i += BATCH) {
          const ids = lost.slice(i, i + BATCH).map((id) => this.toId(id));
          docs.push(...(await copy.find({ _id: { $in: ids } }).toArray()));
        }
        if (docs.length) {
          // Unordered: a duplicate (unique index) must not stop the rest.
          await main.insertMany(docs, { ordered: false }).catch((error) => {
            if (!error.writeErrors && error.code !== 11000) throw error;
          });
          healed.push({ collection: name, count: docs.length });
        }
      }
    }

    this.status.lastSyncAt = new Date();
    this.status.lastError = null;

    if (healed.length) {
      this.status.healed = healed;
      this.status.healedAt = new Date();
      console.error(
        `[Mirror] Data was missing from the main database and was restored from the backup: ${healed
          .map((entry) => `${entry.collection} ${entry.count}`)
          .join(', ')}`,
      );
    }

    return { copied, healed };
  }

  /** ObjectIds are what the app uses; fall back to the plain string otherwise. */
  toId(id) {
    return mongoose.isValidObjectId(id) ? new mongoose.Types.ObjectId(id) : id;
  }

  /**
   * Runs sync() on a timer (and once shortly after boot). Never overlaps and
   * never stops on an error.
   * @returns {() => void} stop function
   */
  start() {
    if (!this.enabled) return () => {};

    let running = false;
    const run = async () => {
      if (running) return;
      running = true;
      try {
        await this.sync();
      } catch (error) {
        this.status.lastError = error.message;
        console.error('[Mirror] Sync failed:', error.message);
      } finally {
        running = false;
      }
    };

    const first = setTimeout(run, 10 * 1000);
    const timer = setInterval(run, SYNC_EVERY_MS);
    first.unref();
    timer.unref();
    return () => {
      clearTimeout(first);
      clearInterval(timer);
    };
  }
}

module.exports = new MirrorService();
