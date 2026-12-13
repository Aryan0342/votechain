const mongoose = require('mongoose');
const VoterRegistry = require('../models/VoterRegistry');
const RegistryPortrait = require('../models/RegistryPortrait');
const mirrorService = require('./mirrorService');
const AppError = require('../utils/AppError');
const { User } = require('../models/User');

const MAX_IMPORT = 5000;

/** `3520212345671` or `35202-1234567-1` -> `35202-1234567-1`; anything else is returned trimmed. */
function normalizeCnic(cnic) {
  const digits = String(cnic || '').replace(/\D/g, '');
  if (digits.length !== 13) return String(cnic || '').trim();
  return `${digits.slice(0, 5)}-${digits.slice(5, 12)}-${digits.slice(12)}`;
}

const isCnic = (value) => /^\d{5}-\d{7}-\d$/.test(value);

function tokens(name) {
  return String(name || '')
    .toLowerCase()
    .replace(/[^a-z؀-ۿ\s]/g, ' ')
    .split(/\s+/)
    .filter(Boolean);
}

/** True when the two words differ by at most one letter (typo, OCR slip). */
function closeEnough(a, b) {
  if (a === b) return true;
  if (Math.abs(a.length - b.length) > 1 || Math.min(a.length, b.length) < 4) return false;

  let i = 0;
  let j = 0;
  let edits = 0;
  while (i < a.length && j < b.length) {
    if (a[i] === b[j]) {
      i += 1;
      j += 1;
      continue;
    }
    edits += 1;
    if (edits > 1) return false;
    if (a.length > b.length) i += 1;
    else if (a.length < b.length) j += 1;
    else {
      i += 1;
      j += 1;
    }
  }
  return edits + (a.length - i) + (b.length - j) <= 1;
}

/**
 * Does the name a person typed belong to the registry entry? Every word of the
 * shorter name must be in the longer one (so "Ali Raza" matches "Ali Raza Khan"),
 * allowing one letter of difference per word. One single word never matches a
 * longer name.
 */
function nameMatches(typed, official) {
  const a = tokens(typed);
  const b = tokens(official);
  if (a.length === 0 || b.length === 0) return false;

  const [short, long] = a.length <= b.length ? [a, b] : [b, a];
  if (short.length < 2 && long.length > 1) return false;

  const pool = [...long];
  return short.every((word) => {
    const at = pool.findIndex((candidate) => closeEnough(word, candidate));
    if (at === -1) return false;
    pool.splice(at, 1);
    return true;
  });
}

/** `"A; B"`, `"A, B"` or `["A","B"]` -> unique, trimmed group names. */
function cleanGroups(value) {
  const list = Array.isArray(value) ? value : String(value || '').split(/[;|,]/);
  const seen = new Map();
  list
    .map((group) => String(group).trim())
    .filter(Boolean)
    .forEach((group) => {
      if (!seen.has(group.toLowerCase())) seen.set(group.toLowerCase(), group.slice(0, 60));
    });
  return [...seen.values()];
}

/** Voter-list management and the check that runs at registration. */
class RegistryService {
  normalizeCnic(cnic) {
    return normalizeCnic(cnic);
  }

  nameMatches(typed, official) {
    return nameMatches(typed, official);
  }

  cleanGroups(value) {
    return cleanGroups(value);
  }

  /** Every group name in use, for the pickers. */
  async groupNames() {
    const names = await VoterRegistry.distinct('groups');
    return names.filter(Boolean).sort((a, b) => a.localeCompare(b));
  }

  /** Groups of a voter (from the list entry they registered with). */
  async groupsOfEntry(registryId) {
    if (!registryId) return [];
    const entry = await VoterRegistry.findById(registryId, { groups: 1 });
    return entry?.groups || [];
  }

  /** Is a voter in at least one of the election's groups? An election with no groups is open to all. */
  isEligible(electionGroups, voterGroups) {
    if (!electionGroups || electionGroups.length === 0) return true;
    const mine = new Set((voterGroups || []).map((group) => group.toLowerCase()));
    return electionGroups.some((group) => mine.has(String(group).toLowerCase()));
  }

  async count() {
    return VoterRegistry.estimatedDocumentCount();
  }

  async findByCnic(cnic) {
    return VoterRegistry.findOne({ cnic: normalizeCnic(cnic) });
  }

