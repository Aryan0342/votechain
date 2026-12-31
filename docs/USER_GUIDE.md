# User Guide

- [Voters](#voters)
- [Candidates](#candidates)
- [Administrators](#administrators)

---

## Voters

Before you start, you need your CNIC, an email address and a phone with a front camera. The election office must have added you to the voter list.

### 1. Create an account

1. Open the app and choose English or Urdu.
2. Tap **Create account**.
3. Enter your name and CNIC exactly as on your card, then your email, phone number and a password of at least 8 characters.
4. If the app asks for a code, enter the 6-digit code sent to your email. It is valid for 10 minutes.

<img src="screenshots/mobile/register.png" width="230" alt="Registration form"> <img src="screenshots/mobile/upload-cnic.png" width="230" alt="CNIC upload">

### 2. Verify your identity

1. Photograph or upload the front and back of your CNIC.
2. Compare the details the app read with your card, and correct any mistake.
3. Complete the face check: keep your face in the oval, blink, and turn your head when asked. Good light helps.
4. Submit.

If your selfie matches your photo on the voter list, you are approved immediately. Otherwise an administrator reviews your documents. If you are rejected, you can submit again.

### 3. Vote

1. Sign in with your **email** and password.
2. Open a live election and tap **Cast Your Vote**.
3. Select a candidate. **View Profile** shows the manifesto.
4. Check your choice and tap **Confirm and cast vote**.

> You can vote once in each election, and a vote cannot be changed.

<img src="screenshots/mobile/election-details.png" width="230" alt="Election details"> <img src="screenshots/mobile/ballot.png" width="230" alt="Ballot"> <img src="screenshots/mobile/confirm-vote.png" width="230" alt="Confirm vote">

### 4. Receipt and results

The receipt shows your choice and the blockchain status. **Verify on Etherscan** opens the public record. If the vote is still being recorded, your vote is already saved and the link appears shortly after.

You can open the receipt again from the elections list. Your receipt shows who you voted for, so keep it private.

Results appear under **View Results** after voting ends.

<img src="screenshots/mobile/receipt.png" width="230" alt="Receipt"> <img src="screenshots/mobile/results.png" width="230" alt="Results">

### Problems

| Message | What to do |
|---------|------------|
| "This CNIC is not on the voter list" | Check the number, or contact the election office |
| "The name does not match the voter list" | Enter your name exactly as on your CNIC |
| "Your selfie does not match…" | Repeat the face check in good light, facing the camera |
| "Not eligible for this election" | The election is only for certain groups |
| Forgotten password | Password reset is not available yet; contact the election office |

---

## Candidates

The election office gives you an email and password. On the first screen tap **Login as a candidate**. Candidates cannot vote with this account.

| Tab | What you can do |
|-----|-----------------|
| **My elections** | See your elections and, after voting ends, your votes, share and position |
| **Concerns** | Report a problem and read the answer |
| **Profile** | Edit your manifesto and change your password |

**Check my result** runs a new audit of a finished election. It confirms that nobody voted twice, that no vote was changed, and that the numbers match the blockchain.

**Concerns:** tap **Raise a concern**, choose the election and describe the problem. Questions about the count, missing votes or ineligible voters in a finished election are normally answered at once with proof. Tap **I am not satisfied** to have a person review the answer.

<img src="screenshots/mobile/candidate-home.png" width="230" alt="Candidate home"> <img src="screenshots/mobile/candidate-audit.png" width="230" alt="Candidate result check">

---

## Administrators

Open the admin panel in a browser and sign in. Admin accounts are created by the technical team ([Installation Guide](INSTALLATION.md#4-first-admin-account)).

A normal election follows these steps:

1. Add people to the voter list.
2. Review voters who were not approved automatically.
3. Create the election and add candidates.
4. Publish it.
5. Follow the results, then run the audit.

### Voter list

**Voters → Voter list** holds everyone who may register.

- **Add voter** adds one person. Only the CNIC and name are required.
- **Import list** reads an `.xlsx` or `.csv` file:

  ```csv
  cnic,name,father name,date of birth,gender,group
  35202-1234567-1,Ayesha Demo,Sample Father,01-01-2000,Female,Student Council; CS Society
  ```

- **Import photos** adds many photos at once. Name each file after the CNIC, for example `35202-1234567-1.jpg`. Use clear, front-facing photos with one face; without a photo the voter needs manual approval.
- **Groups** decide who may vote in restricted elections.

![Voter list](screenshots/admin/voter-list.png)

### Reviewing voters

1. Open **Voters** and choose **Pending Approval**.
2. Open a voter. Compare the CNIC images with the details, and the selfie with the voter-list photo.
3. Choose **Approve**, or **Reject** with a reason. The voter sees the reason.

You can change the status later. A voter who has already voted cannot be deleted.

![Voter review](screenshots/admin/voter-review.png)

### Candidates

**Candidates → Add Candidate** saves a name, party, symbol, symbol picture and manifesto. You can choose an election now or add the candidate to one later.

**Create login** gives the candidate access to the app. The password is shown only once, so pass it on before closing the window.

### Elections

1. **Create election:** enter the title, description, start and end.
2. Choose who can vote: everyone on the voter list, or only selected groups.
3. Add at least two candidates.
4. **Publish.** The election is recorded on the blockchain automatically.

| After | You can no longer change |
|-------|--------------------------|
| Publishing | Who can vote, and normally the list of candidates |
| Voting starts | Candidates and the start date |
| Closing | Anything |

Check the names, symbols and dates before you publish. **Close election** ends voting early and cannot be undone.

![Create election](screenshots/admin/create-election.png)

### Results and audit

The election page shows live results. Voters and candidates see them only after voting ends.

- **Matches the blockchain** means the database and the public record agree.
- **Run audit** re-checks every vote. **PDF report** can be shared with candidates; **Vote list (CSV)** contains no voter names.

| Verdict | Meaning |
|---------|---------|
| Verified | Everything matches |
| Verified with notes | No tampering found, but read the notes |
| Discrepancy found | Investigate before announcing the result |

<img src="screenshots/admin/audit.png" width="520" alt="Audit result">

### Concerns

**Concerns** lists reports from candidates. Start with **Needs attention**. Open one, choose a status and write a short answer; the election is audited again when you close it.

### Warnings

| Banner | What to do |
|--------|------------|
| Votes are missing | Open the election and use **Restore votes from blockchain**, then find out how they were lost |
| Wallet balance is low | Send Sepolia test ETH to the relayer address shown |
| Votes are pending | Usually resolves itself; otherwise check the balance and the network |
