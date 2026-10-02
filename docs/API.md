# API

REST API endpoints, request/response formats, and authentication for the VoteChain backend.

Base URL: `/api/v1`

## Response Envelope

All endpoints return:

```json
{
  "success": true,
  "message": "Description of result",
  "data": {},
  "errors": null
}
```

Error responses set `success` to `false` and may include an `errors` array for validation failures.

---

## Health

### `GET /api/v1/health`

Infrastructure health probe.

**Response `200`**

```json
{
  "success": true,
  "message": "VoteChain API is running",
  "data": {
    "status": "ok",
    "timestamp": "2026-07-05T18:00:00.000Z"
  },
  "errors": null
}
```

---

## Authentication

### `POST /api/v1/auth/register`

Registers a new voter account.

**Body**

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| `fullName` | string | yes | Max 120 characters |
| `email` | string | yes | Must be unique |
| `phoneNumber` | string | yes | E.g. `+92 300 0000000` |
| `password` | string | yes | Min 8 characters |
| `cnic` | string | no | Format: `35202-1234567-1` |

**Response `201`**

```json
{
  "success": true,
  "message": "Registration successful",
  "data": {
    "user": {
      "_id": "...",
      "fullName": "Arslan Khalid",
      "email": "user@example.com",
      "phoneNumber": "+92 300 0000000",
      "role": "voter",
      "approvalStatus": "pending",
      "verificationStatus": "not_started",
      "faceRegistered": false,
      "createdAt": "...",
      "updatedAt": "..."
    }
  },
  "errors": null
}
```

**Errors**

| Status | Condition |
|--------|-----------|
| `409` | Email or CNIC already registered |
| `422` | Validation failed |

---

### `POST /api/v1/auth/login`

Authenticates a user and returns a JWT access token.

**Body**

| Field | Type | Required |
|-------|------|----------|
| `email` | string | yes |
| `password` | string | yes |

**Response `200`**

```json
{
  "success": true,
  "message": "Login successful",
  "data": {
    "user": {
      "_id": "...",
      "fullName": "Arslan Khalid",
      "email": "user@example.com",
      "phoneNumber": "+92 300 0000000",
      "role": "voter",
      "approvalStatus": "pending",
      "verificationStatus": "not_started",
      "faceRegistered": false
    },
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  },
  "errors": null
}
```

**Errors**

| Status | Condition |
|--------|-----------|
| `401` | Invalid email or password |
| `422` | Validation failed |

---

### `GET /api/v1/auth/me`

Returns the authenticated user's profile.

**Headers**

```
Authorization: Bearer <access_token>
```

**Response `200`**

```json
{
  "success": true,
  "message": "Profile retrieved successfully",
  "data": {
    "user": {
      "_id": "...",
      "fullName": "Arslan Khalid",
      "email": "user@example.com",
      "phoneNumber": "+92 300 0000000",
      "role": "voter",
      "approvalStatus": "pending",
      "verificationStatus": "not_started",
      "faceRegistered": false
    }
  },
  "errors": null
}
```

**Errors**

| Status | Condition |
|--------|-----------|
| `401` | Missing, invalid, or expired token |
| `404` | User not found |

---

## Verification

### `POST /api/v1/verification/extract`

Extracts CNIC fields from an uploaded image via the AI OCR service. **Authenticated users only.**

**Headers**

```
Authorization: Bearer <access_token>
Content-Type: multipart/form-data
```

**Body (multipart)**

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| `image` | file | yes | CNIC image (JPEG, PNG, WebP, or PDF) |

**Response `200`**

```json
{
  "success": true,
  "message": "CNIC extracted successfully",
  "data": {
    "rawText": ["PAKISTAN", "NATIONAL IDENTITY CARD", "..."],
    "parsed": {
      "name": "Arslan Khalid",
      "cnic": "35202-1234567-1",
      "dateOfBirth": "15 March 1998",
      "gender": "Male",
      "fatherName": "Muhammad Khalid"
    }
  },
  "errors": null
}
```

**Errors**

