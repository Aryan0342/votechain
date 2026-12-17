# Voter list and candidate accounts

## Voter list (registry)
* Admin panel -> **Voter List**: add people one by one or import a CSV (`cnic, name, father name, date of birth, gender` (only CNIC and name are required)).
* Registration in the app asks for the CNIC. The server accepts it only if the CNIC is on the list, the entered name matches the list (extra/missing middle names and one-letter typos are tolerated), and nobody registered with that entry yet.
* In the CNIC scan step the scanned CNIC must equal the registered one. When it does, the server compares the live selfie with the person's photo on the Voter List: a match approves the voter automatically, an unclear result (or no photo on the list) waits for an admin, and a different face is refused; after three such selfies an admin decides. The result is shown in the voter's details in the admin panel. Add clear, front-facing photos with one face.
* Env: `REQUIRE_VOTER_REGISTRY=false` turns the list check off; `AUTO_APPROVE_REGISTRY_MATCH=false` keeps manual approval; `REQUIRE_FACE_MATCH=false` approves without comparing faces.

## Candidate accounts
* Admin panel -> Candidates -> **Create login** (email + password, shown once). Same sign-in screen in the app; the role decides the home screen.
* A candidate sees their profile, the elections they are on, and (after voting ends) votes, share, position and a win banner. They can edit their manifesto (ballots that have not opened yet) and change their password. They cannot vote.
* Candidates are matched to ballot entries by name + party.

## Who can vote in which election (groups)
* The Voter List is global (it decides who can create an account). Each person can have **groups** (e.g. `Student Council`, `Union Council 12`); import them with a `group` column (several: `A; B`). Importing someone already on the list adds the group.
* When creating an election, "Who can vote" is either **Everyone on the voter list** (default) or **Only selected groups**. The choice is locked once the election is published.
* The server refuses votes from voters outside the groups (403); the app shows "Not eligible for this election". Results stay visible to everyone.