  /**
   * Checks a person against the list. Throws the message the voter should see.
   * @returns {Promise<import('mongoose').Document>} the matching entry
   */
  async assertEligible({ cnic, fullName }) {
    const entry = await this.findByCnic(cnic);

    if (!entry) {
      throw new AppError(
        'This CNIC is not on the voter list. Check the number, or contact the election office.',
        403,
      );
    }

    if (!nameMatches(fullName, entry.fullName)) {
      throw new AppError(
        'The name does not match the voter list for this CNIC. Enter your name exactly as on your CNIC.',
        403,
      );
    }

    if (entry.claimedBy && !(await User.exists({ _id: entry.claimedBy }))) {
      await this.release(entry._id);
      entry.claimedBy = undefined;
    }

    if (entry.claimedBy) {
      throw new AppError('This voter is already registered with another account', 409);
    }

    return entry;
  }

  /** Frees the entry of a voter whose account was deleted, so they can register again. */
  async release(registryId) {
    if (!registryId) return;
    await VoterRegistry.updateOne({ _id: registryId }, { $unset: { claimedBy: 1, claimedAt: 1 } });
  }

  /** Frees entries whose account no longer exists (for example deleted before this fix). */
  async healStale() {
    const claimed = await VoterRegistry.find({ claimedBy: { $exists: true, $ne: null } }, { claimedBy: 1 }).lean();
    if (!claimed.length) return;
    const alive = new Set((await User.find({ _id: { $in: claimed.map((e) => e.claimedBy) } }, { _id: 1 }).lean()).map((u) => String(u._id)));
    const stale = claimed.filter((e) => !alive.has(String(e.claimedBy))).map((e) => e._id);
    if (stale.length) await VoterRegistry.updateMany({ _id: { $in: stale } }, { $unset: { claimedBy: 1, claimedAt: 1 } });
  }

  /** Marks the entry as taken; false when someone else took it first. */
  async claim(entryId, userId) {
    const result = await VoterRegistry.updateOne(
      { _id: entryId, $or: [{ claimedBy: { $exists: false } }, { claimedBy: null }] },
      { claimedBy: userId, claimedAt: new Date() },
    );
    return result.modifiedCount === 1;
  }

  async list({ search, claimed, group, page = 1, limit = 25 }) {
    await this.healStale();
    const and = [];

    if (search) {
      const pattern = new RegExp(String(search).replace(/[.*+?^${}()|[\]\\]/g, '\\$&'), 'i');
      and.push({
        $or: [{ fullName: pattern }, { cnic: pattern }, { city: pattern }, { constituency: pattern }],
      });
    }
    if (group) and.push({ groups: String(group) });
    if (claimed === 'yes') and.push({ claimedBy: { $exists: true, $ne: null } });
    if (claimed === 'no') and.push({ $or: [{ claimedBy: { $exists: false } }, { claimedBy: null }] });

    const filter = and.length ? { $and: and } : {};
    const safePage = Math.max(Number(page) || 1, 1);
    const safeLimit = Math.min(Math.max(Number(limit) || 25, 1), 100);

    const [items, total, claimedCount, totalAll] = await Promise.all([
      VoterRegistry.find(filter)
        .sort({ fullName: 1 })
        .skip((safePage - 1) * safeLimit)
        .limit(safeLimit),
      VoterRegistry.countDocuments(filter),
      VoterRegistry.countDocuments({ claimedBy: { $exists: true, $ne: null } }),
      VoterRegistry.countDocuments({}),
    ]);

    return {
      items,
      total,
      claimedCount,
      totalAll,
      page: safePage,
      totalPages: Math.max(Math.ceil(total / safeLimit), 1),
    };
  }

  cleanEntry(input) {
    const cnic = normalizeCnic(input.cnic);
    const fullName = String(input.fullName || '').trim();

    if (!isCnic(cnic)) throw new AppError(`"${input.cnic}" is not a valid CNIC (35202-1234567-1)`, 422);
    if (!fullName) throw new AppError(`A name is required for ${cnic}`, 422);

    const entry = { cnic, fullName, groups: cleanGroups(input.groups) };
    ['fatherName', 'dateOfBirth', 'gender', 'city', 'constituency'].forEach((field) => {
      if (input[field] !== undefined && String(input[field]).trim()) entry[field] = String(input[field]).trim();
    });
    return entry;
  }

  async create(input) {
    const entry = this.cleanEntry(input);
    if (await VoterRegistry.exists({ cnic: entry.cnic })) {
      throw new AppError('This CNIC is already on the voter list', 409);
    }
    return VoterRegistry.create(entry);
  }

  async update(id, input) {
    const doc = await VoterRegistry.findById(id);
    if (!doc) throw new AppError('Voter list entry not found', 404);
    const entry = this.cleanEntry({ ...doc.toObject(), ...input });

    if (
      entry.cnic !== doc.cnic &&
      (doc.claimedBy || (await VoterRegistry.exists({ cnic: entry.cnic, _id: { $ne: doc._id } })))
    ) {
      throw new AppError('The CNIC cannot change here (already registered, or on the list twice)', 409);
    }

    doc.set(entry);
    return doc.save();
  }

