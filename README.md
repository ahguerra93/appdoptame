# Appdóptame

A Flutter pet adoption app with Google and email-and-password sign-in through Supabase. **Refugios** on Inicio shows approved shelters from Supabase.

## Run

Create a local `.env` at the repository root if it does not exist:

```dotenv
SUPABASE_URL=https://uaiqnxrokvqegmuczjrr.supabase.co
SUPABASE_PUBLISHABLE_KEY=
```

Fill in the publishable key from the `appdoptame_dev` project's API Keys settings. Git ignores `.env`.

```sh
flutter pub get
flutter run --dart-define-from-file=.env
```

The VS Code debug, profile, and release configurations load the same file. On Android and iOS, choose **Continuar con Google** to register or sign in through your browser. You can also enter an existing QA account's email and password. The app prepares the profile before opening **Inicio** and restores the session on relaunch. **Perfil** shows the shelter or admin view based on the account's Supabase permissions. **Perros del refugio → Todos** lists the approved shelter's live published and draft pets. **Agregar perro** saves a draft, uploads the selected photos, and publishes the dog. If a step fails after saving the draft, choose **Reintentar** from the open form. Shelter requests, adoptions in progress, and administration use example data and simulated actions. Choose **Cerrar sesión** from **Perfil** in any view to end the current session.

Swipe through **Refugios** and the recent-arrival previews, or tap **¡Adopta aquí!** to open the dashboard. Use the heart in the bottom bar to open **Favoritos**. Removing a demo favorite or switching to **En proceso** updates the current app session. The dashboard and Favorites cards open Bimba's preview profile. **Filtros** remembers selections for the current session. Password recovery and notifications are visual placeholders for future screens.

The dog photos and the Nunito and Outfit fonts are bundled under `assets/`. Shared theme tokens live in `lib/`.

### Supabase debug logs

Add `SUPABASE_LOG_RESPONSES=true` to your local `.env` and restart a debug run to see Supabase table and RPC calls in the Flutter console. Logs show the resource, HTTP status, elapsed time, and a bounded preview of approved inventory and account access fields. Profile and release builds use the default client.

## Flutter architecture

GoRouter defines routes and access redirects. Feature screens or their page wrappers own route-scoped `BlocProvider`s. Each provider creates its Bloc or Cubit from a GetIt factory and disposes of it. The app root owns the shared `SessionCubit` and exposes it through widget context. GoRouter listens for session state changes so it can re-run access redirects.

See the [Flutter user registration guide](supabase/flutter-user-registration.md) for Supabase Auth sign-up and the regular user's profile.

See the [Flutter adoption requests guide](supabase/flutter-adoption-requests.md) for the shelter queue and the adopter's application list.

See the [request rejection guide](supabase/flutter-request-rejections.md) for required reasons and identity-related decisions.

See the [Flutter adoption identity guide](supabase/flutter-adoption-identity.md) for document capture, corrections, and shelter review.

See the [Flutter shelter directory guide](supabase/flutter-shelter-directory.md) for the **Refugios** carousel and its Supabase prerequisite.

See the [Flutter shelter registration guide](supabase/flutter-shelter-registration.md) for identity capture and admin review tied to a registration.

See the [Flutter adoptable pets guide](supabase/flutter-adoptable-pets.md) for the **Adopta** catalog and **Recién llegados**.

See the [Flutter pet favorites guide](supabase/flutter-pet-favorites.md) for loading saved pets and synchronizing the heart state.

### Implementing pet listing edits

1. Wire **Editar** on the shelter dog detail screen to a guarded, pet-ID-based edit route. Load the current listing using the signed-in representative's session and prefill the existing **Agregar perro** fields. Reuse the form fields and validation in a shared widget. A detail preview can seed the display while the edit screen loads the latest listing.
2. Add a shelter-owned edit use case and a screen-scoped Cubit resolved through GetIt. Keep the form open while saving, disable duplicate submissions, and retain edits when a save fails. Use typed domain values and map them to Supabase column names in the repository.
3. Update the existing `pets` row by ID using the authenticated Supabase client. Send only changed fields. Omit untouched fields, send an explicit `null` to clear a nullable field, and preserve `false` for boolean fields. The update grant covers listing details, including `good_with_people`. Row-level security limits edits to listings managed by the approved shelter representative.

   ```dart
   final savedPet = await client
       .from('pets')
       .update(changedFields)
       .eq('id', petId)
       .select('id')
       .maybeSingle();
   ```

   Skip the request for an empty patch. Treat a null result as a listing that could not be updated, such as when the account lost access. If the network drops before the result arrives, reload and compare the saved fields before retrying.
4. On success, refresh both the dog detail and the shelter inventory so any cached detail preview is replaced. The pet ID carries its existing favorites and adoption requests. Continue using the publication and adoption workflows for lifecycle changes. The first edit flow covers listing details and displays existing photos. If the form later saves gallery edits together with details, use a transaction for the pet row and photo metadata. Upload new files before that transaction and remove superseded files through the storage adapter after it commits.
5. Exercise the production router with fake dependencies for prefill, cancel, successful save and refresh, failed save and retry, and missing access. In dev, verify that an approved representative can save and clear sociability on their own listing, and that a second representative cannot update it.
