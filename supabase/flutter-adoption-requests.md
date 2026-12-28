# Loading adoption requests in Flutter

Both read paths are deployed in `appdoptame_dev`. Use the existing Supabase client with the signed-in user's session. Shelter staff read incoming applications through an RPC, and adopters read their own applications through the Data API.

## Request lists with pet cover photos

The deployed `list-adoption-requests` Edge Function returns the same request information with each pet's name and signed cover photo. It accepts `scope: 'adopter'` or `'shelter'`. Shelter scope also requires the representative's approved `shelter_id`.

```dart
final response = await client.functions.invoke(
  'list-adoption-requests',
  body: {
    'scope': 'shelter',
    'shelter_id': shelterId,
    'statuses': ['awaiting_verification', 'pending', 'in_progress'],
    'page': 0,
    'page_size': 20,
  },
);
```

For the adopter list, pass `scope: 'adopter'` and omit `shelter_id`. For a detail, add `request_id`. Omit `statuses` to include every status, or pass a non-empty list from `awaiting_verification`, `pending`, `in_progress`, `completed`, `rejected`, `cancelled`, and `closed_unavailable`. For the shelter's trial list use `['in_progress']`, and for past requests use `['completed', 'rejected', 'cancelled', 'closed_unavailable']`.

The response has `requests`, `page`, `page_size`, and `has_more`. Each request includes `pet: {id, name, cover_photo}`. The cover contains `url` and `expires_at` and expires after 15 minutes. The pet or cover can be null. Show a placeholder and refresh the page when URLs expire. Shelter rows use `request_id` and retain the current RPC's applicant fields. Adopter rows use `id` and include rejection details. Scope requests to the signed-in account, discard stale responses after account changes, and keep identity documents in the separate verification flow.

The existing direct queries below document the underlying access rules and remain available to current Flutter callers. Update the two adoption repositories to use this endpoint when wiring photos into the lists and details.

## Shelter view

Resolve the approved shelter ID through `findApprovedShelter` in the shelter data layer. Reuse the same shelter selection as the inventory. If the account has no approved shelter, show the existing approval or access screen. With an approved shelter selected, an empty response means there are no matching requests.

### Load current and past shelter requests

Use the same `shelter_adoption_requests` RPC for both lists. Filter by status before pagination.

| List | Supabase statuses |
| --- | --- |
| Current requests (**Solicitudes → Todos**) | `awaiting_verification`, `pending`, `in_progress` |
| Trials only (**En proceso**) | `in_progress` |
| Past requests | `completed`, `rejected`, `cancelled`, `closed_unavailable` |

```dart
final statuses = showPast
    ? ['completed', 'rejected', 'cancelled', 'closed_unavailable']
    : ['awaiting_verification', 'pending', 'in_progress'];

final requests = await client
    .rpc('shelter_adoption_requests', params: {'shelter': shelterId})
    .inFilter('status', statuses)
    .order('created_at', ascending: false)
    .order('request_id', ascending: false)
    .range(offset, offset + pageSize - 1);
```

`SupabaseShelterAdoptionRepository` needs `awaiting_verification` in its active filter to show the identity-review queue. To surface past requests in Flutter, extend `ShelterAdoptionFilter` and reuse the paginated query, pet-name lookup and request detail. A past request displays its final status without decision actions. After a decision, refresh the affected lists so closed requests move from current to past.

The RPC returns `request_id`, `pet_id`, `status`, `created_at`, `review_due_at`, and the applicant's first name, surnames, phone, and city. It checks that the caller manages the approved shelter. An application awaiting verification appears once the applicant submits its documents. Phone and city are withheld until identity approval. If the shelter asks for corrections, the application leaves the review queue until the applicant resubmits. The past query sorts by submission date. Sorting by closure date would require adding `closed_at` to the RPC response.

Load dog summaries for the page in one batch from `pets`, with `id`, `name`, and any other displayed fields, using `inFilter('id', petIds)` and `eq('shelter_id', shelterId)`. Deduplicate IDs and skip the pet query on an empty page. Join by `pet_id` in the repository. For `ShelterAdoptionDetailScreen`, load the RPC row by `request_id` with `maybeSingle()`, then load its dog. Use the live status to display the detail and available actions when a request moves between queues.

## Request-specific identity review

See the [Flutter adoption identity guide](flutter-adoption-identity.md) for the complete capture, upload, and review flow.

On the adoption form, call `submit_adoption_request` with `p_pet_id` and the user's `p_home_visit_consented` choice. A new request starts as `awaiting_verification`. Use its ID when opening or resuming identity capture:

```dart
final attempt = await client.rpc(
  'start_adoption_identity',
  params: {'p_request_id': requestId},
);
```

