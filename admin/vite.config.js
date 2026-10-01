import { defineConfig, loadEnv } from 'vite';
import react from '@vitejs/plugin-react';

const RAILWAY_API = 'https://votechain-production-cca5.up.railway.app';

export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '');

  return {
    plugins: [react()],
    server: {
      port: 5173,
      // In dev the app calls relative /api paths; proxying them to Railway
      // avoids CORS without adding localhost to the production CORS_ORIGIN.
      proxy: {
        '/api': {
          target: env.VITE_DEV_API_PROXY || RAILWAY_API,
          changeOrigin: true,
          configure: (proxy) => {
            // Server-to-server request: drop the browser Origin so the
            // backend's production CORS check does not apply.
            proxy.on('proxyReq', (proxyReq) => proxyReq.removeHeader('origin'));
          },
        },
      },
    },
  };
});
