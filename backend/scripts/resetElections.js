/**
 * Deletes ALL elections (and with them every candidate) and all votes cast in
 * them. Voters and admins are NOT touched. Meant for clearing test data.
 *
 * It only counts unless you confirm:
 *   npm run reset-elections                 (shows what would be deleted)
 *   npm run reset-elections -- --yes        (deletes it)
 *
 * It uses MONGODB_URI from backend/.env or the environment, so point it at
 * the database you mean. Elections that were recorded on the Ethereum
 * blockchain stay there forever: nobody can delete a blockchain record. That
 * is the point of the blockchain: after this, the old elections no longer match
 * it. Fine for test data, never do it for a real election.
 */
const { connectDatabase, disconnectDatabase } = require('../src/config/database');
const { Election } = require('../src/models/Election');
const { Vote } = require('../src/models/Vote');

async function main() {
  const confirmed = process.argv.includes('--yes');

  await connectDatabase();

  const elections = await Election.find({}, 'title status').lean();
  const votes = await Vote.countDocuments();

  console.log(`Elections: ${elections.length}`);
  elections.forEach((election) => console.log(`  - ${election.title} (${election.status})`));
  console.log(`Votes: ${votes}`);

  if (!confirmed) {
    console.log('\nNothing was deleted. Run again with --yes to delete the data above.');
    return;
  }

  // The model refuses to delete votes on purpose; this script is the one
  // deliberate exception, so it talks to the collection directly.
  // With a live backup configured, tell it too, or it would bring everything back.
  const mirror = require('../src/services/mirrorService');
  await mirror.forget('elections', {});
  await mirror.forget('votes', {});

  const deletedVotes = await Vote.collection.deleteMany({});
  const deletedElections = await Election.deleteMany({});
  console.log(
    `\nDeleted ${deletedElections.deletedCount} elections and ${deletedVotes.deletedCount} votes.`,
  );
}

main()
  .catch((error) => {
    console.error(error.message || error);
    process.exitCode = 1;
  })
  .finally(disconnectDatabase);
