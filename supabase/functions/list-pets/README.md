# `list-pets` — Flutter catalog and shelter inventory

Deployed to `appdoptame_dev` (`uaiqnxrokvqegmuczjrr`). Invoke via POST
`/functions/v1/list-pets` with the current user's JWT and publishable API key.
The function verifies the user via Auth and forwards that user's token to
PostgREST and Storage. It does not use a privileged key. The gateway also
requires a JWT (`verify_jwt: true`). No schema/storage policies changed.

## Request

```json
{
  "scope": "catalog",
  "shelter_id": "<shelter-uuid>",
  "size": "small",
  "age_group": ["puppy", "young"],
  "temperament": ["playful", "social"],
  "good_with_children": true,
  "page": 0,
  "page_size": 20
}
```

All fields are optional for catalog browsing. `scope: "shelter"` requires
`shelter_id` and an approved shelter owned by the caller; it lists all
listing statuses unless `listing_status` is specified. In catalog scope
`available_pets` excludes drafts, reserved/adopted pets and unapproved shelters.
The endpoint never accepts a table name or user ID supplied by the caller.

| Field | Accepted values |
| --- | --- |
| `scope` | `catalog` (default), `shelter` |
| `shelter_id` | UUID; required for shelter scope |
| `species` | `DOG` |
| `age_group` | `puppy`, `young`, `adult`, `senior` |
| `sex` | `male`, `female` |
| `size` | `small`, `medium`, `large` |
| `housing` | `house`, `apartment`, `both` |
| `energy` | `low`, `medium`, `high` |
| `temperament` | `playful`, `calm`, `affectionate`, `social`, `shy`, `protective`, `curious`, `independent`, `loving` |
| `good_with_children`, `good_with_other_pets`, `sterilized`, `vaccinations_up_to_date`, `dewormed` | Boolean |
| `listing_status` | `draft`, `listed`, `archived`, `adopted` (shelter scope only) |
| `page` | Zero-based integer, 0–10000, default 0 |
| `page_size` | Integer, 1–50, default 20 |

Enum filters accept a single string or a list. Values within a list match OR,
except temperament which requires all selected values. Different attributes
combine with AND. `housing: "house"` or `"apartment"` also matches pets
compatible with both. To represent the app's default `both`/any choices, omit
`sex` and `housing` entirely. Unselected boolean filters should be omitted;
`false` actively requires a false database value (not null). Empty enum arrays
mean no filter. Unknown filters and invalid values return HTTP 400.

## Response

`200`: `{ "pets": [...], "page": 0, "page_size": 20, "has_more": true }`.
Catalog results are newest-published first. Shelter inventory is newest-created
first, including drafts. Pet ID breaks timestamp ties for pagination.

Each catalog pet includes `is_favorite`, a boolean for the signed-in user's
favorite collection. The function looks up favorites in one batch for the
returned page. If the lookup fails, it returns HTTP 502 with
`favorites_unavailable`. Shelter inventory rows omit this field.

Each pet includes its existing database fields and `photos`, an array of zero
or one cover photo (`id`, `provider`, `bucket`, `object_key`, `sort_order`,
`url`, `expires_at`). It is selected by lowest `sort_order`. URL signing is
batched for only the returned page and expires after 900 seconds. A missing
or individually unsignable object yields null `url` and `expires_at`; display
a placeholder. A failed upstream signing request returns 502. Use immutable
object keys, scope cached images to the account, and refresh expired URLs.
No thumbnails are generated yet. The cover uses the existing stored image;
fetch the full gallery separately in pet detail.

Other statuses: `400` invalid request, `401` unauthenticated, `403` not an
approved representative of the requested shelter, `405` wrong method,
`502` upstream unavailable. Response bodies are not publicly cacheable.

## Verification

Run local handler tests without credentials:

```sh
node --test supabase/functions/list-pets/handler.test.mjs
```

Run hosted checks from the repository root using the existing QA accounts:

```sh
SSL_CERT_FILE=/opt/homebrew/etc/ca-certificates/cert.pem \
python3 supabase/tests/check_dev_list_pets.py --verbose
```

The hosted script prompts for three passwords; uploads temporary synthetic
cover photos if the original QA pets have no photos; downloads signed files;
and removes only the objects/metadata created by the script. It never prints
signed URLs, tokens or passwords. Existing fixtures remain for Flutter tests.

## Deployment

Entrypoint `index.ts` and `handler.mjs` are the only runtime files. Deploy to
the dev project using the Supabase Edge Function deployment tool or the CLI
(`supabase functions deploy list-pets --project-ref uaiqnxrokvqegmuczjrr` from
a Supabase-initialized workspace), with JWT verification enabled. No separate
secrets or dependencies are required; the runtime supplies the project URL
and publishable/legacy anon key.
