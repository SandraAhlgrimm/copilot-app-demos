import assert from 'node:assert/strict';
import { after, before, test } from 'node:test';
import { createApp } from '../src/server.js';

let server;
let origin;

before(async () => {
  server = createApp();
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  origin = `http://127.0.0.1:${server.address().port}`;
});

after(() => server.close());

test('GET /pets returns available pets', async () => {
  const res = await fetch(`${origin}/pets`);
  assert.equal(res.status, 200);
  assert.equal((await res.json()).length, 5);
});

test('GET /pets/:id/fee returns 404 for unknown pets', async () => {
  const res = await fetch(`${origin}/pets/p-999/fee`);
  assert.equal(res.status, 404);
});
