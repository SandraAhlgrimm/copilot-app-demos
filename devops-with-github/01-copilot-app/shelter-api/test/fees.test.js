import assert from 'node:assert/strict';
import { test } from 'node:test';
import { adoptionFee } from '../src/fees.js';

test('charges the base fee for a young pet', () => {
  assert.equal(adoptionFee({ species: 'dog', born: '2023-04-12' }, '2026-12-21'), 150);
});

test('halves the fee for a pet that is clearly a senior', () => {
  assert.equal(adoptionFee({ species: 'dog', born: '2017-06-03' }, '2026-12-21'), 75);
});

test('rejects unknown species', () => {
  assert.throws(() => adoptionFee({ species: 'iguana', born: '2020-01-01' }, '2026-12-21'), /iguana/);
});
