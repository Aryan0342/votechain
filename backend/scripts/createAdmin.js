/**
 * Creates an admin account, or promotes an existing user to admin.
 *
 * Usage (uses MONGODB_URI from backend/.env or the environment):
 *   npm run create-admin -- --email admin@example.com
 *   npm run create-admin -- --email admin@example.com --name "Jane Admin" --phone 03001234567
 *   npm run create-admin -- --email admin@example.com --role admin
 *
 * The password for a new account is read from ADMIN_PASSWORD or prompted for.
 */
const readline = require('readline');
const { env } = require('../src/config/env');
const { connectDatabase, disconnectDatabase } = require('../src/config/database');
const { User, ROLES, APPROVAL_STATUSES } = require('../src/models/User');
const { hashPassword } = require('../src/utils/password');

const ADMIN_ROLES = [ROLES.ADMIN, ROLES.SUPER_ADMIN];

function parseArgs(argv) {
  const args = {};

  for (let i = 0; i < argv.length; i += 1) {
    if (argv[i].startsWith('--')) {
      args[argv[i].slice(2)] = argv[i + 1];
      i += 1;
    }
  }

  return args;
}

function promptHidden(question) {
  return new Promise((resolve) => {
    const rl = readline.createInterface({
      input: process.stdin,
      output: process.stdout,
      terminal: true,
    });

    rl.stdoutMuted = false;
    rl._writeToOutput = (text) => {
      rl.output.write(rl.stdoutMuted ? '' : text);
    };

    rl.question(question, (answer) => {
      rl.close();
      process.stdout.write('\n');
      resolve(answer);
    });
    rl.stdoutMuted = true;
  });
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  const email = args.email?.trim().toLowerCase();
  const role = args.role || ROLES.SUPER_ADMIN;

  if (!email) {
    throw new Error('--email is required');
  }

  if (!ADMIN_ROLES.includes(role)) {
    throw new Error(`--role must be one of: ${ADMIN_ROLES.join(', ')}`);
  }

  if (!env.mongodbUri) {
    throw new Error('MONGODB_URI is not set');
  }

  await connectDatabase();

  const existing = await User.findOne({ email });

  if (existing) {
    existing.role = role;
    existing.approvalStatus = APPROVAL_STATUSES.APPROVED;
    await existing.save();
    console.log(`Promoted ${email} to ${role}.`);
    return;
  }

  if (!args.name || !args.phone) {
    throw new Error('No user with that email. Pass --name and --phone to create one.');
  }

  const password =
    process.env.ADMIN_PASSWORD || (await promptHidden('Password (min 8 chars): '));

  if (!password || password.length < 8) {
    throw new Error('Password must be at least 8 characters');
  }

  await User.create({
    fullName: args.name,
    email,
    phoneNumber: args.phone,
    password: await hashPassword(password),
    role,
    approvalStatus: APPROVAL_STATUSES.APPROVED,
  });

  console.log(`Created ${role} account for ${email}.`);
}

main()
  .catch((error) => {
    console.error(`[create-admin] ${error.message}`);
    process.exitCode = 1;
  })
  .finally(() => disconnectDatabase());
