# Hosted dev access checks

These manual and automated checks use the synthetic records created by
[seed_access_test.sql](../test-data/seed_access_test.sql) in
[appdoptame_dev](https://supabase.com/dashboard/project/uaiqnxrokvqegmuczjrr).

## Credentials

From the dev project's Settings > API Keys, copy the **publishable key**
(prefix `sb_publishable_`). The test endpoint is already in the script and
collection. Use the five test account passwords you set in Authentication.

The publishable key identifies the project client. A user's access token
determines that user's database and Storage permissions. Do not use a secret
key, legacy service-role key, DB password, management token, or JWT signing
secret in these tests.

## Automated checks

Python 3 is the only requirement. Run from the repository root:

```sh
python3 supabase/tests/check_dev_access.py --phase api
python3 supabase/tests/check_dev_access.py --phase account-access
python3 supabase/tests/check_dev_access.py --phase shelter-inventory
python3 supabase/tests/check_dev_access.py --phase storage
python3 supabase/tests/check_dev_access.py --phase identity-draft
```

Each run prompts for the publishable key and the passwords for the accounts
it checks without echoing them. No credential files or dependencies are required. The script keeps user
access tokens in memory, never prints them, and exits with a nonzero status
on a failed check. It targets only the dev project and rejects redirects.

The `account-access` phase checks that anonymous callers are denied and each
existing QA account receives its expected shelter and admin flags. It makes
no changes to app records. To cover pending and rejected representatives and
an account with both permissions, run [account_access_checks.sql](account_access_checks.sql)
against a local database with the migrations applied. Its fixtures are rolled back.

The `shelter-inventory` phase signs in as the two existing QA representatives
and runs the inventory query used by Flutter. It checks the selected shelter
and its exact listed and draft pets. It only reads app records.

Use `--verbose` to print request URLs and HTTP status codes without logging
credentials or response bodies. If Python on macOS reports an untrusted TLS
certificate, install the certificates for your Python distribution or point
`SSL_CERT_FILE` at an existing trusted CA bundle. Keep TLS verification enabled.

The Storage phase uses synthetic PNG files, tests listed versus draft pet
visibility, and removes the temporary avatars, pet photos and photo metadata
after the check. The identity-draft phase uploads both required synthetic ID
images for Adopter B and keeps them for the subsequent admin access test.

The identity-reviewed phase checks an already submitted verification. For
the complete identity lifecycle, use the workflow test below, which submits
the verification using the deployed RPC.

```sh
python3 supabase/tests/check_dev_access.py --phase identity-reviewed
```

This verifies that the admin can download the submitted files, the owner
retains access, and other adopters and shelters are denied. The retained
identity test files and fixtures are removed after hosted testing is complete.

## Pet listing Edge Function

Run the local handler tests with `node --test supabase/functions/list-pets/handler.test.mjs`.
For authenticated dev checks, run `python3 supabase/tests/check_dev_list_pets.py --verbose`.
See the [list-pets contract](../functions/list-pets/README.md) for filters and scope;
the script prompts for the publishable key and three QA passwords, tests signed
cover downloads, and cleans up only its own temporary QA images.

## Workflow integration checks

Run the first phase using the existing five QA accounts:

```sh
SSL_CERT_FILE=/opt/homebrew/etc/ca-certificates/cert.pem \
python3 supabase/tests/check_dev_workflows.py --phase identity --verbose
```

The script rejects Adopter B's old synthetic pending verification whose files
were deleted, creates a fresh attempt, uploads both synthetic images, submits
and approves the new attempt, and checks that the original waiting adoption
becomes pending. It also verifies denied non-admin reviews, missing-image
validation, notification and history records, and idempotent retries.

Successful or partially completed runs can be resumed with the same command.
The new synthetic images and approved identity are retained for Flutter testing.

After identity testing, run the shelter and pet publishing phase:

```sh
SSL_CERT_FILE=/opt/homebrew/etc/ca-certificates/cert.pem \
python3 supabase/tests/check_dev_workflows.py --phase shelter --verbose
```

The script creates `QA Workflow Shelter` and `QA Workflow Pet` under the existing
Shelter A representative, verifies review and publication permissions, and
retains the listed pet for the adoption acceptance race. Re-running before
the adoption phase reuses these fixtures.

Run the final adoption phase after the shelter phase:

```sh
SSL_CERT_FILE=/opt/homebrew/etc/ca-certificates/cert.pem \
python3 supabase/tests/check_dev_workflows.py --phase adoption --verbose
```

The script creates the two verified applications and signs in the Shelter A
representative twice using the password entered once. It submits both acceptance
requests simultaneously using separate sessions and requires one HTTP 200 and
one HTTP 400 reservation conflict. It verifies the 14-day deadline, cancellation,
rejection, completion, availability, closure of remaining requests, notifications,
and history. A rerun after applications have been created uses a new named QA
pet so the original race evidence is preserved. QA records are retained for
Flutter testing and included in the eventual cleanup script.

## Postman

Use the desktop app with Local View and Local Vault. Import
[AppDoptame.dev.postman_collection.json](AppDoptame.dev.postman_collection.json)
and set its `publishable_key` variable to the dev publishable key.

Create these five secrets in Postman Local Vault. Restrict their allowed domain
to `uaiqnxrokvqegmuczjrr.supabase.co`, if prompted.

| Vault secret | Value |
|---|---|
| `appdoptame-adopter-a-password` | Adopter A test password |
| `appdoptame-adopter-b-password` | Adopter B test password |
| `appdoptame-shelter-a-password` | Shelter A test password |
| `appdoptame-shelter-b-password` | Shelter B test password |
| `appdoptame-admin-password` | Admin test password |

Enable Vault access for scripts and authorize this collection when prompted.
Send the requests in **1. Sign in** first. Their response scripts save access
tokens to Local Vault. The collection variables hold only fixture IDs and the
publishable key. Next send **2. API permissions** requests in order.

For **3. Storage downloads**, set `identity_object_key` to the synthetic
Adopter B document key after running the draft upload phase. Send the
owner and shelter requests immediately. Send the admin request after the
verification moves to pending. Inspect HTTP status and the Tests tab.

The sign-in response contains access and refresh tokens. Do not save Auth
response examples, share response screenshots, or export credentials.
Clear the temporary token secrets after the test session.
