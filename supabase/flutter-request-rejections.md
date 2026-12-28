# Rejecting adoption and shelter requests

Both rejection actions require a nonblank reason and an explicit identity-related flag. Collect these from the reviewer, then call the relevant function with the signed-in session.

```dart
await client.rpc('reject_adoption', params: {
  'p_request_id': requestId,
  'p_reason': reason.trim(),
  'p_identity_related': identityRelated,
});

await client.rpc('reject_shelter', params: {
  'p_shelter_id': shelterId,
  'p_reason': reason.trim(),
  'p_identity_related': identityRelated,
});
```

The shelter representative rejects a pending adoption request. An admin rejects a pending shelter registration. The request retains `rejection_reason` and `rejection_category` (`identity` or `other`). Show the reason to the applicant from the corresponding request row.

When identity is the reason, the approved identity attempt becomes rejected. The applicant can create a new identity attempt when they start a new adoption request or resubmit their shelter registration. Existing identity correction actions before request rejection continue to allow corrections on the same pending request.

For shelter registration, call `resubmit_shelter` before starting a fresh identity attempt. For adoption, explicitly submit a new request for an available pet before starting identity capture. Handle stale decisions and failed saves by refreshing the request and keeping the entered reason available for retry.
