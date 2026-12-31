# Database Documentation

VoteChain uses **MongoDB** through Mongoose. The models are in [`backend/src/models/`](../backend/src/models).

## Overview

| Collection | Model | Contents |
|------------|-------|----------|
| `users` | `User` | Accounts of voters, candidates and admins |
| `voterregistries` | `VoterRegistry` | Official voter list: who may register |
| `registryportraits` | `RegistryPortrait` | Photos of people on the voter list |
| `verificationdocuments` | `VerificationDocument` | CNIC images and selfies of voters |
| `elections` | `Election` | Elections with their candidates |
| `candidateprofiles` | `CandidateProfile` | Reusable candidate list |
| `votes` | `Vote` | Hash-chained vote ledger |
| `complaints` | `Complaint` | Concerns raised by candidates |

```mermaid
erDiagram
    VoterRegistry ||--o| User : "claimed by"
    VoterRegistry ||--o| RegistryPortrait : "has photo"
    User ||--o{ VerificationDocument : uploads
    User ||--o{ Vote : casts
    Election ||--o{ Vote : receives
    CandidateProfile ||--o| User : "has login"
    User ||--o{ Complaint : raises
    Election |o--o{ Complaint : "is about"
```

Every document has an `_id` (ObjectId). Collections marked *timestamps* also have `createdAt` and `updatedAt`.

## users

*Timestamps.*

| Field | Type | Notes |
|-------|------|-------|
| `fullName` | String | Required, up to 120 characters |
| `email` | String | Required, unique, lowercase |
| `emailVerified` | Boolean | `false` until the code is entered. Missing on older accounts, which count as verified |
| `emailCode` | Object | Hash of the current code, expiry and attempt counters. Never returned |
| `password` | String | Required, bcrypt hash. Never returned |
| `phoneNumber` | String | Required |
| `cnic` | String | Unique when present, `35202-1234567-1` |
| `role` | String | `voter`, `candidate`, `admin`, `super_admin` |
| `approvalStatus` | String | `pending`, `approved`, `rejected` |
| `verificationStatus` | String | `not_started`, `pending`, `verified`, `rejected` |
| `faceRegistered` | Boolean | A liveness selfie was submitted |
| `faceMatch` | Object | `status`, `score`, `attempts`, `selfieHash`, `checkedAt`. Shown to admins only |
| `registryId` | ObjectId → `voterregistries` | Voter-list entry used to register |
| `candidateProfileId` | ObjectId → `candidateprofiles` | For candidate accounts |
| `cnicFrontImageUrl`, `cnicBackImageUrl` | String | From an earlier version; images are now in `verificationdocuments` |
| `verificationSubmittedAt`, `reviewedAt` | Date | |
| `reviewedBy` | ObjectId → `users` | Admin who reviewed the voter |
| `rejectionReason` | String | Shown to the voter |

A voter can vote only when `approvalStatus` is `approved` **and** `verificationStatus` is `verified`.

## voterregistries

*Timestamps.*

| Field | Type | Notes |
|-------|------|-------|
| `cnic` | String | Required, unique |
| `fullName` | String | Required; compared with the name entered at registration |
| `fatherName`, `dateOfBirth`, `gender`, `city`, `constituency` | String | Optional |
| `groups` | [String] | Decide which restricted elections the person may vote in |
| `hasPortrait` | Boolean | A photo is stored in `registryportraits` |
| `claimedBy`, `claimedAt` | ObjectId → `users`, Date | Set at registration: one entry, one account |

## registryportraits

*Timestamps.*

| Field | Type | Notes |
|-------|------|-------|
| `registry` | ObjectId → `voterregistries` | Required, unique |
| `contentType` | String | JPEG, PNG or WebP |
| `data` | Buffer | Image, up to 600 KB |

## verificationdocuments

One document per user and kind; a new upload replaces the old one.

| Field | Type | Notes |
|-------|------|-------|
| `user` | ObjectId → `users` | Required |
| `kind` | String | `cnic_front`, `cnic_back`, `selfie` |
| `contentType`, `size` | String, Number | |
| `data` | Buffer | Image, up to 3 MB. Only admins can open it |
| `uploadedAt` | Date | |

