# VoteChain Admin

React (Vite) dashboard for administrators: review voter verifications and manage elections and candidates. Talks to the Railway backend.

## Run locally

```bash
cd admin
npm install
npm run dev        # http://localhost:5173
```

The dev server proxies `/api` to the Railway backend, so no CORS setup is needed locally. To use a local backend instead, set `VITE_DEV_API_PROXY=http://localhost:5000` in `admin/.env`.

## First admin account

There is no sign-up for admins. Create or promote one from `backend/` (uses `MONGODB_URI` from `backend/.env`):

```bash
cd backend
npm run create-admin -- --email you@example.com                     # promote an existing account
npm run create-admin -- --email you@example.com --name "Your Name" --phone 03001234567   # create a new one (prompts for password)
```

## Deploy to Railway

1. In the Railway project, add a new service from the same GitHub repo.
2. Service **Settings → Source → Root Directory**: `/admin`. Railway runs `npm run build`, then `npm start` (serves `dist/` on `$PORT`).
3. **Settings → Networking → Generate Domain**.
4. Add that domain to `CORS_ORIGIN` in the **backend** service's Variables and redeploy the backend.

## Deploy to Vercel

1. Import the GitHub repo in Vercel and set **Root Directory** to `admin` (framework: Vite).
2. Optional: set `VITE_API_BASE_URL` (defaults to the Railway backend).
3. After the first deploy, add the Vercel URL (e.g. `https://votechain-admin.vercel.app`) to `CORS_ORIGIN` in the Railway backend's Variables, comma-separated with any existing origins. Without this the browser's requests are blocked.

Sessions use the backend's access token (`JWT_EXPIRES_IN`, 15 minutes by default); when it expires the admin is asked to sign in again.
