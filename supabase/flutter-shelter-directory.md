# Loading the shelter directory in Flutter

Use the **Refugios** carousel on `HomeScreen` to show shelters with complete registrations to signed-in adopters. Each card needs the shelter's ID, name, city, and cover photo when available. Show the verified icon beside the shelter name when `identity_verified` is true. Use the existing placeholder for shelters without a cover.

## Supabase prerequisite

In `appdoptame_dev`, the `shelters` read policy lets representatives read their own records and admins read all records. The adopter directory uses a separate read endpoint because the table also contains onboarding contact information and review fields.

The authenticated `list_approved_shelters()` RPC returns the ID, name, city, and `identity_verified` flag of each complete pending or approved shelter, including shelters with zero adoptable pets. The flag comes from the shelter’s approved identity attempt. Identity records and documents stay private.

For the representative's own shelter with a complete registration, use `findManagedShelter` in the shelter data layer. The admin review flow can query `shelters` directly under the admin policy.

## Flutter query

Use the existing Supabase client and the signed-in session. **Refugios** fetches the first 12 entries. If a full directory screen is added, reuse the same repository method and advance the offset by the page size. The range endpoint is inclusive, and the ID breaks ties when shelters share a name.

```dart
final rows = await client
    .rpc('list_approved_shelters')
    .order('name', ascending: true)
    .order('id', ascending: true)
    .range(offset, offset + pageSize - 1);
```

The data layer maps each row to a typed directory entry. Home resolves the directory Cubit through GetIt and uses `SessionCubit` to scope results to the signed-in account. Loading, empty and retry states stay local to the carousel.

If a shelter card opens its adoptable pets, pass the shelter UUID to the existing `list-pets` Edge Function with `scope: 'catalog'` and `shelter_id: shelterId`. That scope uses the available-pet catalog and includes the existing signed cover-photo URLs. Show an empty pet list when the shelter has no available dogs.

### Load cover photos

The [list-shelters Edge Function](functions/list-shelters/README.md) returns signed cover photos with directory pages and the full gallery when filtered by shelter ID. The direct Supabase query below remains available for clients that fetch photos separately.

After loading the directory page, query `shelter_photos` for the page's shelter IDs. Skip this query if the directory page is empty.

```dart
final photos = await client
    .from('shelter_photos')
    .select('shelter_id, object_key, sort_order')
    .inFilter('shelter_id', shelterIds)
    .order('sort_order', ascending: true);
```

Take the first photo for each `shelter_id`. Batch-sign the selected object keys with `client.storage.from('shelter-photos').createSignedUrlsResult(paths, 900)` using the same signed-image handling as pet photos. Keep signed URLs and their expiration in account-scoped state and refresh them when needed. A missing row or a signing failure can fall back to the existing icon. For a shelter detail gallery, load all its photos in `sort_order`. [Upload and retry flow](flutter-shelter-registration.md#upload-shelter-photos)

## Verification

- With an adopter QA session, verify that the RPC returns only approved shelters and only `id`, `name` and `city`. Include an approved shelter with no available dogs.
- Check that pending and rejected shelters are excluded, anonymous RPC calls are denied, and a regular adopter still cannot read shelter onboarding rows directly.
- Verify ordering across pages with duplicate names. In Flutter, cover loading, empty, retry and account switching with fake dependencies.

See the [Supabase Dart RPC reference](https://supabase.com/docs/reference/dart/rpc).
