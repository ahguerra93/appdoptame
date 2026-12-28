// Use the caller's JWT for every upstream request. No elevated credentials.
const enums = {
  species: ['DOG'],
  age_group: ['puppy', 'young', 'adult', 'senior'],
  sex: ['male', 'female'],
  size: ['small', 'medium', 'large'],
  housing: ['house', 'apartment', 'both'],
  energy: ['low', 'medium', 'high'],
  temperament: ['playful', 'calm', 'affectionate', 'social', 'shy', 'protective', 'curious', 'independent', 'loving'],
  listing_status: ['draft', 'listed', 'archived', 'adopted'],
};
const booleans = ['good_with_children', 'good_with_other_pets', 'sterilized', 'vaccinations_up_to_date', 'dewormed'];
const allowed = new Set(['scope', 'shelter_id', 'page', 'page_size', ...Object.keys(enums), ...booleans]);
const uuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const ttl = 900;
const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};
const reply = (status, body) => new Response(JSON.stringify(body), {
  status, headers: { ...cors, 'Content-Type': 'application/json', 'Cache-Control': 'private, no-store' },
});
class BadInput extends Error {}
function validate(body) {
  if (!body || typeof body !== 'object' || Array.isArray(body)) throw new BadInput('Expected a JSON object');
  for (const key of Object.keys(body)) if (!allowed.has(key)) throw new BadInput(`Unknown field: ${key}`);
  const scope = body.scope ?? 'catalog';
  if (!['catalog', 'shelter'].includes(scope)) throw new BadInput('Invalid scope');
  const shelter = body.shelter_id;
  if (shelter != null && (typeof shelter !== 'string' || !uuid.test(shelter))) throw new BadInput('Invalid shelter_id');
  if (scope === 'shelter' && !shelter) throw new BadInput('shelter_id is required for shelter scope');
  const page = body.page ?? 0, pageSize = body.page_size ?? 20;
  if (!Number.isInteger(page) || page < 0 || page > 10000 || !Number.isInteger(pageSize) || pageSize < 1 || pageSize > 50) throw new BadInput('Invalid pagination');
  const filters = new URLSearchParams();
  if (shelter) filters.set('shelter_id', `eq.${shelter.toLowerCase()}`);
  for (const [field, values] of Object.entries(enums)) {
    const value = body[field];
    if (value == null) continue;
    if (field === 'listing_status' && scope !== 'shelter') throw new BadInput('listing_status is only valid for shelter scope');
    const selected = Array.isArray(value) ? [...new Set(value)] : [value];
    if (selected.length > values.length || selected.some(v => !values.includes(v))) throw new BadInput(`Invalid ${field}`);
    if (!selected.length) continue;
    if (field === 'temperament') filters.set(field, `cs.{${selected.join(',')}}`);
    else if (field === 'housing' && selected.length === 1 && selected[0] !== 'both') filters.set(field, `in.(${selected[0]},both)`);
    else filters.set(field, `in.(${selected.join(',')})`);
  }
  for (const field of booleans) {
    const value = body[field];
    if (value == null) continue;
    if (typeof value !== 'boolean') throw new BadInput(`Invalid ${field}`);
    filters.set(field, `eq.${value}`);
  }
  return { scope, shelter, page, pageSize, filters };
}

