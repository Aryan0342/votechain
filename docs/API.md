# API Documentation

REST API of the VoteChain backend, used by the mobile app and the admin panel.

- **Base URL:** `http://localhost:5000/api/v1` for local development
- **Format:** JSON, except image uploads (`multipart/form-data`) and file downloads
- **Routes in code:** [`backend/src/routes/`](../backend/src/routes)

## Conventions

### Authentication

Sign in with `POST /auth/login` and send the returned token with every other request:

```
Authorization: Bearer <token>
```

The token is a JWT, valid for one hour by default (`JWT_EXPIRES_IN`). After that the user signs in again.

The **Access** column below means:

| Access | Who |
|--------|-----|
| Public | No token |
| Signed in | Any account |
| Voter | Approved and verified voter |
| Candidate | Role `candidate` |
| Admin | Role `admin` or `super_admin` |

### Response format

```json
{ "success": true, "message": "Login successful", "data": {}, "errors": null }
```

On failure `success` is `false`, `message` explains the problem, and `errors` may list the invalid fields.

### Status codes

| Code | Meaning |
|------|---------|
| `200`, `201` | Success, created |
| `400` | Bad request, for example a missing file or an expired code |
| `401` | Wrong login, or a missing, invalid or expired token |
| `403` | Not allowed |
| `404` | Not found |
| `409` | Conflict with the current state, for example already voted |
| `413` | Photo too large |
| `422` | Invalid input |
| `429` | Too many attempts |
| `502`, `503` | OCR service failed or is unavailable; ledger busy |

### Rate limits

Per IP address in 15 minutes: 30 failed sign-ins, 60 registrations, 200 email-code requests, 3000 requests in total.

## Health

| Method | Path | Access | Purpose |
|--------|------|--------|---------|
| GET | `/health` | Public | Checks that the API is running |

## Authentication

| Method | Path | Access | Purpose |
|--------|------|--------|---------|
| POST | `/auth/register` | Public | Create a voter account |
| POST | `/auth/login` | Public | Sign in and receive a token |
| GET | `/auth/me` | Signed in | Own profile |
| POST | `/auth/email/send-code` | Signed in | Send a 6-digit code by email |
| POST | `/auth/email/verify` | Signed in | Verify the email. Body: `code` |
| POST | `/auth/email/change` | Signed in | Correct the email before it is verified. Body: `email` |

**Register**

```json
{
  "fullName": "Ayesha Demo",
  "email": "voter@example.com",
  "phoneNumber": "+92 300 0000000",
  "password": "at-least-8-characters",
  "cnic": "35202-1234567-1"
}
```

The CNIC must be on the voter list and the name must match it (`403` otherwise). `409` means the email, CNIC or voter-list entry is already used.

**Login**

```json
{ "email": "voter@example.com", "password": "at-least-8-characters" }
```

```json
{ "user": { "_id": "...", "fullName": "Ayesha Demo", "role": "voter", "approvalStatus": "pending" }, "token": "eyJ..." }
```

**Email codes** are valid for 10 minutes and 5 attempts. A new one can be sent after 60 seconds, up to 10 per day.

## Identity verification

| Method | Path | Access | Purpose |
|--------|------|--------|---------|
| POST | `/verification/cnic/check` | Signed in | Check early that a scanned CNIC can be used. Body: `cnicNumber` |
| POST | `/verification/documents` | Signed in | Upload `cnicFront`, `cnicBack` and `selfie` (JPEG, PNG or WebP, 3 MB each) |
| GET | `/verification/documents` | Signed in | Which images are stored |
| POST | `/verification/submit` | Signed in | Submit for verification. Body: `cnicNumber` |
| GET | `/verification/status` | Signed in | Current status |
| POST | `/verification/extract` | Signed in | Read a CNIC with the optional OCR service. Field: `image`. Not used by the app, which reads the card on the phone |

All `POST` endpoints here need a verified email when email verification is on.

`/verification/submit` compares the selfie with the voter-list photo:

| Result | What happens |
|--------|--------------|
| Match | The voter is approved automatically |
| Unclear, or no photo on the list | An admin reviews the voter |
| Different person | `422`, try again. After three different selfies an admin decides |

## Elections

| Method | Path | Access | Purpose |
|--------|------|--------|---------|
| GET | `/elections` | Signed in | List elections. Only admins see drafts |
| GET | `/elections/:id` | Signed in | One election with its candidates |
| POST | `/elections` | Admin | Create a draft. Body: `title`, `startDate`, `endDate`, optional `description`, `eligibleGroups` |
| PATCH | `/elections/:id` | Admin | Change details |
| PATCH | `/elections/:id/status` | Admin | Body: `status` = `draft`, `published` or `closed` |
| DELETE | `/elections/:id` | Admin | Delete a draft |
| POST | `/elections/:id/candidates` | Admin | Add a candidate. Body: `name`, optional `party`, `symbol`, `symbolImage`, `manifesto` |
| PATCH | `/elections/:id/candidates/:candidateId` | Admin | Edit a candidate |
| DELETE | `/elections/:id/candidates/:candidateId` | Admin | Remove a candidate |

Rules, answered with `409` when broken:

