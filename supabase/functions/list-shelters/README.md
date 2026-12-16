# Shelter lists and registration photos

Call the `list-shelters` Edge Function with the signed-in Supabase client.

| Scope | Result |
| --- | --- |
| `catalog` (default) | Approved shelters for **Refugios**, sorted by name. |
| `current` | Pending registrations, available to admins. |
| `past` | Approved and rejected registrations ordered by review date, available to admins. |
| `own` | Registrations belonging to the signed-in representative. |

```dart
final response = await client.functions.invoke(
  'list-shelters',
  body: {
    'scope': 'catalog',
    'page': 0,
    'page_size': 12,
    if (shelterId != null) 'shelter_id': shelterId,
  },
);
```

The response contains `shelters`, `page`, `page_size`, and `has_more`. Pages start at 0 and the maximum page size is 50. Each record has a `photos` array. Lists return at most the cover. Passing `shelter_id` returns the matching shelter and all its photos in display order. For the non-catalog scopes, a filtered detail also includes the registration fields. Use `shelters.firstOrNull` for detail.

Each photo includes `id`, `sort_order`, and a signed `url` with `expires_at`. URLs expire after 15 minutes. Use the existing placeholder for an empty array or a null URL. The API uses the caller's session to read and sign shelter photos. Identity document images use the existing separate review flow.
