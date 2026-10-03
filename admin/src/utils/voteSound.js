/**
 * Short, pleasant two-note chime played when a new vote arrives. Generated
 * with the Web Audio API so no audio file is needed.
 */
const PREF_KEY = 'votechain.voteSound';

let context = null;

export function readSoundPreference() {
  try {
    return localStorage.getItem(PREF_KEY) !== 'off';
  } catch {
    return true;
  }
}

export function saveSoundPreference(enabled) {
  try {
    localStorage.setItem(PREF_KEY, enabled ? 'on' : 'off');
  } catch {
    /* storage unavailable: the preference just is not remembered */
  }
}

function getContext() {
  const AudioContextClass = window.AudioContext || window.webkitAudioContext;
  if (!AudioContextClass) return null;
  if (!context) context = new AudioContextClass();
  return context;
}

/** Call from a click so the browser allows later automatic playback. */
export function unlockSound() {
  const ctx = getContext();
  if (ctx && ctx.state === 'suspended') ctx.resume().catch(() => {});
}

/** Plays the chime; silently does nothing if the browser blocks audio. */
export function playVoteSound() {
  const ctx = getContext();
  if (!ctx || ctx.state !== 'running') return;

  // C6 then E6, each a soft sine that fades out.
  [
    { freq: 1046.5, start: 0 },
    { freq: 1318.5, start: 0.12 },
  ].forEach(({ freq, start }) => {
    const oscillator = ctx.createOscillator();
    const gain = ctx.createGain();
    const at = ctx.currentTime + start;

    oscillator.type = 'sine';
    oscillator.frequency.setValueAtTime(freq, at);
    gain.gain.setValueAtTime(0.0001, at);
    gain.gain.exponentialRampToValueAtTime(0.25, at + 0.02);
    gain.gain.exponentialRampToValueAtTime(0.0001, at + 0.5);

    oscillator.connect(gain).connect(ctx.destination);
    oscillator.start(at);
    oscillator.stop(at + 0.55);
  });
}
