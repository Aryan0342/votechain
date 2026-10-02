/**
 * Client-side mirror of the backend election rules, used to disable actions
 * up front. The API remains the source of truth and its errors are shown.
 */
export const STARTED_PHASES = ['active', 'ended'];

/** Why candidates cannot be changed, or null when they can. */
export function candidateLockReason(election) {
  if (election.phase === 'closed') return 'Election is closed';
  if (STARTED_PHASES.includes(election.phase)) return 'Locked — voting has started';
  return null;
}

/** Why this candidate cannot be removed, or null when it can. */
export function candidateRemoveReason(election) {
  const locked = candidateLockReason(election);
  if (locked) return locked;
  if (election.status === 'published' && election.candidates.length <= 2) {
    return 'A published election must keep at least two candidates';
  }
  return null;
}
