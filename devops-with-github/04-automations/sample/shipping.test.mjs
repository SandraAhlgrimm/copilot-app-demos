import assert from 'node:assert/strict';
import { test } from 'node:test';
import { shippingCents } from './shipping.mjs';

test('charges shipping below the cutoff', () => {
  assert.equal(shippingCents(4999), 499);
});

test('waives shipping at the advertised cutoff', () => {
  assert.equal(shippingCents(5000), 0);
});

test('waives shipping above the cutoff', () => {
  assert.equal(shippingCents(5001), 0);
});
