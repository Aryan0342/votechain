const crypto = require('crypto');
const zlib = require('zlib');
const { EJSON } = require('mongoose').mongo.BSON;

const MAGIC_PLAIN = Buffer.from('VCBAK1P');
const MAGIC_ENCRYPTED = Buffer.from('VCBAK1E');

/**
 * Turns a backup object into bytes: extended JSON (keeps ObjectIds and dates
 * exactly), gzipped, and optionally encrypted with AES-256-GCM using a key
 * derived from [password].
 */
function pack(backup, password) {
  const compressed = zlib.gzipSync(Buffer.from(EJSON.stringify(backup, { relaxed: false })));
  if (!password) return Buffer.concat([MAGIC_PLAIN, compressed]);

  const salt = crypto.randomBytes(16);
  const iv = crypto.randomBytes(12);
  const key = crypto.scryptSync(password, salt, 32);
  const cipher = crypto.createCipheriv('aes-256-gcm', key, iv);
  const body = Buffer.concat([cipher.update(compressed), cipher.final()]);
  return Buffer.concat([MAGIC_ENCRYPTED, salt, iv, cipher.getAuthTag(), body]);
}

/** The reverse of [pack]. Throws a plain message for a wrong password or a bad file. */
function unpack(bytes, password) {
  const magic = bytes.subarray(0, MAGIC_PLAIN.length);
  let compressed;

  if (magic.equals(MAGIC_PLAIN)) {
    compressed = bytes.subarray(MAGIC_PLAIN.length);
  } else if (magic.equals(MAGIC_ENCRYPTED)) {
    if (!password) throw new Error('This backup is encrypted: pass --password');
    const salt = bytes.subarray(7, 23);
    const iv = bytes.subarray(23, 35);
    const tag = bytes.subarray(35, 51);
    const body = bytes.subarray(51);
    try {
      const key = crypto.scryptSync(password, salt, 32);
      const decipher = crypto.createDecipheriv('aes-256-gcm', key, iv);
      decipher.setAuthTag(tag);
      compressed = Buffer.concat([decipher.update(body), decipher.final()]);
    } catch {
      throw new Error('Wrong password, or the backup file is damaged');
    }
  } else {
    throw new Error('This is not a VoteChain backup file');
  }

  const backup = EJSON.parse(zlib.gunzipSync(compressed).toString('utf8'), { relaxed: false });
  if (backup.format !== 'votechain-backup') throw new Error('This is not a VoteChain backup file');
  return backup;
}

module.exports = { pack, unpack };
