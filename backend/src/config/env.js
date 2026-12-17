const path = require('path');
const dotenv = require('dotenv');

const envPath = path.resolve(__dirname, '../../.env');

dotenv.config({
  path: envPath,
  // Prefer project .env over stale shell variables during local development.
  override: process.env.NODE_ENV !== 'production',
});

/**
 * Validated environment configuration for the VoteChain API.
 */
const env = {
  nodeEnv: process.env.NODE_ENV || 'development',
  port: Number(process.env.PORT) || 5000,
  isProduction: process.env.NODE_ENV === 'production',
  mongodbUri: process.env.MONGODB_URI || '',
  // Optional second database kept equal to the main one (see mirrorService).
  backupMongodbUri: process.env.BACKUP_MONGODB_URI || '',
  // Voters must be on the voter list (VoterRegistry) to register; a registered
  // voter whose scanned CNIC matches the list is approved automatically.
  registry: {
    required: process.env.REQUIRE_VOTER_REGISTRY !== 'false',
    autoApprove: process.env.AUTO_APPROVE_REGISTRY_MATCH !== 'false',
    // Automatic approval also needs the selfie to match the voter-list photo.
    faceMatch: process.env.REQUIRE_FACE_MATCH !== 'false',
  },
  // Email codes for new voters, sent with Brevo. Without a key (or sender) the
  // check is off in production; in development the code is printed in the log.
  email: {
    verificationRequired: process.env.REQUIRE_EMAIL_VERIFICATION !== 'false',
    brevoApiKey: process.env.BREVO_API_KEY || '',
    fromAddress: process.env.EMAIL_FROM || '',
    fromName: process.env.EMAIL_FROM_NAME || 'VoteChain',
  },
  jwt: {
    secret: process.env.JWT_SECRET || '',
    expiresIn: process.env.JWT_EXPIRES_IN || '1h',
    refreshSecret: process.env.JWT_REFRESH_SECRET || '',
    refreshExpiresIn: process.env.JWT_REFRESH_EXPIRES_IN || '7d',
  },
  bcryptSaltRounds: Number(process.env.BCRYPT_SALT_ROUNDS) || 12,
  corsOrigin: process.env.CORS_ORIGIN || 'http://localhost:3000',
  upload: {
    dir: process.env.UPLOAD_DIR || 'uploads',
    maxFileSizeMb: Number(process.env.UPLOAD_MAX_FILE_SIZE_MB) || 5,
  },
  aiService: {
    baseUrl: process.env.AI_SERVICE_URL || 'http://localhost:8000',
  },
  // Optional: when RPC URL, relayer key and contract address are all set,
  // votes are also recorded on Ethereum. Otherwise voting works off-chain only.
  blockchain: {
    rpcUrl: process.env.BLOCKCHAIN_RPC_URL || '',
    relayerPrivateKey: process.env.RELAYER_PRIVATE_KEY || '',
    contractAddress: process.env.VOTING_CONTRACT_ADDRESS || '',
    chainId: Number(process.env.BLOCKCHAIN_CHAIN_ID) || 11155111,
    explorerUrl: process.env.BLOCKCHAIN_EXPLORER_URL || 'https://sepolia.etherscan.io',
    voterHashSalt: process.env.VOTER_HASH_SALT || process.env.JWT_SECRET || '',
  },
};

/**
 * Ensures required variables are present before the server starts.
 */
function validateEnv() {
  const required = ['MONGODB_URI', 'JWT_SECRET'];

  if (env.isProduction) {
    required.push('JWT_REFRESH_SECRET');
  }

  const missing = required.filter((key) => !process.env[key]);

  if (missing.length > 0) {
    throw new Error(
      `Missing required environment variables: ${missing.join(', ')}`,
    );
  }
}

module.exports = { env, validateEnv };
