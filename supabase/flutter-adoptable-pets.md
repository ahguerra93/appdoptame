# Loading adoptable pets in Flutter

For a pet detail, call the read-only `adoption_request_readiness` RPC with `p_pet_id`. A request is active in `awaiting_verification`, `pending`, or `in_progress`. Show **Ver solicitud** for these statuses. If the pet has left `available_pets`, an applicant with an active request can still load the detail from `pets` under the applicant read policy.

Use the deployed `list-pets` Edge Function with `scope: 'catalog'` for **Adopta** and the pets available at a specific shelter. It reads from `available_pets`, which returns listed pets from approved shelters and excludes pets reserved by an in-progress adoption. A pet can still appear while applications are pending. The Edge Function sorts the catalog by publication date. **Inicio → Recién llegados** uses the creation-date query below.

## Fetch a page

Use the app's Supabase client with the signed-in session. The client uses the current access token when invoking the function. Start at page `0`. Pass the shelter UUID only when browsing a specific shelter.

```dart
final response = await client.functions.invoke(
  'list-pets',
  body: {
    'scope': 'catalog',
    'page': page,
    'page_size': pageSize,
    if (shelterId != null) 'shelter_id': shelterId,
  },
);

final data = response.data; // Decode in the catalog repository.
```

The response has `pets`, `page`, `page_size`, and `has_more`. Use 20 pets per page for **Adopta**. The server accepts up to 50 pets per page. Parse the JSON into a typed page and map pet attributes and dates in the data layer. Use `id` for card keys and pet-detail navigation, and `shelter_id` for shelter links. Connect the existing preview detail route to a live pet ID when wiring the cards.

Each catalog pet includes a boolean `is_favorite` for the current account. Use it to initialize the heart on each card. After a successful add or remove, update the matching pet by ID in local state. A catalog refresh returns the latest saved value.

See the [Flutter pet favorites guide](flutter-pet-favorites.md) for the write operation.

## Fetch recently created pets

For **Inicio → Recién llegados**, query `available_pets` with the signed-in session and sort by `created_at` descending. This sorts by when the shelter created the listing, even if it published the listing later. The view applies the same adoption availability rules as the main catalog.

```dart
final rows = await client
    .from('available_pets')
    .select('id, shelter_id, name, age_group, created_at')
    .order('created_at', ascending: false)
    .order('id', ascending: true)
    .range(offset, offset + pageSize - 1);
```

Start at `offset = 0` and use the carousel's display limit as the page size. For a full list, fetch successive ranges until a page contains fewer rows than requested. Pet ID breaks creation-time ties. Apply the ordering in Supabase before fetching pages.

The example returns card fields. If the carousel needs cover images, load the first `pet_photos` row by `sort_order` for each pet on the page and sign the paths in a batch. Use the existing signed-photo widget to display them. Verify the sort with two listings whose creation order differs from their publication order, and confirm that reserved pets stay out of the results.

## Map the filters

Translate `PetFilterSelection` in the data layer after the user applies **Filtros**.

| Flutter selection | Request body |
| --- | --- |
| Age groups | `age_group` with selected values from `puppy`, `young`, `adult`, `senior` |
| Sex | `sex: 'male'` or `sex: 'female'`. Omit for **Ambos**. |
| Housing | `housing: 'house'` or `housing: 'apartment'`. Either also matches pets compatible with both. Omit for the default **Ambos**. |
| Energy | `energy: 'low'`, `'medium'`, or `'high'` |
| Good with other pets | `good_with_other_pets: true` |
| Health selections | `sterilized: true`, `vaccinations_up_to_date: true`, or `dewormed: true` for each selected option |
| Good with people | `good_with_people` is returned on catalog rows. The deployed function still rejects it as a request filter. Enable this option for live browsing after adding it to the function's boolean filter allowlist and deploying the update. |

Omit unset filters. Sending `false` for a boolean explicitly requests pets whose field is false. The API matches any selected age and combines separate attributes with AND. Apply filters on the server before pagination so results reflect the full catalog.

## Connect the UI

- Resolve a page-scoped catalog Cubit through GetIt and load page `0` when **Adopta** opens. Use a small, separately scoped first-page load for **Recién llegados**. Keep loading, empty, error, and retry states within the corresponding section.
- Request the next page when the swiper approaches its last loaded cards and `has_more` is true. Guard overlapping requests, append by pet ID, and preserve the current cards when a later page fails so the user can retry that page. Show the end-of-catalog state after the last card is used and `has_more` is false.
- Reset to page `0` and the first card when the user applies a new filter or changes shelters. Ignore older responses after a filter, shelter, or account change. Clear account-scoped data when signing out.
- Each pet includes zero or one cover photo in `photos`. Render its signed `url` with a placeholder for a missing image or URL. Read `expires_at` and refresh the catalog page or pet detail when a fresh URL is needed. Load the full gallery separately on the detail screen.
- Handle `FunctionException` in the repository. Treat HTTP 400 as an invalid request, 401 as a session error, and network or 502 failures as retryable. When returning from an adoption flow, refresh availability. Submission still uses the existing adoption workflow, which checks whether the pet is available at submission time.

## Verification

Using an adopter QA account, check that only available pets are returned and that shelter and attribute filters apply before pagination. Verify that a pet disappears after a shelter accepts a request, reappears after cancellation if still listed, and stays out of the catalog after completion. Exercise account switching, empty results, missing or expired cover URLs, and a later-page failure with fake dependencies in Flutter.

See the [complete endpoint contract and hosted QA script](functions/list-pets/README.md) and the [Supabase Dart invocation reference](https://supabase.com/docs/reference/dart/functions-invoke).