  async remove(id) {
    const doc = await VoterRegistry.findById(id);
    if (!doc) throw new AppError('Voter list entry not found', 404);
    if (doc.claimedBy) {
      throw new AppError('This person already has an account. Delete the voter account first.', 409);
    }
    await mirrorService.forget('voterregistries', { _id: new mongoose.Types.ObjectId(String(id)) });
    await this.clearPortrait(id);
    await doc.deleteOne();
  }

  /**
   * Stores the portrait from a `data:image/...;base64,...` string.
   * @param {string} id voter list entry
   * @param {string} image
   */
  async setPortrait(id, image) {
    const match = /^data:(image\/(?:jpeg|png|webp));base64,([A-Za-z0-9+/=]+)$/.exec(String(image || ''));
    if (!match) throw new AppError('Send the photo as a JPEG, PNG or WebP image', 422);
    const data = Buffer.from(match[2], 'base64');
    if (data.length < 500) throw new AppError('The photo is empty or too small', 422);
    if (data.length > 600 * 1024) throw new AppError('The photo is too large (600 KB at most)', 413);

    const entry = await VoterRegistry.findById(id);
    if (!entry) throw new AppError('Voter list entry not found', 404);
    await RegistryPortrait.findOneAndUpdate(
      { registry: entry._id },
      { contentType: match[1], data },
      { upsert: true, new: true, setDefaultsOnInsert: true },
    );
    entry.hasPortrait = true;
    await entry.save();
    return entry.toJSON();
  }

  /** Same as setPortrait, finding the entry by CNIC (used by the bulk photo import). */
  async setPortraitByCnic(cnic, image) {
    const entry = await VoterRegistry.findOne({ cnic: normalizeCnic(cnic) }, { _id: 1 });
    if (!entry) throw new AppError('This CNIC is not on the voter list', 404);
    await this.setPortrait(entry._id, image);
    return { cnic: normalizeCnic(cnic) };
  }

  async clearPortrait(id) {
    const existing = await RegistryPortrait.findOne({ registry: id });
    if (existing) {
      await mirrorService.forget('registryportraits', { _id: existing._id });
      await existing.deleteOne();
    }
    await VoterRegistry.updateOne({ _id: id }, { hasPortrait: false });
  }

  async getPortrait(id) {
    const portrait = await RegistryPortrait.findOne({ registry: id });
    if (!portrait) throw new AppError('No photo on the voter list for this person', 404);
    return { contentType: portrait.contentType, data: portrait.data };
  }

  /** The list photo of the person behind a voter account (for the admin's comparison). */
  async getPortraitForVoter(userId) {
    const user = await User.findById(userId, { registryId: 1 });
    if (!user || !user.registryId) throw new AppError('No photo on the voter list for this person', 404);
    return this.getPortrait(user.registryId);
  }

  /**
   * Adds many entries at once; entries already on the list are skipped.
   * @param {object[]} rows
   * @returns {Promise<{ added: number, skipped: number, invalid: object[] }>}
   */
  async importMany(rows) {
    if (!Array.isArray(rows) || rows.length === 0) throw new AppError('Nothing to import', 422);
    if (rows.length > MAX_IMPORT) throw new AppError(`Import at most ${MAX_IMPORT} people at a time`, 422);

    const valid = [];
    const invalid = [];
    const seen = new Set();

    rows.forEach((row, index) => {
      try {
        const entry = this.cleanEntry(row);
        if (seen.has(entry.cnic)) throw new AppError(`${entry.cnic} appears twice`, 422);
        seen.add(entry.cnic);
        valid.push(entry);
      } catch (error) {
        invalid.push({ row: index + 1, reason: error.message });
      }
    });

    const found = await VoterRegistry.find({ cnic: { $in: valid.map((entry) => entry.cnic) } });
    const existing = new Map(found.map((doc) => [doc.cnic, doc]));
    const fresh = valid.filter((entry) => !existing.has(entry.cnic));
    if (fresh.length) await VoterRegistry.insertMany(fresh, { ordered: false });

    // Someone already on the list: a file that names groups adds them.
    let updated = 0;
    for (const entry of valid) {
      const doc = existing.get(entry.cnic);
      if (!doc || entry.groups.length === 0) continue;
      const merged = cleanGroups([...(doc.groups || []), ...entry.groups]);
      if (merged.length !== (doc.groups || []).length) {
        doc.groups = merged;
        await doc.save();
        updated += 1;
      }
    }

    return { added: fresh.length, skipped: valid.length - fresh.length - updated, updated, invalid };
  }
}

module.exports = new RegistryService();