| Status | Condition |
|--------|-----------|
| `400` | Missing image or unsupported file type |
| `401` | Missing, invalid, or expired token |
| `502` | OCR service returned an unsuccessful result |
| `503` | Backend unable to reach AI service |

---

### `POST /api/v1/verification/submit`

Submits completed identity verification after face registration. **Authenticated users only.**

**Headers**

```
Authorization: Bearer <access_token>
```

**Body**

| Field | Type | Required | Notes |
|-------|------|----------|-------|
| `cnicNumber` | string | yes | Format: `35202-1234567-1` |
| `cnicFrontImageUrl` | string | yes | URL of CNIC front image |
| `cnicBackImageUrl` | string | yes | URL of CNIC back image |

**Response `201`**

```json
{
  "success": true,
  "message": "Verification submitted successfully",
  "data": {
    "status": {
      "verificationStatus": "pending",
      "approvalStatus": "pending",
      "faceRegistered": true,
      "cnic": "35202-1234567-1",
      "cnicFrontImageUrl": "https://placeholder.votechain.local/uploads/cnic-front.jpg",
      "cnicBackImageUrl": "https://placeholder.votechain.local/uploads/cnic-back.jpg",
      "verificationSubmittedAt": "2026-07-08T02:00:00.000Z"
    }
  },
  "errors": null
}
```

**Side effects**

- Sets `verificationStatus` to `pending`
- Sets `faceRegistered` to `true`
- Stores CNIC number, image URLs, and submission timestamp

**Errors**

| Status | Condition |
|--------|-----------|
| `401` | Missing, invalid, or expired token |
| `409` | Verification already submitted, or CNIC already registered |
| `422` | Validation failed |

---

### `GET /api/v1/verification/status`

Returns the authenticated user's verification status. **Authenticated users only.**

**Headers**

```
Authorization: Bearer <access_token>
```

**Response `200`**

```json
{
  "success": true,
  "message": "Verification status retrieved successfully",
  "data": {
    "status": {
      "verificationStatus": "pending",
      "approvalStatus": "pending",
      "faceRegistered": true,
      "cnic": "35202-1234567-1",
      "cnicFrontImageUrl": "https://placeholder.votechain.local/uploads/cnic-front.jpg",
      "cnicBackImageUrl": "https://placeholder.votechain.local/uploads/cnic-back.jpg",
      "verificationSubmittedAt": "2026-07-08T02:00:00.000Z"
    }
  },
  "errors": null
}
```

**Errors**

| Status | Condition |
|--------|-----------|
| `401` | Missing, invalid, or expired token |
| `404` | User not found |

---

## Admin

All admin endpoints require `Authorization: Bearer <access_token>` for a user with role `admin` or `super_admin`. Other roles receive `403`.

| Method | Path | Purpose |
|--------|------|---------|
| `GET` | `/api/v1/admin/stats` | Voter counts (`total`, `pendingReview`, `approved`, `rejected`, `notStarted`) and election counts by phase |
| `GET` | `/api/v1/admin/voters` | Paginated voters. Query: `verificationStatus`, `approvalStatus`, `search` (name, email or CNIC), `page`, `limit` (max 100). Returns `{ items, pagination }` |
| `GET` | `/api/v1/admin/voters/:id` | One voter |
| `PATCH` | `/api/v1/admin/voters/:id/approve` | Sets `approvalStatus=approved`, `verificationStatus=verified` |
| `PATCH` | `/api/v1/admin/voters/:id/reject` | Body `{ "reason": "..." }` (required). Sets both statuses to `rejected` and stores `rejectionReason` |

Approve and reject only apply to voters whose `verificationStatus` is `pending` (otherwise `409`). A rejected voter can submit verification again, which resets both statuses to `pending`.

---

## Elections

All election endpoints require authentication. Voters only see `published` and `closed` elections; write operations require `admin` or `super_admin`.

