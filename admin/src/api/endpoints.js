import { request, requestBlob } from './client';

export const authApi = {
  login: (email, password) =>
    request('/api/v1/auth/login', { method: 'POST', body: { email, password } }),
  me: () => request('/api/v1/auth/me'),
};

export const adminApi = {
  stats: () => request('/api/v1/admin/stats'),
  listVoters: (query) => request('/api/v1/admin/voters', { query }),
  getVoter: (id) => request(`/api/v1/admin/voters/${id}`),
  /** @param {'cnicFront'|'cnicBack'|'selfie'} document */
  voterDocument: (id, document) =>
    requestBlob(`/api/v1/admin/voters/${id}/documents/${document}`),
  /** The voter-list photo of the person behind a voter account. */
  registryPortrait: (id) => requestBlob(`/api/v1/admin/voters/${id}/registry-portrait`),
  approveVoter: (id) =>
    request(`/api/v1/admin/voters/${id}/approve`, { method: 'PATCH' }),
  /** @param {'approved'|'rejected'|'pending'|'not_started'} status */
  setVoterStatus: (id, status, reason) =>
    request(`/api/v1/admin/voters/${id}/status`, {
      method: 'PATCH',
      body: { status, reason },
    }),
  deleteVoter: (id) => request(`/api/v1/admin/voters/${id}`, { method: 'DELETE' }),
  rejectVoter: (id, reason) =>
    request(`/api/v1/admin/voters/${id}/reject`, {
      method: 'PATCH',
      body: { reason },
    }),
};

export const electionApi = {
  list: () => request('/api/v1/elections'),
  get: (id) => request(`/api/v1/elections/${id}`),
  create: (body) => request('/api/v1/elections', { method: 'POST', body }),
  update: (id, body) =>
    request(`/api/v1/elections/${id}`, { method: 'PATCH', body }),
  changeStatus: (id, status) =>
    request(`/api/v1/elections/${id}/status`, {
      method: 'PATCH',
      body: { status },
    }),
  remove: (id) => request(`/api/v1/elections/${id}`, { method: 'DELETE' }),
  addCandidate: (id, body) =>
    request(`/api/v1/elections/${id}/candidates`, { method: 'POST', body }),
  updateCandidate: (id, candidateId, body) =>
    request(`/api/v1/elections/${id}/candidates/${candidateId}`, {
      method: 'PATCH',
      body,
    }),
  results: (id) => request(`/api/v1/elections/${id}/results`),
  syncBlockchain: (id) =>
    request(`/api/v1/elections/${id}/blockchain/sync`, { method: 'POST' }),
  removeCandidate: (id, candidateId) =>
    request(`/api/v1/elections/${id}/candidates/${candidateId}`, {
      method: 'DELETE',
    }),
};

/** Candidates kept on their own, not (yet) on any election. */
export const candidateApi = {
  list: () => request('/api/v1/candidates'),
  create: (body) => request('/api/v1/candidates', { method: 'POST', body }),
  update: (id, body) => request(`/api/v1/candidates/${id}`, { method: 'PATCH', body }),
  remove: (id) => request(`/api/v1/candidates/${id}`, { method: 'DELETE' }),
  /** Creates the candidate's login, or sets a new password on it. */
  saveAccount: (id, body) => request(`/api/v1/candidates/${id}/account`, { method: 'PUT', body }),
  removeAccount: (id) => request(`/api/v1/candidates/${id}/account`, { method: 'DELETE' }),
};

/** The voter list new registrations are checked against. */
export const registryApi = {
  list: (query) => request('/api/v1/admin/registry', { query }),
  groups: () => request('/api/v1/admin/registry/groups'),
  create: (body) => request('/api/v1/admin/registry', { method: 'POST', body }),
  update: (id, body) => request(`/api/v1/admin/registry/${id}`, { method: 'PATCH', body }),
  remove: (id) => request(`/api/v1/admin/registry/${id}`, { method: 'DELETE' }),
  setPortraitByCnic: (cnic, image) => request('/api/v1/admin/registry/portrait-by-cnic', { method: 'PUT', body: { cnic, image } }),
  setPortrait: (id, image) => request(`/api/v1/admin/registry/${id}/portrait`, { method: 'PUT', body: { image } }),
  clearPortrait: (id) => request(`/api/v1/admin/registry/${id}/portrait`, { method: 'DELETE' }),
  portrait: (id) => requestBlob(`/api/v1/admin/registry/${id}/portrait`),
  importRows: (rows) => request('/api/v1/admin/registry/import', { method: 'POST', body: { rows } }),
};

/** Candidate concerns and election audit reports. */
export const complaintApi = {
  list: (query) => request('/api/v1/admin/complaints', { query }),
  respond: (id, body) => request(`/api/v1/admin/complaints/${id}`, { method: 'PATCH', body }),
  audit: (electionId) => request(`/api/v1/admin/elections/${electionId}/audit`),
  auditFile: (electionId, extension) => requestBlob(`/api/v1/admin/elections/${electionId}/audit.${extension}`),
};

export const blockchainApi = {
  restoreVotes: (electionId) =>
    request(`/api/v1/elections/${electionId}/blockchain/restore`, { method: 'POST' }),
  config: () => request('/api/v1/blockchain/config'),
  status: () => request('/api/v1/blockchain/status'),
};
