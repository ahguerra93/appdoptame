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

An ID is sufficient for the initial profile. Continue to profile completion when the user starts an adoption or shelter registration.

## Complete the profile

`CompleteProfileScreen` is shared by the adoption and shelter registration flows. Prefill the form from the signed-in user's `profiles` row. Read the account ID from `SessionCubit` and keep the Supabase calls in a repository. If the row is missing, use the existing `ensureProfile` operation and retry the load.

```dart
const profileFields = 'id,first_name,first_surname,second_surname,'
    'phone,birth_date,address,city,department';

final profile = await client
    .from('profiles')
    .select(profileFields)
    .eq('id', accountId)
    .maybeSingle();
```

| Form field | Supabase column | Validation |
| --- | --- | --- |
| Nombre | `first_name` | Required. Trim whitespace. |
| Primer apellido | `first_surname` | Required. Trim whitespace. |
| Segundo apellido | `second_surname` | Optional. Save an empty value as `null`. |
| Número celular | `phone` | Required. Display new numbers as `+591-712-34567` and save them in E.164 as `+59171234567`. Preserve a previously saved international number until the user replaces it. |
| Fecha de nacimiento | `birth_date` | Required. Use the date picker and save the selected calendar date as `YYYY-MM-DD` without a time or time zone. |
| Dirección | `address` | Required. Trim whitespace. |
| Ciudad | `city` | Optional with department. Trim whitespace and save `null` when both are omitted. |
| Departamento | `department` | Optional with city. Use the [shared department values](flutter-shelter-registration.md#department-selector). |

Accept both location fields together or save both as `null`. One location field on its own makes a profile incomplete for new adoption requests and shelter registration readiness. Omit `postal_code` from profile updates to preserve saved postal codes. After validation, update the existing row.

```dart
final savedProfiles = await client
    .from('profiles')
    .update({
      'first_name': firstName.trim(),
      'first_surname': firstSurname.trim(),
      'second_surname': secondSurname,
      'phone': phoneE164,
      'birth_date': birthDateIso,
      'address': address.trim(),
      'city': city,
      'department': department,
    })
    .eq('id', accountId)
    .select(profileFields);
```

Keep the form on screen while saving, prevent repeat taps on **Guardar**, and continue only after a row is returned. On a failed or empty response, keep the entered values and offer a retry. Clear the form if the signed-in account changes. Supabase policies restrict profile reads and writes to the owner.

- **Adoption:** After saving the profile, create or resume the adoption request before opening identity capture. Pass the home-visit checkbox as `p_home_visit_consented` to `submit_adoption_request`. That choice belongs to the request. Use the returned request ID to start identity capture. [Adoption request flow](flutter-adoption-requests.md#request-specific-identity-review)
- **Shelter registration:** After saving the representative's personal profile, continue to the shelter's details. Save the shelter registration separately, then use its ID to start identity capture. [Shelter registration flow](flutter-shelter-registration.md)

## Verify in dev

- Register a test email through Flutter. Verify that confirmation is required before a session exists, then confirm the address and check that a single profile exists with the same ID as the Auth user.
- Retry profile initialization and verify later profile edits are preserved. Verify another account cannot create or read that profile.
- Check that the new account reaches the regular adopter UI and that `current_account_access()` returns both role flags as false.
- Open **Completa tus datos** with an empty and a populated profile. Check prefill, required and optional fields, date and phone formats, and retry after a failed save. Confirm both flows navigate only after the profile write succeeds.

See the [Supabase Dart sign-up reference](https://supabase.com/docs/reference/dart/auth-signup).