- Publishing needs at least two candidates and an end date in the future.
- After publishing, who can vote is fixed. Once the election is on the blockchain, candidates cannot be added or removed.
- After voting starts, candidates and the start date are locked.
- Only drafts can be deleted, and closed elections cannot be changed.

## Voting and results

| Method | Path | Access | Purpose |
|--------|------|--------|---------|
| POST | `/elections/:id/votes` | Voter | Cast the vote. Body: `candidateId` |
| GET | `/elections/:id/votes/me` | Signed in | Own receipt |
| GET | `/elections/:id/results` | Signed in | Results. Admins at any time, others after voting ends |

The receipt returned after voting:

```json
{
  "receiptId": "...",
  "electionTitle": "Student Council President 2026",
  "candidateName": "Sana Demo",
  "candidateParty": "Progress Panel",
  "sequence": 12,
  "receiptHash": "64 hex characters",
  "previousHash": "64 hex characters",
  "castAt": "2026-12-31T12:00:00.000Z",
  "blockchain": {
    "status": "submitted",
    "txHash": "0x...",
    "blockNumber": null,
    "explorerUrl": "https://sepolia.etherscan.io/tx/0x..."
  }
}
```

`403` means the voter is not approved or not eligible for this election. `409` means they already voted or voting is not open.

For admins, results also contain `ledger` (is the hash chain intact) and `blockchain` (does the database match the contract).

## Blockchain

| Method | Path | Access | Purpose |
|--------|------|--------|---------|
| GET | `/blockchain/config` | Signed in | Contract address, chain and explorer |
| GET | `/blockchain/status` | Admin | Wallet balance, last error, pending votes, missing votes, backup status |
| POST | `/elections/:id/blockchain/sync` | Admin | Send pending votes now |
| POST | `/elections/:id/blockchain/restore` | Admin | Rebuild lost votes from the blockchain |

## Admin: voters

| Method | Path | Purpose |
|--------|------|---------|
| GET | `/admin/stats` | Numbers for the dashboard |
| GET | `/admin/voters` | List voters. Query: `verificationStatus`, `approvalStatus`, `search`, `page`, `limit` (up to 100) |
| GET | `/admin/voters/:id` | One voter |
| GET | `/admin/voters/:id/documents/:document` | Image: `cnicFront`, `cnicBack` or `selfie` |
| GET | `/admin/voters/:id/registry-portrait` | The voter's photo from the voter list |
| PATCH | `/admin/voters/:id/approve` | Approve a submitted voter |
| PATCH | `/admin/voters/:id/reject` | Reject a submitted voter. Body: `reason` |
| PATCH | `/admin/voters/:id/status` | Set the status by hand. Body: `status` = `approved`, `rejected`, `pending` or `not_started`; `reason` when rejected |
| DELETE | `/admin/voters/:id` | Delete a voter who has not voted |

## Admin: voter list

| Method | Path | Purpose |
|--------|------|---------|
| GET | `/admin/registry` | List entries. Query: `search`, `group`, `claimed` (`yes`/`no`), `page`, `limit` |
| GET | `/admin/registry/groups` | All group names |
| POST | `/admin/registry` | Add a person. Body: `cnic`, `fullName`, optional `fatherName`, `dateOfBirth`, `gender`, `groups`, `city`, `constituency` |
| POST | `/admin/registry/import` | Add up to 5000 people. Body: `rows` |
| PATCH | `/admin/registry/:id` | Edit an entry |
| DELETE | `/admin/registry/:id` | Remove an entry without an account |
| GET, PUT, DELETE | `/admin/registry/:id/portrait` | Read, set or remove the photo. Body for `PUT`: `image` (data URI, up to 600 KB) |
| PUT | `/admin/registry/portrait-by-cnic` | Set a photo by CNIC. Body: `cnic`, `image` |

## Admin: candidates

| Method | Path | Purpose |
|--------|------|---------|
| GET, POST | `/candidates` | List or create candidate profiles |
| PATCH, DELETE | `/candidates/:id` | Edit or delete a profile |
| PUT | `/candidates/:id/account` | Create or reset the login. Body: `email`, `password` |
| DELETE | `/candidates/:id/account` | Remove the login |

## Admin: audits and concerns

| Method | Path | Purpose |
|--------|------|---------|
| GET | `/admin/elections/:id/audit` | Audit report. Add `.pdf` or `.csv` to download it |
| GET | `/admin/complaints` | List concerns. Query: `status` |
| GET | `/admin/complaints/:id` | One concern |
| PATCH | `/admin/complaints/:id` | Answer. Body: `status`, `response` |

## Candidate

| Method | Path | Purpose |
|--------|------|---------|
| GET | `/candidate/me` | Own profile, elections and results |
| PATCH | `/candidate/me` | Edit `manifesto` or `symbolImage` |
| PATCH | `/candidate/password` | Body: `currentPassword`, `newPassword` |
| GET | `/candidate/elections/:id/audit` | Audit of a finished election they stood in. Add `.pdf` or `.csv` to download it |
| GET | `/candidate/complaints` | Own concerns |
| POST | `/candidate/complaints` | Raise a concern. Body: `category`, `subject`, `description`, optional `electionId` |
| POST | `/candidate/complaints/read` | Mark answers as read |
| POST | `/candidate/complaints/:id/reopen` | Ask for a manual review. Body: optional `note` |