## elections

*Timestamps.*

| Field | Type | Notes |
|-------|------|-------|
| `title` | String | Required, up to 160 characters |
| `description` | String | Up to 2000 characters |
| `startDate`, `endDate` | Date | Required |
| `status` | String | `draft`, `published`, `closed` |
| `eligibleGroups` | [String] | Empty means every registered voter |
| `candidates` | [Candidate] | Embedded, see below |
| `createdBy` | ObjectId → `users` | |

**Embedded candidate:** `_id`, `name` (required), `party`, `symbol`, `symbolImage` (small base64 image), `manifesto`, and timestamps.

`phase` is calculated from the status and dates and is not stored: `draft`, `upcoming`, `active`, `ended` or `closed`.

## candidateprofiles

*Timestamps.* Fields: `name` (required), `party`, `symbol`, `symbolImage`, `manifesto`.

Adding a profile to an election **copies** its data, so each ballot is complete on its own. A profile is matched to its ballots by name and party.

## votes

| Field | Type | Notes |
|-------|------|-------|
| `election` | ObjectId → `elections` | Required |
| `voter` | ObjectId → `users` | Required |
| `candidateId` | ObjectId | Candidate inside the election |
| `sequence` | Number | 1, 2, 3 … within the election |
| `previousHash` | String | `receiptHash` of the vote before; 64 zeros for the first |
| `receiptHash` | String | SHA-256, see below |
| `castAt` | Date | |
| `chainStatus` | String | `none`, `pending`, `submitted`, `confirmed` |
| `txHash`, `blockNumber` | String, Number | Ethereum transaction |

### Hash chain

```
receiptHash = SHA-256(previousHash | electionId | voterId | candidateId | sequence | castAt)
```

Each vote includes the hash of the one before it, so changing a stored vote breaks the chain from that point. Removing the newest votes does not break the chain; comparing with the blockchain reveals that.

Votes are append-only: the model blocks update and delete queries, and only the blockchain fields change after saving. The one exception is the admin action **Restore votes from blockchain**, which rebuilds the ledger of an election.

## complaints

*Timestamps.*

| Field | Type | Notes |
|-------|------|-------|
| `candidateUser` | ObjectId → `users` | Required |
| `candidateName`, `electionTitle` | String | Copies for display |
| `election` | ObjectId → `elections` | Optional |
| `category` | String | `result_count`, `ineligible_voter`, `voters_blocked`, `votes_missing`, `other` |
| `subject`, `description` | String | Up to 120 and 2000 characters |
| `status` | String | `open`, `under_review`, `resolved`, `rejected` |
| `response`, `respondedBy`, `respondedAt` | String, String, Date | Answer |
| `auditVerdict`, `auditHash`, `auditAt`, `evidence` | String, String, Date, Mixed | Audit result attached to the answer |
| `autoResolved`, `escalated`, `reopened`, `answerUnread` | Boolean | |
| `history` | [Object] | `status`, `note`, `by`, `at` |

## Indexes

| Collection | Index | Purpose |
|------------|-------|---------|
| `votes` | `election + voter`, unique | **One vote per voter per election** |
| `votes` | `election + sequence`, unique | No two votes in the same place in the chain |
| `votes` | `voter` | A voter's own votes |
| `users` | `email`, unique; `cnic`, unique and sparse | No duplicate accounts |
| `voterregistries` | `cnic`, unique | No duplicate entries |
| `registryportraits` | `registry`, unique | One photo per person |
| `verificationdocuments` | `user + kind`, unique | One image of each kind |
| `elections` | `status + startDate` | Listing elections |
| `complaints` | `candidateUser`; `status + createdAt` | Listing concerns |

The `votes` indexes are created at every start. With `NODE_ENV=production` the others are **not** created automatically, so create them once by starting the backend against that database with `NODE_ENV=development`.

## Sensitive data

- Passwords are stored as bcrypt hashes, and email codes as keyed hashes.
- CNIC numbers, CNIC images, selfies and photos are personal data. Restrict database access and never use real data in demos or screenshots.
- No personal data is written to the blockchain, only hashes.

Backup and recovery: [BACKUP.md](BACKUP.md).
