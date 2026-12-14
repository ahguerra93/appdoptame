# AppDóptame backend roadmap

Development target is [appdoptame_dev](https://supabase.com/dashboard/project/uaiqnxrokvqegmuczjrr).
Keep schema and policy changes in [versioned migrations](migrations/). Update the checklist after verifying each deployment.

## 1. Database foundation

- [x] Apply and verify the profile, shelter, pet catalog, photo, favorite, verification, adoption, and notification tables in dev.
- [x] Support an optional profile avatar and use the pet species enum with `DOG` as the initial value.

## 2. Access and Storage

- [x] Add and locally test grants and row-level security for adopters, approved shelter representatives, and AppDóptame admins.
- [x] Define separate private buckets for avatars, pet photos, and identity images. Store provider, bucket, and object keys in Postgres.
- [x] Limit the shelter's applicant view to verified requests for its own pets. Share the applicant's name, mobile number, and city.
- [x] Deploy the [access and Storage migration](migrations/20261209195545_add_access_and_storage_policies.sql) to dev. Verified the migration history, 25 app policies, nine image policies, and all three private buckets.
- [x] Verify authenticated API requests and actual image uploads and downloads in dev with test accounts.
  - [x] Create five dev Auth users for two adopters, two shelter representatives, and one AppDóptame admin. All five email addresses are confirmed.
  - [x] Prepare the [automated dev checks and Postman collection](tests/README.md). Credentials are entered locally.
  - [x] Verify email/password sign-in for all five test users against hosted dev.
  - [x] Seed and verify synthetic test data in dev using [seed_access_test.sql](test-data/seed_access_test.sql). Five profiles, one admin, two approved shelters, four pets (two listed and two drafts), three approved identities, one draft identity, three adoption requests, two favorites, and two notifications.
  - [x] Test hosted API access with each user's session. Profile and favorite isolation, listed and draft pet visibility, cross-shelter isolation, minimized applicant contact data, and blocked direct status changes all passed.
  - [x] Test hosted avatar and pet photo uploads and downloads, cross-account upload and read denial, cross-shelter upload denial, listed and draft pet photo visibility, and cleanup. Verified that temporary objects and photo records were removed.
  - [x] Test both synthetic identity image uploads as Adopter B and confirm that the owner can download them while the admin, other adopter and both shelters are denied during draft.
  - [x] Submit Adopter B's synthetic verification in dev via a trusted SQL update after confirming that both image objects and their metadata exist.
  - [x] Verified both submitted identity images in hosted dev. The owner and admin can download both files, while the other adopter and both shelters are denied.
  - [x] Manual Postman checks skipped by agreement. The automated hosted tests cover the API and Storage permissions.
  - [x] Remove all temporary QA Storage objects through Storage. Verified the two retained identity images were deleted.
  - [x] Retain the five QA Auth accounts and seeded database records in dev for Flutter integration testing. Defer database cleanup until that testing is complete.

## 3. Identity and adoption workflows

- [x] Add and deploy [identity and adoption workflow RPCs](migrations/20261210140942_add_identity_and_adoption_workflows.sql). Start or reuse an identity attempt, submit both uploaded images, and approve or reject as an admin. Identity approval promotes waiting adoption requests to pending.
- [x] Add admin shelter review, resubmission of rejected shelters, and publishing controls for approved shelter representatives.
- [x] Add submission and acceptance RPCs. Multiple applicants can apply while a pet is available. Acceptance reserves the pet, starts the 14-day review clock, and records the status change in one transaction. Flutter browsing should use `available_pets`.
- [x] Add rejection, cancellation and completion RPCs. Existing requests wait during reservation. Cancellation releases the pet; completion marks it adopted and closes remaining requests. No automatic release at the deadline. State changes create in-app notifications and adoption history.
- [x] Verified [local workflow checks](tests/workflow_checks.sql) and hosted database smoke checks with simulated user roles and rolled-back mutations. Verified RPC permissions and missing-image validation in dev.
- [x] Verify competing acceptance requests from two simultaneous sessions and run the new RPCs through authenticated HTTP requests against dev.
  - [x] Prepare the [identity workflow integration script](tests/check_dev_workflows.py) using the five existing QA accounts and local credential prompts. Verified initial execution and retries against simulated HTTP responses.
  - [x] Extend the workflow script with dedicated synthetic shelter/pet fixtures without consuming the original catalog or adoption requests. Verified initial execution and retries against simulated HTTP responses.
  - [x] Test identity reuse, rejection, resubmission with both synthetic image uploads, unauthorized review denial, admin approval, and promotion of awaiting adoption requests. Verified the rejected old attempt, the approved new attempt with both files, the promoted adoption request and its history, and both review notifications in hosted dev.
  - [x] Test shelter rejection, resubmission and approval, and publication, unpublication and ownership checks on the dedicated pet. Hosted checks passed and verified the approved shelter, listed pet and two review notifications.
  - [x] Prepare the adoption integration phase with two independent shelter sessions, simultaneous RPC calls, lifecycle checks and scoped retry fixtures. Verified initial execution and rerun against simulated HTTP responses.
  - [x] Submit applications from both verified adopters and send simultaneous acceptance requests from two authenticated shelter sessions. Hosted race returned one HTTP 200 and one HTTP 400 reservation conflict. Verified the 14-day deadline and blocked new applications.
  - [x] Test cancellation and renewed availability, rejection and completion of adoption requests, closure of waiting applications, and resulting history and notifications. Verified the final database state: one completed, one cancelled, one rejected and one closed-unavailable request. Both accepted requests had 14-day review deadlines; the adopted pet is absent from the available catalog.
  - [x] Record hosted workflow results and track the additional QA fixtures for eventual cleanup. The dedicated pet, four lifecycle requests, five accounts and original three adoption requests are retained for Flutter integration.

## 4. Flutter integration and notifications

- [x] Deploy the read-only account access RPC to dev. Verified expected flags for the five retained QA users under authenticated database roles and verified anonymous HTTP denial.
- [ ] Connect Flutter repositories to Supabase Auth, the Data API, and the workflow functions. Keep image storage behind a replaceable interface and UI state in Cubits.
- [x] Deploy [`list-pets`](functions/list-pets/README.md) Edge Function to dev. Supports paginated adopter catalog, attribute filters, approved shelter inventory, and batched signed cover-photo URLs. Local handler tests passed; hosted gateway rejects unauthenticated calls.
- [x] Run [authenticated hosted list-pets checks](tests/check_dev_list_pets.py). All checks passed (catalog and attribute filters, draft exclusion, invalid inputs, inventory ownership, pagination, signed listed and owned draft cover-image downloads, and cleanup of both temporary photos and metadata).
- [ ] Integrate `list-pets` into the Flutter repositories, including cover-photo rendering and pagination.
- [ ] Connect in-app notifications and add push delivery through an Edge Function.
- [x] Refresh Adopter B's retained dev identity fixture by rejecting the old attempt and approving a new attempt with both synthetic image files during hosted workflow testing.
- [ ] Run the end-to-end adopter, shelter representative, and admin flows against dev.
- [ ] After Flutter testing, remove temporary QA Storage files, run [cleanup_access_test.sql](test-data/cleanup_access_test.sql), and verify that the five QA Auth accounts and seeded database records are removed.
