# Shelter registration identity review in Flutter

Pending and approved shelters appear in the directory and can publish pets and manage adoption requests once their details, at least one registered photo, and **Datos de contacto** are complete. Admins review optional representative identity verification. Identity approval adds the verified icon.

## Applicant checklist in Flutter

| Step | What the representative provides | Flutter behavior |
| --- | --- | --- |
| Shelter details and photos | Shelter name, phone, address, city, and one to five shelter photos. Contact email, department, and postal code are optional. | Save the shelter, retain its ID, upload and register the photos, and refresh readiness before continuing. |
| **Datos de contacto** | First name, first surname, phone, and birth date. Second surname is optional. | Keep the account’s phone if it already has one. If it is empty, prefill the number saved for this shelter. Save the contact fields and continue. |
| Registration complete | The representative can enter the full shelter dashboard. | Confirm that the shelter is active and offer optional identity verification. |

**Tu refugio está activo** confirms completion. **Continuar** opens the full dashboard. When a required detail is missing, the app returns the representative to **Registra tu refugio**. The shelter and its listed pets reappear automatically once the registration is complete again. The representative can verify their identity from the success screen or dashboard.

**Solicitudes** calls `managed_shelter_registration_readiness()` to load the same eligible shelter used for inventory and publishing. The banner offers **Verificar identidad**, shows when the documents are under review, and allows a retry after rejection.

## Representative flow

1. Call `save_shelter_registration` with the signed-in representative's session and retain the returned shelter ID. Pass `p_shelter_id` when editing an existing registration. The first save resolves any existing registration before creating one, so a retry uses the same record. Provide `p_name`, `p_phone` in international format, `p_address`, and `p_city`. Send optional `p_contact_email`, `p_department`, and `p_postal_code` as null when empty. If the registration was rejected, save the edited details and call `resubmit_shelter` when the representative chooses to resubmit.
2. Call `start_shelter_identity` with that shelter’s ID. The shelter can be pending or approved. Supabase reuses its draft, submitted or approved attempt. A rejected identity attempt can be replaced by calling the same RPC again for the shelter.

   ```dart
   final attempt = await client.rpc(
     'start_shelter_identity',
     params: {'p_shelter_id': shelterId},
   );
   ```

3. For a draft, upload **Foto con ID** and **Identificación oficial** using the private `identity-documents` bucket. For each file, register `verification_id`, `document_type` (`photo_with_id` or `official_id`), `provider`, `bucket`, and `object_key` in `identity_documents`. Use an object key in the form `<account-id>/<verification-id>/<filename>`. Call `submit_identity_verification` with `p_verification_id` once both objects and metadata rows are present.
4. Show the submitted status while awaiting review. After rejection, let the representative open a fresh attempt for the same shelter. Approval of the identity adds the verified icon.

## Upload shelter photos

Let the representative select up to **five photos** while entering shelter details. On **Continuar**, save the shelter record first, then upload the selected photos. At least one uploaded and registered photo is required for a complete registration.

Reuse the pet photo picker and JPEG preparation. The private `shelter-photos` bucket accepts JPEG, PNG and WebP up to 10 MiB per file. Generate a unique file ID and retain it for retries. With JPEG bytes, upload the file and then register its metadata:

```dart
const bucket = 'shelter-photos';
final objectKey = '$shelterId/$photoId.jpg';

await client.storage.from(bucket).uploadBinary(
  objectKey,
  jpegBytes,
  fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: false),
);

await client.from('shelter_photos').insert({
  'shelter_id': shelterId,
  'provider': 'supabase',
  'bucket': bucket,
  'object_key': objectKey,
  'sort_order': sortOrder,
});
```

- Use one free `sort_order` from 0 to 4 per photo. The lowest occupied position is the cover. Load the saved positions before adding photos to an existing registration.
- Follow the pet upload retry pattern. Check the metadata for the photo's position and confirm its object key. If only the file exists, retry metadata registration without uploading again. If another photo took the position, reload the list before retrying. Refresh readiness after metadata is saved.
- To remove a photo, delete its `shelter_photos` row first, then remove the file through Storage. Keep the object key until cleanup succeeds so a retry can finish removing it.
- The representative and admins can view registered photos while a registration is incomplete. Signed-in adopters can view registered photos once the shelter’s registration is complete. Load the metadata by shelter ID and sign the object keys with the viewer's session. [Cover photo query and signing](flutter-shelter-directory.md#load-cover-photos)

