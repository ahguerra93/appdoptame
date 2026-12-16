# Adoption identity verification in Flutter

The adopter submits two images for one adoption request. The representative of the approved shelter that manages the pet reviews them. Identity approval moves that request to `pending`. The separate `accept_adoption` action reserves the pet and starts the 14-day trial.

| When | Adoption request | Identity attempt |
| --- | --- | --- |
| Applicant starts or resumes capture | `awaiting_verification` | `draft` |
| Applicant submits both images | `awaiting_verification` | `pending` |
| Shelter asks for a correction | `awaiting_verification` | `rejected` |
| Shelter approves the identity | `pending` | `approved` |
| Shelter accepts the adoption | `in_progress` | `approved` |

## Applicant capture and submission

`CompleteProfileCubit` already saves the profile and calls `submit_adoption_request`. `IdVerificationScreen` receives the resulting request ID. Use that ID when opening capture or resuming from **Favoritos → En proceso**. Load the applicant's request by ID and check its status before beginning capture. For an existing attempt, use the request's `verification_id` to read `status` and `rejection_reason` from `identity_verifications`.

```dart
final attempt = await client.rpc<Object?>(
  'start_adoption_identity',
  params: {'p_request_id': requestId},
).single();
```

Supabase reuses the current draft or submitted attempt. For a rejected attempt, show the correction reason and call the same RPC when the applicant chooses to retry. It creates a fresh draft linked to the same application. If documents are already submitted, show the waiting state. Capture **Foto con ID** (`photo_with_id`) and **Identificación oficial** (`official_id`). Remove the preview's proof-of-address prompt for this flow.

Upload each image to the private `identity-documents` bucket, then register its metadata. The bucket accepts JPEG, PNG, and WebP up to 10 MiB per image. The example uses JPEG bytes and a stable object key for retries.

```dart
const bucket = 'identity-documents';
final objectKey = '$accountId/$attemptId/$documentType.jpg';

await client.storage.from(bucket).uploadBinary(
  objectKey,
  jpegBytes,
  fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: false),
);

await client.from('identity_documents').insert({
  'verification_id': attemptId,
  'document_type': documentType,
  'provider': 'supabase',
  'bucket': bucket,
  'object_key': objectKey,
});
```

On retry, reload the draft's metadata. A matching row and file already count toward completion. If only the file exists, register its metadata. If the applicant intentionally replaces a draft image, remove the old metadata and file before saving the replacement. After both images are registered, submit:

```dart
await client.rpc(
  'submit_identity_verification',
  params: {'p_verification_id': attemptId},
);
```

Supabase checks that both objects exist and notifies the shelter. Refresh the applicant's request after submission and when they reopen it. Keep failed uploads retryable on the same attempt.

## Shelter review

Add `awaiting_verification` to the shelter repository's active list filter. The existing RPC only exposes those requests to the shelter once the applicant submits documents. In `ShelterAdoptionDetailScreen`, show **Verificación de identidad** for these rows. Query the pending attempt by `adoption_request_id`:

```dart
final attempt = await client
    .from('identity_verifications')
    .select('id, status')
    .eq('adoption_request_id', requestId)
    .eq('status', 'pending')
    .maybeSingle();
```

If the attempt is missing, refresh the request and list. It may have been reviewed or closed. Otherwise, query `identity_documents` for `document_type` and `object_key` using the attempt's ID as `verification_id`. Fetch each image on demand with the signed-in reviewer, and keep image bytes and any short-lived signed URLs out of persistent caches and logs. The representative's access to fetch files ends after review or request closure.

```dart
await client.rpc(
  'review_adoption_identity',
  params: {
    'p_request_id': requestId,
    'p_verification_id': attemptId,
    'p_approved': approved,
    if (!approved) 'p_rejection_reason': reason.trim(),
  },
);
```

Use **Aprobar identidad** and **Solicitar corrección**. Require a reason for corrections. After a decision, discard the loaded images and refresh the detail and queue. The request leaves the shelter's review queue when it needs a correction and returns after resubmission. When identity is approved, show the existing adoption decision actions.

## Verify

Use synthetic test images. Check that an incomplete attempt cannot submit, another shelter cannot view or review it, corrections create a fresh attempt on the same request, and approval leaves the applicant's other requests unchanged. Confirm that only adoption acceptance starts the trial. The [database checks](tests/adoption_identity_checks.sql) simulate Storage objects and roll back their writes. Include an authenticated Storage upload and download in Flutter QA.

[Supabase Dart Storage upload reference](https://supabase.com/docs/reference/dart/storage-from-upload)