Upload **Foto con ID** and **Identificación oficial** to the private `identity-documents` bucket. Use `<account-id>/<attempt-id>/<filename>` as the object key. Insert one `identity_documents` row per file with `verification_id`, `document_type` (`photo_with_id` or `official_id`), `provider: 'supabase'`, `bucket: 'identity-documents'` and `object_key`. After both are uploaded and registered, call `submit_identity_verification` with `p_verification_id: attemptId`. A rejected attempt stays in the record, and calling `start_adoption_identity` on the same request creates a new draft. On the adopter's request detail, read `verification_id` from `adoption_requests` and load that attempt's status and rejection reason.

In `ShelterAdoptionDetailScreen`, show **Verificación de identidad** for `awaiting_verification` rows. Query `identity_verifications` by `adoption_request_id` and `status = 'pending'` for the attempt ID, then read its `identity_documents` by `verification_id`. Fetch the private images on demand with the signed-in reviewer and keep any signed URLs short-lived. The shelter's document access ends after the decision or request closure. Keep document paths and signed URLs out of debug logs.

```dart
await client.rpc(
  'review_adoption_identity',
  params: {
    'p_request_id': requestId,
    'p_verification_id': attemptId,
    'p_approved': approved,
    if (!approved) 'p_rejection_reason': reason,
  },
);
```

Refresh the detail and queue after review. Approval moves only this request to `pending`, where the existing adoption decision actions become available. Rejection requires a correction reason and leaves the request in `awaiting_verification`. `accept_adoption` starts the trial and reserves the pet. Requests already approved or in progress before this change keep their existing status.

## Adopter view

Read the current account's rows from `adoption_requests`. Row-level security limits reads to the applicant even if the account also manages a shelter. Embed the pet on the same request. The pet policy allows applicants to read pets attached to their requests after those pets leave the public catalog.

### Load the adopter's En proceso tab

Use the account ID from `SessionCubit`. For **Favoritos → En proceso** in `FavoritePetsScreen`, load active applications so adopters can track them from identity verification through the trial period.

```dart
final requests = await client
    .from('adoption_requests')
    .select('''
      id, pet_id, status, created_at, approved_at, review_due_at, closed_at,
      pet:pets!adoption_requests_pet_id_fkey(id, name)
    ''')
    .eq('applicant_id', accountId)
    .inFilter('status', ['awaiting_verification', 'pending', 'in_progress'])
    .order('created_at', ascending: false)
    .order('id', ascending: false)
    .range(offset, offset + pageSize - 1);
```

For a view that shows only shelter-approved trial periods, replace `inFilter` with `.eq('status', 'in_progress')` in the same query. Use the server's `review_due_at` for the trial deadline. Keep the embedded pet from `pets` so the dog still appears in the adopter's request after reservation removes it from `available_pets`.

Use the request ID to load a detail row with the same projection and `maybeSingle()`. Keep the adopter's list and detail models able to display terminal states when adding history. **AdoptionOverviewScreen** is the start of the application flow. A request detail shows the status of an existing application.

If the adopter detail includes a timeline, query `adoption_status_history` by `request_id` for `from_status`, `to_status`, and `changed_at`. Its policy grants the applicant access through their own request. The shelter RPC exposes the current status and review deadline.

## Statuses and refresh

| Supabase status | Adopter view | Shelter view |
| --- | --- | --- |
| `awaiting_verification` | Identity capture, review, or corrections | Submitted identity reviews only |
| `pending` | Awaiting the shelter's decision | **Solicitudes** |
| `in_progress` | Trial period, with the server's `review_due_at` | **En proceso** |
| `completed` | Adoption completed | Completed history, if shown |
| `rejected` | Request rejected | Rejected history, if shown |
| `cancelled` | Trial cancelled | Cancelled history, if shown |
| `closed_unavailable` | Dog is no longer available | Closed history, if shown |

- Map wire strings to a shared domain status enum at the data boundary. Keep adopter rows and shelter applicant contact details in their respective data models. Keep contact fields out of debug payload previews.
- Resolve feature Cubits through GetIt in the page providers, scoped to the signed-in account and selected shelter where applicable. Show loading, empty, error and retry states. Clear cached rows on account changes and ignore a response from a previous account or filter. Use the request ID for navigation and list keys.
- Refresh on entry and pull-to-refresh. After submission or a shelter decision, refresh the detail and relevant lists. Submission uses `submit_adoption_request`. Shelter decisions use `accept_adoption`, `reject_adoption`, `complete_adoption`, or `cancel_adoption`. Read the stored review deadline and status from Supabase. Reaching the deadline does not automatically change the status.

## Verification

Use the [existing dev QA accounts](tests/README.md). Check that a representative sees submitted identity reviews and verified requests only for their own shelter, and that terminal requests appear in the past list after a decision where the applicant identity was approved. Check that an adopter sees only their own applications, including an application awaiting verification and a request whose dog has left the public catalog. Exercise empty lists, retry, stale status after a decision, and account switching. Use the production router with fake dependencies in Flutter tests.

Supabase Dart reference: [RPC](https://supabase.com/docs/reference/dart/rpc) and [selecting related rows](https://supabase.com/docs/reference/dart/select).
