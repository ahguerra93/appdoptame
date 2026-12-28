const uuid = /^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$/i;
const bucket = 'shelter-photos';
const ttl = 900;

function reply(status, data) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { 'Content-Type': 'application/json', 'Cache-Control': 'private, no-store' },
  });
}

export function createHandler({ url, key, fetcher = fetch, now = Date.now }) {
  const base = url?.replace(/\/$/, '');
  return async function handle(request) {
    if (request.method !== 'POST') return reply(405, { error: 'method_not_allowed' });
    const authorization = request.headers.get('authorization');
    if (!authorization || !/^Bearer \S+$/i.test(authorization)) return reply(401, { error: 'unauthorized' });
    if (!base || !key) return reply(500, { error: 'server_configuration' });

    let input;
    try {
      input = await request.json();
    } catch {
      return reply(400, { error: 'invalid_request' });
    }
    if (!input || typeof input !== 'object' || Array.isArray(input)
        || Object.keys(input).some(field => !['scope', 'shelter_id', 'page', 'page_size'].includes(field))) {
      return reply(400, { error: 'invalid_request' });
    }
    const { scope = 'catalog', shelter_id: shelterId, page = 0, page_size: size = 20 } = input;
    if (!['catalog', 'current', 'past', 'own'].includes(scope)
        || (shelterId !== undefined && (typeof shelterId !== 'string' || !uuid.test(shelterId)))
        || !Number.isInteger(page) || page < 0 || page > 10000
        || !Number.isInteger(size) || size < 1 || size > 50) {
      return reply(400, { error: 'invalid_request' });
    }

    const headers = { apikey: key, Authorization: authorization, 'Content-Type': 'application/json' };
    try {
      const auth = await fetcher(`${base}/auth/v1/user`, { headers });
      if (auth.status === 401 || auth.status === 403) return reply(401, { error: 'unauthorized' });
      if (!auth.ok) return reply(502, { error: 'auth_unavailable' });
      const user = await auth.json();
      if (!uuid.test(user.id ?? '') || user.is_anonymous === true) return reply(401, { error: 'unauthorized' });

      if (scope === 'current' || scope === 'past') {
        const access = await fetcher(`${base}/rest/v1/rpc/current_account_access`, { headers });
        if (!access.ok) return reply(502, { error: 'account_access_unavailable' });
        if ((await access.json()).is_admin !== true) return reply(403, { error: 'admin_required' });
      }

      const query = new URLSearchParams({ offset: String(page * size), limit: String(size + 1) });
      let source = 'shelters';
      if (scope === 'catalog') {
        source = 'rpc/list_approved_shelters';
        query.set('order', 'name.asc,id.asc');
      } else {
        const fields = 'id,name,city,status,created_at,reviewed_at,identity_verified,shelter_identity_review_status';
        query.set('select', shelterId ? `${fields},representative_id,contact_email,phone,address,department,postal_code,rejection_reason` : fields);
        query.set('order', scope === 'past' ? 'reviewed_at.desc.nullslast,id.desc' : 'created_at.desc,id.desc');
        if (scope === 'own') query.set('representative_id', `eq.${user.id}`);
        if (scope === 'current') {
          query.set('status', 'in.(pending,approved)');
          query.set('shelter_identity_review_status', 'eq.pending');
        }
        if (scope === 'past') query.set('shelter_identity_review_status', 'in.(approved,rejected)');
      }
      if (shelterId) query.set('id', `eq.${shelterId}`);
      const rows = await fetcher(`${base}/rest/v1/${source}?${query}`, { headers });
      if (!rows.ok) return reply(502, { error: 'shelters_unavailable' });
      const results = await rows.json();
      if (!Array.isArray(results)) return reply(502, { error: 'shelters_unavailable' });
      const shelters = results.slice(0, size);

      const photosByShelter = new Map();
      const signed = new Map();
      const expiresAt = new Date(now() + ttl * 1000).toISOString();
      if (shelters.length) {
        const ids = shelters.map(({ id }) => id);
        if (ids.some(id => !uuid.test(id ?? ''))) return reply(502, { error: 'shelters_unavailable' });
        const photoQuery = new URLSearchParams({
          select: 'id,shelter_id,object_key,sort_order',
          shelter_id: `in.(${ids.join(',')})`,
          order: 'sort_order.asc,id.asc',
        });
        const photos = await fetcher(`${base}/rest/v1/shelter_photos?${photoQuery}`, { headers });
        if (!photos.ok) return reply(502, { error: 'photos_unavailable' });
        const photoRows = await photos.json();
        if (!Array.isArray(photoRows)) return reply(502, { error: 'photos_unavailable' });
        const paths = new Set();
        for (const photo of photoRows) {
          if (!ids.includes(photo.shelter_id) || typeof photo.object_key !== 'string'
              || !photo.object_key.startsWith(`${photo.shelter_id}/`)) continue;
          const existing = photosByShelter.get(photo.shelter_id) ?? [];
          if (!shelterId && existing.length) continue;
          existing.push(photo);
          photosByShelter.set(photo.shelter_id, existing);
          paths.add(photo.object_key);
        }
        if (paths.size) {
          const response = await fetcher(`${base}/storage/v1/object/sign/${bucket}`, {
            headers, method: 'POST', body: JSON.stringify({ paths: [...paths], expiresIn: ttl }),
          });
          if (!response.ok) return reply(502, { error: 'photo_urls_unavailable' });
          const links = await response.json();
          if (!Array.isArray(links)) return reply(502, { error: 'photo_urls_unavailable' });
          for (const { path, signedURL } of links) {
            if (paths.has(path) && typeof signedURL === 'string' && signedURL.startsWith(`/object/sign/${bucket}/`)) {
              signed.set(path, `${base}/storage/v1${signedURL}`);
            }
          }
        }
      }
      return reply(200, {
        shelters: shelters.map(shelter => ({
          ...shelter,
          photos: (photosByShelter.get(shelter.id) ?? []).map(({ id, object_key, sort_order }) => ({
            id, sort_order, url: signed.get(object_key) ?? null,
            expires_at: signed.has(object_key) ? expiresAt : null,
          })),
        })),
        page, page_size: size, has_more: results.length > size,
      });
    } catch {
      return reply(502, { error: 'shelters_unavailable' });
    }
  };
}