## Department selector

The personal profile and shelter registration both have an optional `department` field. Send the selected value when saving and display its Spanish label in Flutter. The database accepts `beni`, `chuquisaca`, `cochabamba`, `la_paz`, `oruro`, `pando`, `potosi`, `santa_cruz`, and `tarija`. In the personal profile, provide both city and department or send `null` for both. The shelter registration record requires its own city, with department optional.

## Check registration readiness

Call `shelter_registration_readiness` with the signed-in representative's session when registration opens. The RPC returns the representative's most recent pending registration, or their most recent registration of any status if there is no pending one.

```dart
final steps = await client.rpc('shelter_registration_readiness');
final shelterId = steps['shelter_id'] as String?;
```

If `shelter_id` is null, the account has no registration yet. Saving the shelter data creates the row and its ID. If an ID is returned, use it to resume the existing registration. Once a form is attached to an ID, pass that ID on refresh to keep the form scoped to that record:

```dart
final refreshedSteps = await client.rpc(
  'shelter_registration_readiness',
  params: {'p_shelter_id': shelterId},
);
```

| Response | When it is true |
| --- | --- |
| `shelter_id` and `shelter_status` | ID and status of the resolved registration, or null when none is available. |
| `profile_completed` | The representative saved a first name, first surname, phone, and birth date. |
| `identity_status` | Status of the current or latest attempt, or null before the first attempt. |
| `identity_verified` | An admin approved the representative's identity for this registration. A submitted identity that is still under review returns false. |
| `shelter_data_completed` | The registration has a name, phone, address, and city. Contact email, postal code, and department are optional. |
| `shelter_photos_completed` | At least one registered photo has a matching Storage file. |
| `registration_complete` | The contact details, shelter data, and photos are complete and the shelter is pending or approved. |

Use the flags to display the checklist and refresh them after edits or identity review. The RPC is read-only. Save the shelter record before calling `start_shelter_identity`, even while `registration_complete` is false. Passing another account's registration ID returns null for the shelter ID and status and false for the shelter and identity steps.

## Admin detail

In `AdminShelterRepository`, look up `identity_verifications` by **`shelter_id`**, using the shelter ID from the detail route. Read `id`, `status`, `submitted_at`, `reviewed_at`, and `rejection_reason`. Pick the latest submitted attempt by `submitted_at` descending and ID as the tie-breaker.

For a pending identity attempt on a pending or approved shelter, query `identity_documents` by `verification_id` and open the files with the existing private Storage flow. Request signed URLs only when the reviewer opens the images and use a short lifetime. After the decision, display the status and reason from the identity row. Admin access to the image files ends after the identity decision or when the shelter is rejected.

```dart
await client.rpc(
  'review_identity_verification',
  params: {
    'p_verification_id': attemptId,
    'p_approved': approved,
    if (!approved) 'p_rejection_reason': reason,
  },
);
```

Refresh the detail after identity review. Show the shelter photos and identity documents in their respective views. The identity queue uses `shelter_identity_review_status`. Previous registration decisions remain in the shelter record, and representatives can correct and resubmit a previously rejected registration.

## Release order

Apply the [optional verification migration](migrations/20261224180511_optional_shelter_identity_verification.sql) before deploying the updated `list-shelters` Edge Function and Flutter app. The function and app use the new shelter readiness and badge fields.

Apply schema migrations in version order through the [complete registration migration](migrations/20261224234204_grant_shelter_access_on_complete_registration.sql). Release the updated `list-pets`, `list-adoption-requests`, and `list-shelters` Edge Functions with the Flutter changes. They use the same shelter eligibility rule.

## Verify

The [shelter registration database checks](tests/shelter_identity_checks.sql) use rolled-back QA fixtures and simulated Storage objects. They cover photo ownership, hiding and restoring a shelter and its listings, and identity review for a pending shelter. For Flutter integration, upload a synthetic image with a signed-in QA account, retry metadata registration, verify photo visibility as the admin and an adopter, and check the resulting readiness flags.
