// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title VoteChainVoting
/// @notice Immutable on-chain ledger of VoteChain elections and votes.
///
/// - The `owner` (admin wallet) deploys the contract and can rotate the relayer.
/// - The `relayer` (backend wallet) records votes after off-chain eligibility
///   checks and also creates / closes elections automatically when the admin
///   publishes them, so nobody has to sign a transaction by hand. It can only
///   add votes, never edit or remove them.
/// - There is no function that changes or deletes a recorded vote, so once a
///   vote is on-chain nobody (admin, backend or anyone else) can alter it.
/// - Only keccak256 hashes are stored: no CNIC, name or any personal data.
contract VoteChainVoting {
    struct Election {
        bool exists;
        bool closed;
        uint256 totalVotes;
        uint256 createdAt;
        uint256 closedAt;
        bytes32[] candidates;
    }

    address public immutable owner;
    address public relayer;

    mapping(bytes32 => Election) private elections;
    mapping(bytes32 => mapping(bytes32 => bool)) private validCandidate;
    mapping(bytes32 => mapping(bytes32 => uint256)) private tally;
    mapping(bytes32 => mapping(bytes32 => bool)) private hasVoted;

    event ElectionCreated(bytes32 indexed electionId, bytes32[] candidates, uint256 createdAt);
    event VoteRecorded(
        bytes32 indexed electionId,
        bytes32 indexed candidateId,
        bytes32 indexed voterHash,
        uint256 castAt
    );
    event ElectionClosed(bytes32 indexed electionId, uint256 totalVotes, uint256 closedAt);
    event RelayerChanged(address indexed relayer);

    error NotOwner();
    error NotRelayer();
    error NotAuthorized();
    error ElectionExists();
    error ElectionNotFound();
    error ElectionIsClosed();
    error InvalidCandidate();
    error AlreadyVoted();
    error NoCandidates();
    error ZeroAddress();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    modifier onlyOwnerOrRelayer() {
        if (msg.sender != owner && msg.sender != relayer) revert NotAuthorized();
        _;
    }

    constructor(address initialRelayer) {
        if (initialRelayer == address(0)) revert ZeroAddress();
        owner = msg.sender;
        relayer = initialRelayer;
        emit RelayerChanged(initialRelayer);
    }

    /// @notice Owner can rotate the backend relayer wallet.
    function setRelayer(address newRelayer) external onlyOwner {
        if (newRelayer == address(0)) revert ZeroAddress();
        relayer = newRelayer;
        emit RelayerChanged(newRelayer);
    }

    /// @param electionId keccak256 of the off-chain election id
    /// @param candidateIds keccak256 of each off-chain candidate id
    function createElection(bytes32 electionId, bytes32[] calldata candidateIds)
        external
        onlyOwnerOrRelayer
    {
        if (elections[electionId].exists) revert ElectionExists();
        if (candidateIds.length == 0) revert NoCandidates();

        Election storage e = elections[electionId];
        e.exists = true;
        e.createdAt = block.timestamp;

        for (uint256 i = 0; i < candidateIds.length; i++) {
            validCandidate[electionId][candidateIds[i]] = true;
            e.candidates.push(candidateIds[i]);
        }

        emit ElectionCreated(electionId, candidateIds, block.timestamp);
    }

    /// @param voterHash keccak256 of (voter id, election id, secret salt)
    function recordVote(bytes32 electionId, bytes32 candidateId, bytes32 voterHash) external {
        if (msg.sender != relayer) revert NotRelayer();

        Election storage e = elections[electionId];
        if (!e.exists) revert ElectionNotFound();
        if (e.closed) revert ElectionIsClosed();
        if (!validCandidate[electionId][candidateId]) revert InvalidCandidate();
        if (hasVoted[electionId][voterHash]) revert AlreadyVoted();

        hasVoted[electionId][voterHash] = true;
        tally[electionId][candidateId] += 1;
        e.totalVotes += 1;

        emit VoteRecorded(electionId, candidateId, voterHash, block.timestamp);
    }

    /// @notice Permanently closes an election; no more votes are accepted.
    function closeElection(bytes32 electionId) external onlyOwnerOrRelayer {
        Election storage e = elections[electionId];
        if (!e.exists) revert ElectionNotFound();
        if (e.closed) revert ElectionIsClosed();

        e.closed = true;
        e.closedAt = block.timestamp;
        emit ElectionClosed(electionId, e.totalVotes, block.timestamp);
    }

    function getElection(bytes32 electionId)
        external
        view
        returns (
            bool exists,
            bool closed,
            uint256 totalVotes,
            uint256 createdAt,
            uint256 closedAt,
            bytes32[] memory candidates
        )
    {
        Election storage e = elections[electionId];
        return (e.exists, e.closed, e.totalVotes, e.createdAt, e.closedAt, e.candidates);
    }

    function getTally(bytes32 electionId, bytes32 candidateId) external view returns (uint256) {
        return tally[electionId][candidateId];
    }

    function hasVoterVoted(bytes32 electionId, bytes32 voterHash) external view returns (bool) {
        return hasVoted[electionId][voterHash];
    }
}
