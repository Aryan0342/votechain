const path = require('node:path');
const { fork } = require('node:child_process');

const WORKER = path.resolve(__dirname, '../workers/faceMatchWorker.js');
// The app waits 15 seconds for an answer; time in the queue counts too.
const TIME_LIMIT_MS = 10000;

/**
 * Measured on 2000 pairs of the public LFW photos: at 0.40 none of 1000
 * strangers was accepted and 97.3 % of real matches were; below 0.25 are 1.5 %
 * of real matches and 97 % of strangers. In between, a person decides.
 */
const MATCH_SCORE = 0.4;
const MISMATCH_SCORE = 0.25;

const FACE_MATCH = Object.freeze({
  MATCH: 'match',
  MISMATCH: 'mismatch',
  // Score in between, or no face found in one of the photos.
  UNCLEAR: 'unclear',
  NO_PORTRAIT: 'no_portrait',
  // The check itself could not run.
  UNAVAILABLE: 'unavailable',
});

/** Compares a voter's live selfie with their photo on the voter list. */
class FaceMatchService {
  constructor() {
    this.queue = Promise.resolve();
  }

  /**
   * Never throws: when the check cannot run the voter goes to an admin.
   * @param {Buffer|null} portrait
   * @param {Buffer} selfie
   * @returns {Promise<{ status: string, score?: number }>}
   */
  async compare(portrait, selfie) {
    if (!portrait) return { status: FACE_MATCH.NO_PORTRAIT };

    const deadline = Date.now() + TIME_LIMIT_MS;
    // One at a time, so a rush of sign-ups cannot use up the memory.
    const turn = this.queue.then(() => this.run({ portrait, selfie }, deadline - Date.now()));
    this.queue = turn;
    const result = await turn;

    if (result.error) {
      console.error('[FaceMatch] Check failed:', result.error);
      return { status: FACE_MATCH.UNAVAILABLE };
    }
    if (result.missing) return { status: FACE_MATCH.UNCLEAR };
    return { status: this.statusFor(result.score), score: Math.round(result.score * 1000) / 1000 };
  }

  statusFor(score) {
    if (score >= MATCH_SCORE) return FACE_MATCH.MATCH;
    return score < MISMATCH_SCORE ? FACE_MATCH.MISMATCH : FACE_MATCH.UNCLEAR;
  }

  /** One comparison in its own process; resolves with the worker's answer. */
  run(photos, timeLeft) {
    if (timeLeft <= 0) return Promise.resolve({ error: 'too many checks are waiting' });

    return new Promise((resolve) => {
      // The worker decodes uploaded files, so it gets none of our secrets.
      const { PATH, SystemRoot, LD_LIBRARY_PATH } = process.env;
      const env = Object.fromEntries(Object.entries({ PATH, SystemRoot, LD_LIBRARY_PATH }).filter(([, v]) => v));
      const child = fork(WORKER, [], {
        serialization: 'advanced',
        env,
        execArgv: [],
        stdio: ['ignore', 'ignore', 'ignore', 'ipc'],
      });

      const finish = (result) => {
        clearTimeout(timer);
        child.kill('SIGKILL');
        resolve(result);
      };
      const timer = setTimeout(() => finish({ error: 'timed out' }), timeLeft);
      child.once('message', finish);
      child.once('error', (error) => finish({ error: error.message }));
      child.once('exit', (code) => finish({ error: `stopped with code ${code}` }));
      child.send(photos, (error) => {
        if (error) finish({ error: error.message });
      });
    });
  }
}

module.exports = new FaceMatchService();
module.exports.FACE_MATCH = FACE_MATCH;
