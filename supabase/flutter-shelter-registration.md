# Shelter registration identity review in Flutter

Verification belongs to a pending shelter registration. Approved shelters keep their existing status. New or still-pending registrations need an approval tied to their own shelter ID.

## Representative flow

1. Save the registration in `shelters` with the signed-in user's ID as `representative_id` and retain the returned shelter ID. Resume the same pending record on retry. If the registration itself was rejected, call `resubmit_shelter` before continuing.
2. Call `start_shelter_identity` with the pending registration ID. Supabase reuses its draft, submitted or approved attempt. A rejected identity attempt can be replaced by calling the same RPC again on the pending registration.

   ```dart
   final attempt = await client.rpc(
     'start_shelter_identity',
     params: {'p_shelter_id': shelterId},
   );
   ```

3. For a draft, upload **Foto con ID** and **Identificación oficial** using the private `identity-documents` bucket. For each file, register `verification_id`, `document_type` (`photo_with_id` or `official_id`), `provider`, `bucket`, and `object_key` in `identity_documents`. Use an object key in the form `<account-id>/<verification-id>/<filename>`. Call `submit_identity_verification` with `p_verification_id` once both objects and metadata rows are present.
4. Show the submitted status while awaiting review. When the ID is rejected, display its `rejection_reason` and let the representative upload a fresh attempt on the same registration. A successful identity review leaves the shelter registration pending for the admin's final decision.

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

Refresh the detail after identity review. Enable **Aprobar refugio** when that registration's identity is approved and its shelter status is pending. Call `review_shelter` with `p_shelter_id`, `p_approved` and a rejection reason when appropriate. Supabase checks the approval for that exact registration.

## Verify

The [shelter identity database checks](tests/shelter_identity_checks.sql) use rolled-back QA fixtures and simulated Storage objects. They cover a second registration for the same person, correction and resubmission, reviewer access to files, and final shelter approval. Run the authenticated workflow with synthetic files as part of Flutter integration.