| Method | Path | Purpose |
|--------|------|---------|
| `GET` | `/api/v1/elections` | List elections |
| `GET` | `/api/v1/elections/:id` | One election with its candidates |
| `POST` | `/api/v1/elections` | Create a draft. Body: `title`, `description?`, `startDate`, `endDate` (ISO 8601) |
| `PATCH` | `/api/v1/elections/:id` | Update details |
| `PATCH` | `/api/v1/elections/:id/status` | Body `{ "status": "draft" \| "published" \| "closed" }` |
| `DELETE` | `/api/v1/elections/:id` | Delete a draft |
| `POST` | `/api/v1/elections/:id/candidates` | Add candidate. Body: `name`, `party?`, `symbol?`, `manifesto?` |
| `PATCH` | `/api/v1/elections/:id/candidates/:candidateId` | Update candidate |
| `DELETE` | `/api/v1/elections/:id/candidates/:candidateId` | Remove candidate |

Each election includes a computed `phase`: `draft`, `upcoming`, `active`, `ended` or `closed`.

**Rules (`409` when violated)**

- Publishing needs at least 2 candidates and an end date in the future.
- Once voting starts (`active` / `ended`), candidates and the start date are locked and the election cannot return to draft.
- Only published elections can be closed; closed elections cannot be modified.
- Only drafts can be deleted.

---

## Voting

| Method | Path | Who | Purpose |
|--------|------|-----|---------|
| `POST` | `/api/v1/elections/:id/votes` | Voter (approved + verified) | Body `{ "candidateId": "..." }`. Casts the voter's single vote while the election phase is `active`. Returns `{ receipt }` |
| `GET` | `/api/v1/elections/:id/votes/me` | Voter | The voter's receipt for that election (`404` if not voted) |
| `GET` | `/api/v1/elections/:id/results` | Admin any time; voters after `ended` / `closed` | `{ results: { totalVotes, candidates: [{ candidateId, name, party, votes, percentage }], ledger? } }` — `ledger` (admins only) is `{ valid, length, latestHash, brokenAt }` |

**Receipt**

```json
{
  "receiptId": "…",
  "electionId": "…",
  "electionTitle": "Student Council 2026",
  "candidateId": "…",
  "candidateName": "Sara",
  "candidateParty": "Green",
  "sequence": 12,
  "receiptHash": "64-char hex SHA-256",
  "previousHash": "64-char hex SHA-256",
  "castAt": "2026-10-02T10:15:00.000Z"
}
```

Each election's votes form a hash chain in MongoDB: `receiptHash = SHA-256(previousHash | electionId | voterId | candidateId | sequence | castAt)`, starting from 64 zeros. Changing any stored vote breaks the chain, which `results.ledger.valid` reports. This is a tamper-evident ledger, not an on-chain blockchain.

Election list/detail responses include `hasVoted` (voters) or `votesCast` (admins). `GET /api/v1/admin/stats` includes `votesCast`.

**Errors:** `403` not an approved/verified voter · `404` election or candidate not found · `409` already voted or voting not open.

---

## Verification documents

| Method | Path | Who | Purpose |
|--------|------|-----|---------|
| `POST` | `/api/v1/verification/documents` | Authenticated user | `multipart/form-data` with any of `cnicFront`, `cnicBack`, `selfie` (JPEG/PNG/WebP, ≤ 3 MB each). Re-uploading replaces. `409` once verification is pending/verified |
| `GET` | `/api/v1/verification/documents` | Authenticated user | `{ documents: { cnicFront, cnicBack, selfie } }`, each `{ size, uploadedAt }` or `null` |
| `GET` | `/api/v1/admin/voters/:id/documents/:document` | Admin | Raw image (`document` = `cnicFront` \| `cnicBack` \| `selfie`), `Cache-Control: private, no-store` |

Images are stored in MongoDB (`verificationdocuments` collection), never on the container disk, and are never exposed through public URLs. `POST /verification/submit` now only needs `{ cnicNumber }` and returns `422` until both CNIC images are uploaded; `faceRegistered` is set when a liveness selfie exists. `GET /admin/voters/:id` includes the same `documents` summary.
