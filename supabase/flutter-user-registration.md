# Registering a regular user in Flutter

A regular account has a Supabase Auth user and a `public.profiles` row with the same ID. Use the app's existing Supabase client and publishable key. A regular account starts with `can_manage_shelters: false` and `is_admin: false` from `current_account_access()`. The shelter and admin privileges come from separate server-side records.

## Supabase Auth settings

In `appdoptame_dev`, new-user sign-ups, the Email provider, and **Confirm email** are enabled. Keep **Confirm email** enabled for email-and-password registration. Configure the allowed confirmation redirect URL and wait for a signed-in session after the user confirms their address. When Google supplies a verified email and Supabase establishes a session, continue directly to profile initialization.

## Create the Auth account

Call `signUp` from the auth repository using the email and password from **Crear cuenta**. Trim the email and pass the password as entered.

```dart
final response = await client.auth.signUp(
  email: email.trim(),
  password: password,
);
```

If `response.session` is null, show the email confirmation step and wait for the signed-in session. The Auth user returned by itself cannot authorize the profile write. Let the existing `SessionCubit` observe the session and handle routing.

## Ensure the regular user's profile exists

There is currently no Auth trigger that creates the application profile. Once the user has a session, take the ID from that session and ensure the profile exists before the app uses features that require it. Run the same operation on the first sign-in or session restore so a retry can recover from a profile write that failed after signup.

```dart
await client.from('profiles').upsert(
  {'id': accountId},
  onConflict: 'id',
  ignoreDuplicates: true,
);
```

Use the authenticated user's ID as `accountId`. The insert policy permits only that user's own profile. The duplicate-safe insert preserves any existing profile values. If profile setup fails, retry that write under the existing session.

An ID is sufficient for the initial profile. When the user fills out their adoption profile, update the existing row with the fields the application requires: first name, first surname, phone in international format (for example `+591…`), birth date, address, and city. Identity capture starts from an adoption or shelter registration request.

## Verify in dev

- Register a test email through Flutter. Verify that confirmation is required before a session exists, then confirm the address and check that a single profile exists with the same ID as the Auth user.
- Retry profile initialization and verify later profile edits are preserved. Verify another account cannot create or read that profile.
- Check that the new account reaches the regular adopter UI and that `current_account_access()` returns both role flags as false.

See the [Supabase Dart sign-up reference](https://supabase.com/docs/reference/dart/auth-signup).
