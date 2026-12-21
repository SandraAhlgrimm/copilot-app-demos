import assert from 'node:assert/strict';
import { test } from 'node:test';
import { formatPrice, subtotalCents, totalCents } from './cart.mjs';

const mug = { sku: 'MUG-01', priceCents: 1200, quantity: 3 };
const shirt = { sku: 'TEE-02', priceCents: 2500, quantity: 1 };

test('sums line totals', () => {
  assert.equal(subtotalCents([mug, shirt]), 6100);
});

test('adds shipping to small carts', () => {
  assert.equal(totalCents([{ ...mug, quantity: 1 }]), 1699);
});

test('ships large carts free', () => {
  assert.equal(totalCents([mug, shirt]), 6100);
});

test('formats euros', () => {
  assert.equal(formatPrice(6100), '€61.00');
});
