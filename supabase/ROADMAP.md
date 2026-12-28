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

- [x] Add and deploy [identity and adoption workflow RPCs](migrations/20261210140942_add_identity_and_adoption_workflows.sql), [request-scoped adoption identity review](migrations/20261214200129_scope_identity_reviews_to_adoption_requests.sql) and [request-scoped shelter identity review](migrations/20261214202416_scope_identity_reviews_to_shelter_registrations.sql). A shelter representative reviews the identity for one adoption request. An admin reviews the representative's identity for one shelter registration.
- [x] Run [request identity checks](tests/adoption_identity_checks.sql) in dev with simulated Storage objects and rolled-back records.
- [x] Run [shelter identity checks](tests/shelter_identity_checks.sql) in dev with simulated Storage objects and rolled-back records.
- [ ] Add standalone identity verification when the product enables it. The schema can represent an account-level attempt with both request links empty. Add a dedicated standalone review path and explicit upload and read policies for it. Keep the request-specific paths and shelter permissions in place. Decide separately whether standalone approval satisfies identity checks for a later adoption or shelter registration.
- [ ] Connect adoption document capture, resubmission and shelter review in Flutter. Run authenticated Storage and app checks with synthetic images.
- [ ] Connect shelter registration capture and admin document review in Flutter. Run authenticated Storage and app checks with synthetic images.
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

## 5. Google sign-in

Offer self-service registration through Google browser OAuth on Android and iOS in `appdoptame_dev`. Defer Sign in with Apple until the Apple Developer account is ready.

1. [x] **Google Auth Platform.** The dev Web application OAuth client was created. Its downloaded credentials list `https://uaiqnxrokvqegmuczjrr.supabase.co/auth/v1/callback` as an authorized redirect URI. The Flutter sign-in test will verify consent for `openid`, `email`, and `profile`. [Google provider setup](https://supabase.com/docs/guides/auth/social-sign-in/auth-google)
2. [x] **Supabase dev configuration.** Keep new signups enabled so first-time Google users can create an Appdóptame account.
   - [x] Verified Google is enabled with nonce checks and the email requirement in place.
   - [x] Added and verified the exact `com.ahg.appdoptame://auth/callback` redirect in dev. [Redirect URL configuration](https://supabase.com/docs/guides/auth/redirect-urls)
3. [x] **Flutter integration.** The Google button opens browser OAuth with PKCE. Android and iOS register the return URL. The existing `SessionCubit` prepares the profile with a duplicate-safe insert before GoRouter opens Inicio. Retry preserves the authenticated session and existing profile data. Collect additional details when a workflow needs them.
4. [ ] **Dev acceptance.** Test first-time and returning users, cancellation and retry, cold and warm OAuth callbacks, session restoration, and sign-out on both platforms. Verify eligible same-email accounts retain their user UUID, favorites, and access. Verify a new user with a verified Google email reaches Inicio without an additional email confirmation, gets exactly one profile even after retrying, and can save a favorite. [Identity linking](https://supabase.com/docs/guides/auth/auth-identity-linking)
   - [x] Verified the dev authorize endpoint redirects to Google with the project's HTTPS callback. Automated Flutter coverage exercises PKCE, cancellation and retry, and profile preparation before Inicio.
   - [x] Verified that synthetic return links target the installed iOS and Android builds with the app running and from a cold start. A live Google QA account is still needed to verify sign-up, favorites, and identity linking in dev.
5. [x] **Email and password registration policy.** Keep **Confirm email** enabled so users confirm ownership of addresses they enter at sign-up. The hosted dev project already has this setting enabled. Google sign-in proceeds directly when the provider supplies a verified email and Supabase establishes a session. [Supabase Auth settings](https://supabase.com/docs/guides/auth/general-configuration)
6. [ ] **Production release.** Configure production OAuth credentials and redirects, address Google branding, and implement the store account deletion requirements for in-app registration. Resolve Apple's equivalent login requirement before releasing Google sign-in on iOS. [Google production readiness](https://developers.google.com/identity/protocols/oauth2/production-readiness/overview) · [Apple App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) · [Google Play account deletion](https://support.google.com/googleplay/android-developer/answer/13327111)

### Deferred Apple sign-in

- [ ] Once Apple Developer access is ready, enable Sign in with Apple on the primary App ID `com.ahg.appdoptame`, add the bundle ID to the Supabase Apple provider, and add the native iOS entitlement and nonce-validated token exchange. Test Hide My Email during first-time and returning sign-ins. [Supabase Apple setup](https://supabase.com/docs/guides/auth/social-sign-in/auth-apple)
- [ ] For Android browser OAuth, confirm the App Store prerequisite, create a dev Services ID, register the Supabase dev domain and HTTPS callback, and configure the Services ID first in the Apple provider's client ID list. Generate the OAuth client secret and rotate it before expiry. [Apple web prerequisites](https://developer.apple.com/documentation/signinwithapple/configuring-your-environment-for-sign-in-with-apple)
