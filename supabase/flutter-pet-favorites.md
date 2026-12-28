# Loading and managing pet favorites in Flutter

Use the existing Supabase client to write directly to `favorites`. In `appdoptame_dev`, row-level security lets signed-in users insert favorites for their own account when the pet is visible to them and listed. The row stores a reference to the pet. The database sets `created_at` and enforces one row per account and pet.

## Load the signed-in user's favorites

Query `favorites` with the account ID from `SessionCubit` and embed the pet summary through `favorites_pet_id_fkey`. Keep this read in the pets repository. Row-level security limits results to the caller's account, and ordering by the saved timestamp and pet ID gives each page a stable order.

```dart
final rows = await client
    .from('favorites')
    .select('''
      pet_id, created_at,
      pet:pets!favorites_pet_id_fkey(id, name, age_group, shelter_id)
    ''')
    .eq('profile_id', accountId)
    .order('created_at', ascending: false)
    .order('pet_id', ascending: true)
    .range(offset, offset + pageSize - 1);
```

- Replace the preview list in `FavoritePetsScreen` with these results. Map `created_at` to the date the pet was saved. Set `isFavorite` to `true` for returned entries. Use the outer `pet_id` for the card key and remove action.
- Keep the pet embedding optional. If Supabase returns `pet: null` because the pet is no longer visible, show an unavailable entry that can still be removed. A visible pet can also be reserved. If the tab displays adoption availability, check the page's pet IDs against `available_pets` in one batched query before showing adoption actions.
- For cover images, load the first photo by `sort_order` for visible pets and sign their paths in a batch with the existing storage logic. Show a placeholder for missing photos.
- Load on entry to **Favoritos** and refresh after a confirmed save or removal. Scope loaded pages to the account, clear them on account switches, and show loading, empty and retry states. Use the [adopter's En proceso query](flutter-adoption-requests.md#load-the-adopters-en-proceso-tab) for the neighboring tab.

## Add a favorite

Use the signed-in account ID from `SessionCubit` and the selected `CatalogPet.id`. Keep the query in the pets data layer behind a repository operation such as `addFavorite`.

```dart
await client.from('favorites').upsert(
  {
    'profile_id': accountId,
    'pet_id': petId,
  },
  onConflict: 'profile_id,pet_id',
  ignoreDuplicates: true,
);
```

`ignoreDuplicates: true` makes repeating the same add safe while the pet remains eligible. A duplicate leaves the existing row and timestamp intact. Await the write before confirming the heart state. If a request times out, retry the same add or read the current favorite before reconciling the UI.

## Remove a favorite

In the same repository, use the signed-in account ID and pet ID to delete the favorite row.

```dart
await client
    .from('favorites')
    .delete()
    .eq('profile_id', accountId)
    .eq('pet_id', petId);
```

Supabase lets users delete only their own favorites. The delete works even if the dog has left the catalog. An already-absent row is a successful no-op, so the same removal can be retried after a timeout.

## Connect the heart

- For a single pet, `SupabasePetCatalogRepository.findPet` embeds `viewer_favorites:favorites!favorites_pet_id_fkey(pet_id)` in its `available_pets` query. Row-level security returns only the caller's favorite row. An empty list maps to `isFavorite: false` and a matching row maps to `true`.
- Start from `CatalogPet.isFavorite`, which already maps the `is_favorite` field from `list-pets`. Wire the catalog card and `PetFavoriteButton` on the detail screen to the same repository operation so both use the actual pet ID.
- Scope favorite state to the signed-in account and key it by pet ID. Wire **Quitar de favoritos** on the catalog card, pet detail, and **Favoritos** to the same removal operation. Disable actions for that pet while a write is pending. On successful removal, clear the heart and remove the entry from the live **Favoritos** list. On successful add, fill the heart and update or refresh the live list. Keep newer local changes when a catalog response from before the write arrives.
- On failure, keep the prior state and allow retry. If the pet became ineligible, refresh the catalog. Ignore stale write results after sign-out or an account switch.

## Verify

With an adopter QA account, save an available pet, retry the add, and verify that exactly one row exists. Reload the catalog and check that the pet returns `is_favorite: true` for that account. Check that another account cannot add or read that first account's favorite. In Flutter, exercise the card and detail heart, repeated taps, a failed write, and an account switch during a pending write.

See the [Supabase Dart upsert reference](https://supabase.com/docs/reference/dart/upsert).

For removal, verify that only the signed-in account's favorite disappears, a repeat delete succeeds, and a catalog refresh returns `is_favorite: false` if the pet is still available. On failure, the heart should stay filled and the entry should remain in **Favoritos**. See the [Supabase Dart delete reference](https://supabase.com/docs/reference/dart/delete).

For the list, check newest-saved ordering, an empty collection, a pet with hidden details, and account switching. See the [Supabase Dart select reference](https://supabase.com/docs/reference/dart/select).
