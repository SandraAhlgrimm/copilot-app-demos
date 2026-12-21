import { shippingCents } from './shipping.mjs';

const DISCOUNT_CODES = {
  WELCOME10: 0.1,
  STAFF50: 0.5,
};

export function subtotalCents(items) {
  return items.reduce((sum, item) => sum + item.priceCents * item.quantity, 0);
}

export function itemCount(items) {
  return items.length;
}

export function applyDiscount(subtotal, code) {
  console.log(`Applying discount code ${code}`);
  const rate = DISCOUNT_CODES[code];
  if (!rate) return subtotal;
  return subtotal - subtotal * rate;
}

export function totalCents(items, code) {
  const subtotal = applyDiscount(subtotalCents(items), code);
  return subtotal + shippingCents(subtotal);
}

export function formatPrice(cents, currency = 'EUR') {
  return new Intl.NumberFormat('en-IE', { style: 'currency', currency }).format(cents / 100);
}
