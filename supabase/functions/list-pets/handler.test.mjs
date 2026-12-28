import test from 'node:test';
import assert from 'node:assert/strict';
import { createHandler } from './handler.mjs';
const uid = '00000000-0000-4000-8000-000000000001';
const shelter = '00000000-0000-4000-8000-000000000002';
const id = '00000000-0000-4000-8000-000000000003';
const path = `${id}/cover.jpg`;
const row = { id, shelter_id: shelter, name: 'QA Pet', pet_photos: [{ id: 'photo', provider: 'supabase', bucket: 'pet-photos', object_key: path, sort_order: 0 }] };
const json = (data, status = 200) => new Response(JSON.stringify(data), { status });
function setup({ owner = true, authorized = true, rows = [row], signing = true, favorites = [], favoritesStatus = 200 } = {}) {
  const calls = [];
  const handle = createHandler({ url: 'https://dev.example', key: 'public', now: () => 0,
    fetcher: async (url, options) => {
      const u = new URL(url); calls.push({ u, options });
      assert.equal(options.headers.Authorization, 'Bearer test-token');
      assert.equal(options.headers.apikey, 'public');
      if (u.pathname === '/auth/v1/user') return authorized ? json({ id: uid }) : json({}, 401);
      if (u.pathname === '/rest/v1/shelters') return json(owner ? [{ id: shelter }] : []);
      if (u.pathname === '/rest/v1/favorites') return json(favorites, favoritesStatus);
      if (u.pathname === '/storage/v1/object/sign/pet-photos') return json(signing ? [{ path, signedURL: `/object/sign/pet-photos/${path}?token=fixture` }] : [{ path, error: 'missing' }]);
      if (u.pathname === '/rest/v1/available_pets' || u.pathname === '/rest/v1/pets') return json(rows);
      throw Error('Unexpected call');
    },
  });
  return { calls, invoke: (body, auth = true, method = 'POST') => handle(new Request('https://edge.example', { method, headers: auth ? { Authorization: 'Bearer test-token' } : {}, ...(method === 'POST' ? { body: JSON.stringify(body) } : {}) })) };
}
test('catalog filters, stable pagination, single cover signing batch', async () => {
  const { invoke, calls } = setup({ rows: [row, { ...row, id: 'next', pet_photos: [] }], favorites: [{ pet_id: id }] });
  const response = await invoke({ shelter_id: shelter, age_group: ['puppy', 'young'], temperament: ['calm', 'social'], housing: 'house', good_with_children: true, page: 1, page_size: 1 });
  assert.equal(response.status, 200);
  const data = await response.json();
  assert.equal(data.has_more, true); assert.equal(data.pets.length, 1);
  assert.equal(data.pets[0].is_favorite, true);
  assert.equal(data.pets[0].photos[0].url, `https://dev.example/storage/v1/object/sign/pet-photos/${path}?token=fixture`);
  assert.equal(data.pets[0].photos[0].expires_at, '1970-01-01T00:15:00.000Z');
  const q = calls[1].u.searchParams;
  assert.equal(calls[1].u.pathname, '/rest/v1/available_pets');
  assert.equal(q.get('shelter_id'), `eq.${shelter}`); assert.equal(q.get('age_group'), 'in.(puppy,young)');
  assert.equal(q.get('temperament'), 'cs.{calm,social}'); assert.equal(q.get('housing'), 'in.(house,both)');
  assert.equal(q.get('good_with_children'), 'eq.true'); assert.equal(q.get('offset'), '1'); assert.equal(q.get('limit'), '2');
  assert.equal(q.get('pet_photos.limit'), '1'); assert.equal(q.get('order'), 'published_at.desc.nullslast,id.asc');
  assert.equal(calls[2].u.pathname, '/rest/v1/favorites');
  assert.equal(calls[2].u.searchParams.get('profile_id'), `eq.${uid}`);
  assert.equal(calls[2].u.searchParams.get('pet_id'), `in.(${id})`);
  assert.deepEqual(JSON.parse(calls[3].options.body), { paths: [path], expiresIn: 900 });
  assert.equal(calls.length, 4);
});
test('shelter inventory checks registration eligibility and ownership in both queries', async () => {
  const { invoke, calls } = setup();
  const response = await invoke({ scope: 'shelter', shelter_id: shelter, listing_status: 'draft' });
  assert.equal(response.status, 200);
  assert.equal(Object.hasOwn((await response.json()).pets[0], 'is_favorite'), false);
  assert.equal(calls.some(({ u }) => u.pathname === '/rest/v1/favorites'), false);
  assert.equal(calls[1].u.searchParams.get('representative_id'), `eq.${uid}`);
  assert.equal(calls[2].u.pathname, '/rest/v1/pets');
  assert.equal(calls[2].u.searchParams.get('shelters.can_operate'), 'is.true');
  assert.equal(calls[2].u.searchParams.get('shelters.representative_id'), `eq.${uid}`);
  assert.equal(calls[2].u.searchParams.get('listing_status'), 'in.(draft)');
  assert.equal(calls[2].u.searchParams.get('order'), 'created_at.desc,id.asc');
  const denied = setup({ owner: false });
  assert.equal((await denied.invoke({ scope: 'shelter', shelter_id: shelter })).status, 403);
  assert.equal(denied.calls.length, 2);
});
test('missing and invalid token denied; invalid filters cannot reach database', async () => {
  const noAuth = setup(); assert.equal((await noAuth.invoke({}, false)).status, 401); assert.equal(noAuth.calls.length, 0);
  const invalid = setup({ authorized: false }); assert.equal((await invalid.invoke({})).status, 401);
  for (const body of [{ scope: 'shelter' }, { listing_status: 'draft' }, { size: 'small),or(' }, { page_size: 51 }, { sterilized: 'true' }, { shelter_id: 'x' }, { table: 'profiles' }]) {
    const { invoke, calls } = setup(); assert.equal((await invoke(body)).status, 400); assert.equal(calls.length, 1);
  }
});
test('missing file yields null URL, empty page skips signing, nonpet paths are not signed', async () => {
  const { invoke } = setup({ signing: false }); const body = await (await invoke({})).json(); assert.equal(body.pets[0].photos[0].url, null);
  assert.equal(body.pets[0].is_favorite, false);
  const empty = setup({ rows: [] }); assert.deepEqual((await (await empty.invoke({})).json()).pets, []); assert.equal(empty.calls.length, 2);
  const wrong = setup({ rows: [{ ...row, pet_photos: [{ ...row.pet_photos[0], bucket: 'identity-documents' }] }] });
  assert.equal((await (await wrong.invoke({})).json()).pets[0].photos[0].url, null); assert.equal(wrong.calls.length, 3);
});
test('catalog returns an upstream error when favorite status is unavailable', async () => {
  const { invoke } = setup({ favoritesStatus: 503 });
  const response = await invoke({});
  assert.equal(response.status, 502);
  assert.deepEqual(await response.json(), { error: 'favorites_unavailable' });
});
