import test from 'node:test';
import assert from 'node:assert/strict';
import { createHandler } from './handler.mjs';

const user = '00000000-0000-4000-8000-000000000001';
const pet = '00000000-0000-4000-8000-000000000002';
const shelter = '00000000-0000-4000-8000-000000000003';
const requestId = '00000000-0000-4000-8000-000000000004';
const path = `${pet}/cover.jpg`;

function setup({ owner = true, petVisible = true } = {}) {
  const calls = [];
  const handle = createHandler({ url: 'https://dev.example', key: 'public', now: () => 0,
    fetcher: async (url, options) => {
      const u = new URL(url);
      calls.push(u);
      assert.equal(options.headers.Authorization, 'Bearer test');
      if (u.pathname === '/auth/v1/user') return Response.json({ id: user });
      if (u.pathname === '/rest/v1/shelters') return Response.json(owner ? [{ id: shelter }] : []);
      if (u.pathname === '/rest/v1/adoption_requests' || u.pathname === '/rest/v1/rpc/shelter_adoption_requests') {
        return Response.json([{ id: requestId, request_id: requestId, pet_id: pet, status: 'pending' }]);
      }
      if (u.pathname === '/rest/v1/pets') return Response.json(petVisible ? [{
        id: pet, name: 'Brownie', pet_photos: [{ provider: 'supabase', bucket: 'pet-photos', object_key: path }],
      }] : []);
      if (u.pathname === '/storage/v1/object/sign/pet-photos') return Response.json([
        { path, signedURL: `/object/sign/pet-photos/${path}?token=fixture` },
      ]);
      throw new Error('Unexpected request');
    },
  });
  return { calls, invoke: body => handle(new Request('https://function.test', {
    method: 'POST', headers: { Authorization: 'Bearer test' }, body: JSON.stringify(body),
  })) };
}

test('adopter requests include signed pet covers and account filter', async () => {
  const { invoke, calls } = setup();
  const data = await (await invoke({ scope: 'adopter', statuses: ['pending'] })).json();
  assert.equal(data.requests[0].pet.name, 'Brownie');
  assert.match(data.requests[0].pet.cover_photo.url, /cover.jpg/);
  assert.equal(calls[1].searchParams.get('applicant_id'), `eq.${user}`);
  assert.equal(calls[1].searchParams.get('status'), 'in.(pending)');
});

test('shelter scope validates ownership and supports detail', async () => {
  const denied = setup({ owner: false });
  assert.equal((await denied.invoke({ scope: 'shelter', shelter_id: shelter })).status, 403);
  const { invoke, calls } = setup();
  assert.equal((await invoke({ scope: 'shelter', shelter_id: shelter, request_id: requestId })).status, 200);
  assert.equal(calls[2].searchParams.get('request_id'), `eq.${requestId}`);
});

test('handles missing pet and rejects invalid filters', async () => {
  const { invoke } = setup({ petVisible: false });
  assert.equal((await (await invoke({ scope: 'adopter' })).json()).requests[0].pet, null);
  assert.equal((await invoke({ scope: 'adopter', statuses: ['pending),or('] })).status, 400);
});
