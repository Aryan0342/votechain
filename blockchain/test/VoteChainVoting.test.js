const { expect } = require('chai');
const { ethers } = require('hardhat');

describe('VoteChainVoting', () => {
  const electionId = ethers.id('election-1');
  const alice = ethers.id('candidate-alice');
  const bob = ethers.id('candidate-bob');
  const voter1 = ethers.id('voter-1');
  const voter2 = ethers.id('voter-2');

  async function deploy() {
    const [owner, relayer, stranger] = await ethers.getSigners();
    const voting = await (await ethers.getContractFactory('VoteChainVoting')).deploy(relayer.address);
    return { voting, owner, relayer, stranger };
  }

  async function withElection() {
    const ctx = await deploy();
    await ctx.voting.createElection(electionId, [alice, bob]);
    return ctx;
  }

  it('sets owner and relayer on deploy', async () => {
    const { voting, owner, relayer } = await deploy();
    expect(await voting.owner()).to.equal(owner.address);
    expect(await voting.relayer()).to.equal(relayer.address);
  });

  it('rejects a zero-address relayer', async () => {
    const factory = await ethers.getContractFactory('VoteChainVoting');
    await expect(factory.deploy(ethers.ZeroAddress)).to.be.revertedWithCustomError(factory, 'ZeroAddress');
  });

  describe('createElection', () => {
    it('lets only the owner or relayer create an election', async () => {
      const { voting, stranger } = await deploy();
      await expect(voting.connect(stranger).createElection(electionId, [alice]))
        .to.be.revertedWithCustomError(voting, 'NotAuthorized');
    });

    it('creates an election with candidates', async () => {
      const { voting } = await withElection();
      const e = await voting.getElection(electionId);
      expect(e.exists).to.equal(true);
      expect(e.closed).to.equal(false);
      expect(e.candidates).to.deep.equal([alice, bob]);
    });

    it('rejects duplicates and empty candidate lists', async () => {
      const { voting } = await withElection();
      await expect(voting.createElection(electionId, [alice]))
        .to.be.revertedWithCustomError(voting, 'ElectionExists');
      await expect(voting.createElection(ethers.id('e2'), []))
        .to.be.revertedWithCustomError(voting, 'NoCandidates');
    });
  });

  describe('recordVote', () => {
    it('records a vote from the relayer and counts it', async () => {
      const { voting, relayer } = await withElection();
      await expect(voting.connect(relayer).recordVote(electionId, alice, voter1))
        .to.emit(voting, 'VoteRecorded');

      expect(await voting.getTally(electionId, alice)).to.equal(1n);
      expect(await voting.getTally(electionId, bob)).to.equal(0n);
      expect(await voting.hasVoterVoted(electionId, voter1)).to.equal(true);
      expect((await voting.getElection(electionId)).totalVotes).to.equal(1n);
    });

    it('only accepts votes from the relayer (not even the owner)', async () => {
      const { voting, owner, stranger } = await withElection();
      await expect(voting.connect(owner).recordVote(electionId, alice, voter1))
        .to.be.revertedWithCustomError(voting, 'NotRelayer');
      await expect(voting.connect(stranger).recordVote(electionId, alice, voter1))
        .to.be.revertedWithCustomError(voting, 'NotRelayer');
    });

    it('enforces one vote per voter per election', async () => {
      const { voting, relayer } = await withElection();
      await voting.connect(relayer).recordVote(electionId, alice, voter1);
      await expect(voting.connect(relayer).recordVote(electionId, bob, voter1))
        .to.be.revertedWithCustomError(voting, 'AlreadyVoted');
      // A vote can never be moved to another candidate.
      expect(await voting.getTally(electionId, alice)).to.equal(1n);
      expect(await voting.getTally(electionId, bob)).to.equal(0n);
    });

    it('rejects unknown elections and candidates', async () => {
      const { voting, relayer } = await withElection();
      await expect(voting.connect(relayer).recordVote(ethers.id('nope'), alice, voter1))
        .to.be.revertedWithCustomError(voting, 'ElectionNotFound');
      await expect(voting.connect(relayer).recordVote(electionId, ethers.id('mallory'), voter1))
        .to.be.revertedWithCustomError(voting, 'InvalidCandidate');
    });

    it('counts several voters independently', async () => {
      const { voting, relayer } = await withElection();
      await voting.connect(relayer).recordVote(electionId, alice, voter1);
      await voting.connect(relayer).recordVote(electionId, alice, voter2);
      expect(await voting.getTally(electionId, alice)).to.equal(2n);
    });
  });

  describe('relayer creates and closes elections (automatic mode)', () => {
    it('lets the relayer create and close an election', async () => {
      const { voting, relayer } = await deploy();
      await voting.connect(relayer).createElection(electionId, [alice, bob]);
      await voting.connect(relayer).recordVote(electionId, alice, voter1);
      await expect(voting.connect(relayer).closeElection(electionId)).to.emit(voting, 'ElectionClosed');
    });

    it('still lets a stranger do nothing', async () => {
      const { voting, stranger } = await withElection();
      await expect(voting.connect(stranger).recordVote(electionId, alice, voter1))
        .to.be.revertedWithCustomError(voting, 'NotRelayer');
    });
  });

  describe('closeElection', () => {
    it('lets only the owner close, and blocks further votes', async () => {
      const { voting, relayer, stranger } = await withElection();
      await expect(voting.connect(stranger).closeElection(electionId))
        .to.be.revertedWithCustomError(voting, 'NotAuthorized');

      await expect(voting.closeElection(electionId)).to.emit(voting, 'ElectionClosed');
      await expect(voting.connect(relayer).recordVote(electionId, alice, voter1))
        .to.be.revertedWithCustomError(voting, 'ElectionIsClosed');
      await expect(voting.closeElection(electionId))
        .to.be.revertedWithCustomError(voting, 'ElectionIsClosed');
    });
  });

  describe('setRelayer', () => {
    it('lets only the owner rotate the relayer', async () => {
      const { voting, stranger } = await withElection();
      await expect(voting.connect(stranger).setRelayer(stranger.address))
        .to.be.revertedWithCustomError(voting, 'NotOwner');

      await voting.setRelayer(stranger.address);
      await voting.connect(stranger).recordVote(electionId, alice, voter1);
      expect(await voting.getTally(electionId, alice)).to.equal(1n);
    });
  });
});
