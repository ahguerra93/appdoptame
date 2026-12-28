const uuid = /^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$/i;
const statuses = ['awaiting_verification', 'pending', 'in_progress', 'completed', 'rejected', 'cancelled', 'closed_unavailable'];
const ttl = 900;

const reply = (status, body) => new Response(JSON.stringify(body), {
  status, headers: { 'Content-Type': 'application/json', 'Cache-Control': 'private, no-store' },
});

export function createHandler({ url, key, fetcher = fetch, now = Date.now }) {
  const base = url?.replace(/\/$/, '');
  return async function handle(request) {
    if (request.method !== 'POST') return reply(405, { error: 'method_not_allowed' });
    const authorization = request.headers.get('authorization');
    if (!authorization || !/^Bearer \S+$/i.test(authorization)) return reply(401, { error: 'unauthorized' });
    if (!base || !key) return reply(500, { error: 'server_configuration' });
    let body;
    try { body = await request.json(); } catch { return reply(400, { error: 'invalid_request' }); }
    if (!body || Array.isArray(body) || typeof body !== 'object'
        || Object.keys(body).some(k => !['scope', 'shelter_id', 'request_id', 'statuses', 'page', 'page_size'].includes(k))) {
      return reply(400, { error: 'invalid_request' });
    }
    const { scope, shelter_id: shelterId, request_id: requestId, statuses: selected, page = 0, page_size: pageSize = 20 } = body;
    if (!['adopter', 'shelter'].includes(scope)
        || (scope === 'shelter' && !uuid.test(shelterId ?? ''))
        || (scope === 'adopter' && shelterId !== undefined)
        || (requestId !== undefined && !uuid.test(requestId))
        || (selected !== undefined && (!Array.isArray(selected) || selected.length === 0 || selected.some(s => !statuses.includes(s))))
        || !Number.isInteger(page) || page < 0 || page > 10000
        || !Number.isInteger(pageSize) || pageSize < 1 || pageSize > 50) {
      return reply(400, { error: 'invalid_request' });
    }
    const headers = { apikey: key, Authorization: authorization, 'Content-Type': 'application/json' };
    try {
      const auth = await fetcher(`${base}/auth/v1/user`, { headers });
      if (auth.status === 401 || auth.status === 403) return reply(401, { error: 'unauthorized' });
      if (!auth.ok) return reply(502, { error: 'auth_unavailable' });
      const user = await auth.json();
      if (!uuid.test(user.id ?? '') || user.is_anonymous === true) return reply(401, { error: 'unauthorized' });
      if (scope === 'shelter') {
        const check = new URLSearchParams({ select: 'id', id: `eq.${shelterId}`, representative_id: `eq.${user.id}`, can_operate: 'is.true' });
        const response = await fetcher(`${base}/rest/v1/shelters?${check}`, { headers });
        if (!response.ok) return reply(502, { error: 'requests_unavailable' });
        if (!(await response.json()).length) return reply(403, { error: 'shelter_access_denied' });
      }
      const params = new URLSearchParams({
        order: scope === 'shelter' ? 'created_at.desc,request_id.desc' : 'created_at.desc,id.desc',
        offset: String(page * pageSize), limit: String(pageSize + 1),
      });
      if (selected) params.set('status', `in.(${[...new Set(selected)].join(',')})`);
      if (requestId) params.set(scope === 'shelter' ? 'request_id' : 'id', `eq.${requestId}`);
      let resource = 'adoption_requests';
      if (scope === 'shelter') {
        resource = 'rpc/shelter_adoption_requests';
        params.set('shelter', shelterId);
      } else {
        params.set('applicant_id', `eq.${user.id}`);
        params.set('select', 'id,pet_id,status,created_at,approved_at,review_due_at,closed_at,rejection_reason,rejection_category');
      }
      const response = await fetcher(`${base}/rest/v1/${resource}?${params}`, { headers });
      if (!response.ok) return reply(502, { error: 'requests_unavailable' });
      const rows = await response.json();
      if (!Array.isArray(rows)) return reply(502, { error: 'requests_unavailable' });
      const entries = rows.slice(0, pageSize);
      const ids = [...new Set(entries.map(row => row.pet_id))];
      if (ids.some(id => !uuid.test(id ?? ''))) return reply(502, { error: 'requests_unavailable' });
      const pets = new Map();
      const signed = new Map();
      const expiresAt = new Date(now() + ttl * 1000).toISOString();
      if (ids.length) {
        const params = new URLSearchParams({
          select: 'id,name,pet_photos(id,provider,bucket,object_key,sort_order)',
          id: `in.(${ids.join(',')})`,
          'pet_photos.order': 'sort_order.asc,id.asc',
          'pet_photos.limit': '1',
        });
        const response = await fetcher(`${base}/rest/v1/pets?${params}`, { headers });
        if (!response.ok) return reply(502, { error: 'pets_unavailable' });
        const values = await response.json();
        if (!Array.isArray(values)) return reply(502, { error: 'pets_unavailable' });
        const paths = new Set();
        for (const pet of values) {
          if (!ids.includes(pet.id)) continue;
          const photo = pet.pet_photos?.[0];
          if (photo?.provider === 'supabase' && photo.bucket === 'pet-photos'
              && typeof photo.object_key === 'string' && photo.object_key.startsWith(`${pet.id}/`)) {
            paths.add(photo.object_key);
          }
          pets.set(pet.id, pet);
        }
        if (paths.size) {
          const response = await fetcher(`${base}/storage/v1/object/sign/pet-photos`, {
            method: 'POST', headers, body: JSON.stringify({ paths: [...paths], expiresIn: ttl }),
          });
          if (!response.ok) return reply(502, { error: 'photo_urls_unavailable' });
          const links = await response.json();
          if (!Array.isArray(links)) return reply(502, { error: 'photo_urls_unavailable' });
          for (const { path, signedURL } of links) {
            if (paths.has(path) && typeof signedURL === 'string' && signedURL.startsWith('/object/sign/pet-photos/')) {
              signed.set(path, `${base}/storage/v1${signedURL}`);
            }
          }
        }
      }
      return reply(200, {
        requests: entries.map(row => {
          const pet = pets.get(row.pet_id);
          const photo = pet?.pet_photos?.[0];
          const path = photo?.object_key;
          const url = signed.get(path) ?? null;
          return { ...row, pet: pet ? {
            id: pet.id, name: pet.name,
            cover_photo: url ? { url, expires_at: expiresAt } : null,
          } : null };
        }),
        page, page_size: pageSize, has_more: rows.length > pageSize,
      });
    } catch {
      return reply(502, { error: 'requests_unavailable' });
    }
  };
}
