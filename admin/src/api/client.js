const RAILWAY_API = 'https://votechain-production-cca5.up.railway.app';

/**
 * Production builds call the backend directly; the dev server proxies /api.
 */
export const API_BASE_URL = (
  import.meta.env.VITE_API_BASE_URL || (import.meta.env.DEV ? '' : RAILWAY_API)
).replace(/\/$/, '');

const TOKEN_KEY = 'votechain_admin_token';

let unauthorizedHandler = null;

export const tokenStore = {
  get: () => sessionStorage.getItem(TOKEN_KEY),
  set: (token) => sessionStorage.setItem(TOKEN_KEY, token),
  clear: () => sessionStorage.removeItem(TOKEN_KEY),
};

/** Registers a callback for expired or invalid sessions. */
export function onUnauthorized(handler) {
  unauthorizedHandler = handler;
}

export class ApiError extends Error {
  constructor(message, status, errors = null) {
    super(message);
    this.status = status;
    this.errors = errors;
  }
}

/**
 * Fetches an authenticated binary resource (e.g. an identity image) as a Blob.
 * @param {string} path
 * @returns {Promise<Blob>}
 */
export async function requestBlob(path) {
  const token = tokenStore.get();
  let response;

  try {
    response = await fetch(`${API_BASE_URL}${path}`, {
      headers: token ? { Authorization: `Bearer ${token}` } : {},
    });
  } catch {
    throw new ApiError('Unable to reach the server. Check your connection.', 0);
  }

  if (!response.ok) {
    if (response.status === 401 && token && unauthorizedHandler) {
      unauthorizedHandler();
    }

    const payload = await response.json().catch(() => null);
    throw new ApiError(payload?.message || `Request failed (${response.status})`, response.status);
  }

  return response.blob();
}

/**
 * Calls the VoteChain API and unwraps its `{ success, message, data, errors }` envelope.
 * @param {string} path e.g. `/api/v1/admin/stats`
 * @param {{ method?: string, body?: object, query?: object }} [options]
 */
export async function request(path, { method = 'GET', body, query } = {}) {
  const url = new URL(`${API_BASE_URL}${path}`, window.location.origin);

  Object.entries(query || {}).forEach(([key, value]) => {
    if (value !== undefined && value !== null && value !== '') {
      url.searchParams.set(key, value);
    }
  });

  const token = tokenStore.get();
  let response;

  try {
    response = await fetch(url, {
      method,
      headers: {
        'Content-Type': 'application/json',
        ...(token ? { Authorization: `Bearer ${token}` } : {}),
      },
      body: body ? JSON.stringify(body) : undefined,
    });
  } catch {
    throw new ApiError('Unable to reach the server. Check your connection.', 0);
  }

  const payload = await response.json().catch(() => null);

  if (!response.ok || !payload?.success) {
    if (response.status === 401 && token && unauthorizedHandler) {
      unauthorizedHandler();
    }

    const fieldErrors = payload?.errors;
    const detail = Array.isArray(fieldErrors)
      ? fieldErrors.map((e) => e.message).join(' ')
      : '';

    throw new ApiError(
      detail || payload?.message || `Request failed (${response.status})`,
      response.status,
      fieldErrors,
    );
  }

  return payload.data;
}
