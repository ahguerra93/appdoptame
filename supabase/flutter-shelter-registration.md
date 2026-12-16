# Shelter registration identity review in Flutter

Verification belongs to a pending shelter registration. Approved shelters keep their existing status. New or still-pending registrations need an approval tied to their own shelter ID.

## Applicant checklist in Flutter

| Step | What the representative provides | Flutter behavior |
| --- | --- | --- |
| Personal profile | First name, first surname, phone, birth date, and address. Personal city and department are optional as a pair. | Prefill and save the signed-in user's profile. Continue after the save succeeds. |
| Shelter details and photos | Shelter name, phone, address, city, and one to five shelter photos. Contact email, department, and postal code are optional. | Save the shelter, retain its ID, upload and register the photos, and refresh readiness before continuing. |
| Identity | **Foto con ID** and **Identificación oficial**. | Open a verification attempt using the shelter ID. Upload and register both files, then submit the attempt. Remove the proof-of-address prompt from the preview. |
| Waiting for approval | The representative waits for the admin's decision. | Show whether identity is being reviewed, the shelter is awaiting final approval, or corrections are needed. Reload the status when the user returns. |

The profile form, shelter details and photo upload, and overview readiness checklist already exist in Flutter. The shelter version of `IdVerificationScreen` and `ShelterApprovalScreen` still use preview behavior. The identity screen needs the saved shelter ID from the flow, or must resolve it from readiness when reopening the route. Continue to the status screen only after `submit_identity_verification` succeeds. Use the existing signed-in session for each call, and keep retry state scoped to the current shelter and attempt.

On the status screen, read `shelter_status` and the most recent identity attempt for that `shelter_id`. Readiness alone cannot distinguish an identity awaiting review from one that needs correction. If the identity was rejected, show its reason and let the representative start a fresh attempt on the same registration. If the shelter registration was rejected, show the shelter's rejection reason and offer the existing edit and resubmit path. When the shelter is approved, refresh account access before showing shelter management.

## Representative flow

1. Call `save_shelter_registration` with the signed-in representative's session and retain the returned shelter ID. Pass `p_shelter_id` when editing an existing registration. The first save resolves any existing registration before creating one, so a retry uses the same record. Provide `p_name`, `p_phone` in international format, `p_address`, and `p_city`. Send optional `p_contact_email`, `p_department`, and `p_postal_code` as null when empty. If the registration was rejected, save the edited details and call `resubmit_shelter` when the representative chooses to resubmit.
2. Call `start_shelter_identity` with the pending registration ID. Supabase reuses its draft, submitted or approved attempt. A rejected identity attempt can be replaced by calling the same RPC again on the pending registration.

   ```dart
   final attempt = await client.rpc(
     'start_shelter_identity',
     params: {'p_shelter_id': shelterId},
   );
   ```

3. For a draft, upload **Foto con ID** and **Identificación oficial** using the private `identity-documents` bucket. For each file, register `verification_id`, `document_type` (`photo_with_id` or `official_id`), `provider`, `bucket`, and `object_key` in `identity_documents`. Use an object key in the form `<account-id>/<verification-id>/<filename>`. Call `submit_identity_verification` with `p_verification_id` once both objects and metadata rows are present.
4. Show the submitted status while awaiting review. When the ID is rejected, display its `rejection_reason` and let the representative upload a fresh attempt on the same registration. A successful identity review leaves the shelter registration pending for the admin's final decision.

## Upload shelter photos

Let the representative select up to **five photos** while entering shelter details. On **Continuar**, save the shelter record first, then upload the selected photos. At least one uploaded and registered photo is required for final shelter approval. The representative can complete the photo and identity steps in either order.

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
- The representative and admins can view registered photos before approval. Signed-in adopters can view registered photos once the shelter is approved. Load the metadata by shelter ID and sign the object keys with the viewer's session. [Cover photo query and signing](flutter-shelter-directory.md#load-cover-photos)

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
| `profile_completed` | The representative saved a first name, first surname, phone, birth date, and address. Their personal city and department are either both populated or both omitted. |
| `identity_verified` | An admin approved the representative's identity for this registration. A submitted identity that is still under review returns false. |
| `shelter_data_completed` | The registration has a name, phone, address, and city. Contact email, postal code, and department are optional. |
| `shelter_photos_completed` | At least one registered photo has a matching Storage file. |
| `ready_for_review` | The profile, identity, shelter data, and photos are complete, and the registration is pending the admin's final decision. |

Use the flags to display the checklist and refresh them after edits or identity review. The RPC is read-only. Save the shelter record before calling `start_shelter_identity`, even while `ready_for_review` is false. Passing another account's registration ID returns null for the shelter ID and status and false for the shelter and identity steps.

## Admin detail

In `AdminShelterRepository`, look up `identity_verifications` by **`shelter_id`**, using the shelter ID from the detail route. Read `id`, `status`, `submitted_at`, `reviewed_at`, and `rejection_reason`. Pick the latest submitted attempt by `submitted_at` descending and ID as the tie-breaker. The existing representative-ID lookup needs to change to this request-specific lookup.

For a pending identity attempt on a pending registration, query `identity_documents` by `verification_id` and open the files with the existing private Storage flow. Request signed URLs only when the reviewer opens the images and use a short lifetime. After the decision, display the status and reason from the identity row. Admin access to the image files ends after the identity decision or when the registration leaves pending status.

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

Refresh the detail after identity review. Show the shelter photos separately from the identity documents. For a pending registration, check that the identity is approved and at least one registered photo can be loaded before enabling **Aprobar refugio**. Call `review_shelter` with `p_shelter_id`, `p_approved` and a rejection reason when appropriate. Supabase enforces both the identity approval and photo requirement for that registration.

## Verify

The [shelter registration database checks](tests/shelter_identity_checks.sql) use rolled-back QA fixtures and simulated Storage objects. They cover photo ownership, visibility before and after approval, and rejection of approval without a photo. For Flutter integration, upload a synthetic image with a signed-in QA account, retry metadata registration, verify photo visibility as the admin and an adopter, and check the resulting readiness flags.
