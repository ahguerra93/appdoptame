# Loading adoption requests in Flutter

Both read paths are deployed in `appdoptame_dev`. Use the existing Supabase client with the signed-in user's session. Shelter staff read incoming applications through an RPC, and adopters read their own applications through the Data API.

## Shelter view

Resolve the approved shelter ID through `findApprovedShelter` in the shelter data layer. Reuse the same shelter selection as the inventory. If the account has no approved shelter, show the existing approval or access screen. With an approved shelter selected, an empty response means there are no matching requests.

```dart
final requests = await client
    .rpc('shelter_adoption_requests', params: {'shelter': shelterId})
    .eq('status', 'pending')
    .order('created_at', ascending: false)
    .order('request_id', ascending: false)
    .range(offset, offset + pageSize - 1);
```

Use `pending` for **Solicitudes** in `ShelterRequestsScreen` and `in_progress` for **Perros del refugio → En proceso** in `ShelterDogsScreen`. The RPC returns `request_id`, `pet_id`, `status`, `created_at`, `review_due_at`, and the applicant's first name, surnames, phone, and city. It checks that the caller manages the approved shelter and that each included applicant's verification is approved. Applications awaiting verification stay hidden from the shelter.

Load dog summaries for the page in one batch from `pets`, with `id`, `name`, and any other displayed fields, using `inFilter('id', petIds)` and `eq('shelter_id', shelterId)`. Deduplicate IDs and skip the pet query on an empty page. Join by `pet_id` in the repository. For `ShelterAdoptionDetailScreen`, load the RPC row by `request_id` with `maybeSingle()`, then load its dog. Use the live status to display the detail and available actions when a request moves between queues.

## Adopter view

Read the current account's rows from `adoption_requests`. Row-level security limits reads to the applicant even if the account also manages a shelter. Embed the pet on the same request. The pet policy allows applicants to read pets attached to their requests after those pets leave the public catalog.

```dart
final requests = await client
    .from('adoption_requests')
    .select('''
      id, pet_id, status, created_at, approved_at, review_due_at, closed_at,
      pet:pets!adoption_requests_pet_id_fkey(id, name)
    ''')
    .eq('applicant_id', accountId)
    .order('created_at', ascending: false)
    .order('id', ascending: false)
    .range(offset, offset + pageSize - 1);
```

Use the account ID from `SessionCubit`. Start by connecting **Favoritos → En proceso** in `FavoritePetsScreen` to the active requests: `awaiting_verification`, `pending`, and `in_progress`. Apply the status filter before pagination. Keep the adopter's list and detail models able to display terminal states when adding history. Use the request ID to load a detail row with the same projection and `maybeSingle()`. **AdoptionOverviewScreen** is the start of the application flow. A request detail shows the status of an existing application.

If the adopter detail includes a timeline, query `adoption_status_history` by `request_id` for `from_status`, `to_status`, and `changed_at`. Its policy grants the applicant access through their own request. The shelter RPC exposes the current status and review deadline.

## Statuses and refresh

| Supabase status | Adopter view | Shelter view |
| --- | --- | --- |
| `awaiting_verification` | Identity verification required or under review | Hidden |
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

Use the [existing dev QA accounts](tests/README.md). Check that a representative sees only verified requests for their own shelter, including the correct split between pending and in-progress requests. Check that an adopter sees only their own applications, including an application awaiting verification and a request whose dog has left the public catalog. Exercise empty lists, retry, stale status after a decision, and account switching. Use the production router with fake dependencies in Flutter tests.

Supabase Dart reference: [RPC](https://supabase.com/docs/reference/dart/rpc) and [selecting related rows](https://supabase.com/docs/reference/dart/select).