export function createHandler({ url, key, fetcher = fetch, now = Date.now }) {
  const base = url?.replace(/\/$/, '');
  return async function handle(req) {
    if (req.method === 'OPTIONS') return new Response(null, { status: 204, headers: cors });
    if (req.method !== 'POST') return reply(405, { error: 'method_not_allowed' });
    const authorization = req.headers.get('authorization');
    if (!authorization || !/^Bearer \S+$/i.test(authorization)) return reply(401, { error: 'unauthorized' });
    if (!base || !key) return reply(500, { error: 'server_configuration' });
    try {
      // Validate the token even when the gateway has already checked it.
      const headers = { apikey: key, Authorization: authorization, 'Content-Type': 'application/json' };
      const auth = await fetcher(`${base}/auth/v1/user`, { headers });
      if (auth.status === 401 || auth.status === 403) return reply(401, { error: 'unauthorized' });
      if (!auth.ok) return reply(502, { error: 'auth_unavailable' });
      const user = await auth.json();
      if (!uuid.test(user.id ?? '') || user.is_anonymous === true) return reply(401, { error: 'unauthorized' });
      let input;
      try { input = validate(await req.json()); }
      catch (error) { return reply(400, { error: 'invalid_request', message: error instanceof BadInput ? error.message : 'Invalid JSON' }); }
      const { scope, shelter, page, pageSize, filters } = input;
      const table = scope === 'catalog' ? 'available_pets' : 'pets';
      if (scope === 'shelter') {
        const check = new URLSearchParams({ select: 'id', id: `eq.${shelter}`, representative_id: `eq.${user.id}`, can_operate: 'is.true', limit: '1' });
        const res = await fetcher(`${base}/rest/v1/shelters?${check}`, { headers });
        if (!res.ok) return reply(502, { error: 'catalog_unavailable' });
        if (!(await res.json()).length) return reply(403, { error: 'shelter_access_denied' });
        // Reapply ownership and eligibility in the inventory query itself.
        filters.set('shelters.representative_id', `eq.${user.id}`);
        filters.set('shelters.can_operate', 'is.true');
      }
      filters.set('select', '*,pet_photos(id,provider,bucket,object_key,sort_order)' + (scope === 'shelter' ? ',shelters!inner(id)' : ''));
      filters.set('pet_photos.order', 'sort_order.asc,id.asc');
      filters.set('pet_photos.limit', '1');
      filters.set('order', scope === 'catalog'
        ? 'published_at.desc.nullslast,id.asc'
        : 'created_at.desc,id.asc');
      filters.set('offset', String(page * pageSize));
      filters.set('limit', String(pageSize + 1));
      const rowsResponse = await fetcher(`${base}/rest/v1/${table}?${filters}`, { headers });
      if (!rowsResponse.ok) return reply(502, { error: 'catalog_unavailable' });
      const rows = await rowsResponse.json();
      if (!Array.isArray(rows)) return reply(502, { error: 'catalog_unavailable' });
      const pets = rows.slice(0, pageSize);
      const favoriteIds = new Set();
      if (scope === 'catalog' && pets.length) {
        const petIds = pets.map(pet => pet.id);
        if (petIds.some(id => typeof id !== 'string' || !uuid.test(id))) {
          return reply(502, { error: 'catalog_unavailable' });
        }
        const favoriteFilters = new URLSearchParams({
          select: 'pet_id',
          profile_id: `eq.${user.id}`,
          pet_id: `in.(${petIds.join(',')})`,
        });
        const favoritesResponse = await fetcher(`${base}/rest/v1/favorites?${favoriteFilters}`, { headers });
        if (!favoritesResponse.ok) return reply(502, { error: 'favorites_unavailable' });
        const favorites = await favoritesResponse.json();
        if (!Array.isArray(favorites)) return reply(502, { error: 'favorites_unavailable' });
        for (const favorite of favorites) favoriteIds.add(favorite.pet_id);
      }
      const paths = [...new Set(pets.flatMap(p => (p.pet_photos ?? []).filter(photo => photo.provider === 'supabase' && photo.bucket === 'pet-photos' && typeof photo.object_key === 'string' && photo.object_key.startsWith(`${p.id}/`)).map(photo => photo.object_key)))];
      const signed = new Map();
      const expiresAt = new Date(now() + ttl * 1000).toISOString();
      if (paths.length) {
        const response = await fetcher(`${base}/storage/v1/object/sign/pet-photos`, {
          headers, method: 'POST', body: JSON.stringify({ paths, expiresIn: ttl }),
        });
        if (!response.ok) return reply(502, { error: 'photo_urls_unavailable' });
        const result = await response.json();
        if (!Array.isArray(result)) return reply(502, { error: 'photo_urls_unavailable' });
        for (const item of result) {
          if (paths.includes(item.path) && typeof item.signedURL === 'string' && item.signedURL.startsWith('/object/sign/pet-photos/')) signed.set(item.path, `${base}/storage/v1${item.signedURL}`);
        }
      }
      return reply(200, {
        pets: pets.map(({ pet_photos, shelters: _shelters, ...pet }) => ({
          ...pet,
          ...(scope === 'catalog' ? { is_favorite: favoriteIds.has(pet.id) } : {}),
          photos: (pet_photos ?? []).map(photo => ({ ...photo, url: photo.provider === 'supabase' && photo.bucket === 'pet-photos' && photo.object_key?.startsWith(`${pet.id}/`) ? signed.get(photo.object_key) ?? null : null, expires_at: photo.provider === 'supabase' && photo.bucket === 'pet-photos' && photo.object_key?.startsWith(`${pet.id}/`) && signed.has(photo.object_key) ? expiresAt : null })),
        })),
        page, page_size: pageSize, has_more: rows.length > pageSize,
      });
    } catch {
      // Never log credentials, upstream response bodies, or signed URLs.
      return reply(502, { error: 'catalog_unavailable' });
    }
  };
}
