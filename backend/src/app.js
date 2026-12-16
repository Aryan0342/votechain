const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const morgan = require('morgan');
const { env } = require('./config/env');
const routes = require('./routes');
const notFoundHandler = require('./middlewares/notFoundHandler');
const errorHandler = require('./middlewares/errorHandler');
const { handleMulterError } = require('./middlewares/upload');

const app = express();

// Railway puts the app behind a proxy: use the real client address for limits.
app.set('trust proxy', 1);

const allowedOrigins = env.corsOrigin
  .split(',')
  .map((origin) => origin.trim())
  .filter(Boolean);

app.use(helmet());
app.use(
  cors({
    origin(origin, callback) {
      if (!origin || allowedOrigins.includes(origin) || !env.isProduction) {
        callback(null, true);
        return;
      }

      callback(new Error(`CORS blocked for origin: ${origin}`));
    },
    credentials: true,
  }),
);
app.use(
  morgan(env.isProduction ? 'combined' : 'dev', {
    skip: (req) => req.path === '/api/v1/health',
  }),
);
// Slows down password guessing and sign-up floods. Normal use never gets near it.
// Only FAILED sign-ins count, so many people signing in from one Wi-Fi (a demo,
// a campus) are never blocked; sign-ups are counted separately.
const tooMany = {
  success: false,
  message: 'Too many attempts. Please wait a few minutes and try again.',
  data: null,
  errors: null,
};
const loginLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 30,
  skipSuccessfulRequests: true,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  message: tooMany,
});
const registerLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 60,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  message: tooMany,
});
app.use('/api/v1/auth/login', loginLimiter);
app.use('/api/v1/auth/register', registerLimiter);
// Each account has its own, much stricter limits (see emailVerificationService).
app.use(
  '/api/v1/auth/email',
  rateLimit({
    windowMs: 15 * 60 * 1000,
    limit: 200,
    standardHeaders: 'draft-7',
    legacyHeaders: false,
    message: tooMany,
  }),
);

// A generous ceiling for everything else (the admin panel refreshes live results).
app.use(
  '/api/v1',
  rateLimit({
    windowMs: 15 * 60 * 1000,
    limit: 3000,
    standardHeaders: 'draft-7',
    legacyHeaders: false,
    skip: (req) => req.path === '/health',
    message: {
      success: false,
      message: 'Too many requests. Please slow down.',
      data: null,
      errors: null,
    },
  }),
);

app.use(express.json({ limit: '1mb' }));
app.use(express.urlencoded({ extended: true, limit: '1mb' }));

app.get('/', (_req, res) => {
  res.json({
    success: true,
    message: 'VoteChain API',
    data: {
      version: '0.1.0',
      docs: '/api/v1/health',
    },
    errors: null,
  });
});

app.use('/api/v1', routes);

app.use(notFoundHandler);
app.use(handleMulterError);
app.use(errorHandler);

module.exports = app;
