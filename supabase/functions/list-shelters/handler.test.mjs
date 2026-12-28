import test from 'node:test';
import assert from 'node:assert/strict';
import { createHandler } from './handler.mjs';

const id = '00000000-0000-4000-8000-000000000001';
const first = `${id}/a.jpg`;
const second = `${id}/b.jpg`;

function setup(admin = false) {
  const calls = [];
  const handle = createHandler({ url: 'https://example.test', key: 'test', now: () => 0,
    fetcher: async (url, { headers, body }) => {
      assert.equal(headers.Authorization, 'Bearer test');
      const parsed = new URL(url);
      calls.push(parsed);
      const path = parsed.pathname;
      if (path === '/auth/v1/user') return Response.json({ id });
      if (path.endsWith('/current_account_access')) return Response.json({ is_admin: admin });
      if (path.endsWith('/list_approved_shelters') || path.endsWith('/shelters')) {
        return Response.json([{ id, name: 'QA Shelter', identity_verified: true }]);
      }
      if (path.endsWith('/shelter_photos')) return Response.json([
        { id: 'a', shelter_id: id, object_key: first, sort_order: 0 },
        { id: 'b', shelter_id: id, object_key: second, sort_order: 1 },
      ]);
      assert.equal(path, '/storage/v1/object/sign/shelter-photos');
      return Response.json(JSON.parse(body).paths.map(path => ({
        path, signedURL: `/object/sign/shelter-photos/${path}?token=test`,
      })));
    },
  });
  return { calls, invoke: body => handle(new Request('https://example.test', {
    method: 'POST', headers: { Authorization: 'Bearer test' }, body: JSON.stringify(body),
  })) };
}

test('catalog signs a cover and detail signs the ordered gallery', async () => {
  const { invoke, calls } = setup();
  const list = await (await invoke({})).json();
  assert.equal(list.shelters[0].photos.length, 1);
  assert.equal(list.shelters[0].identity_verified, true);
  assert.match(list.shelters[0].photos[0].url, /a\.jpg/);
  assert.equal(calls[1].pathname, '/rest/v1/rpc/list_approved_shelters');
  const detail = await (await invoke({ shelter_id: id })).json();
  assert.deepEqual(detail.shelters[0].photos.map(p => p.sort_order), [0, 1]);
});

test('admin scope is denied before reading registrations or photos', async () => {
  const { invoke, calls } = setup();
  assert.equal((await invoke({ scope: 'current' })).status, 403);
  assert.equal(calls.length, 2);
});

test('past is filtered for admins and own is restricted to the caller', async () => {
  const { invoke, calls } = setup(true);
  assert.equal((await invoke({ scope: 'past' })).status, 200);
  assert.equal(calls[2].searchParams.get('shelter_identity_review_status'), 'in.(approved,rejected)');
  const own = setup();
  assert.equal((await own.invoke({ scope: 'own' })).status, 200);
  assert.equal(own.calls[1].searchParams.get('representative_id'), `eq.${id}`);
});

test('current includes approved shelters with a pending identity review', async () => {
  const { invoke, calls } = setup(true);
  assert.equal((await invoke({ scope: 'current' })).status, 200);
  assert.equal(
    calls[2].searchParams.get('shelter_identity_review_status'),
    'eq.pending',
  );
});
