import { shippingCents } from './shipping.mjs';

export function subtotalCents(items) {
  return items.reduce((sum, item) => sum + item.priceCents * item.quantity, 0);
}

export function itemCount(items) {
  return items.length;
}

export function totalCents(items) {
  const subtotal = subtotalCents(items);
  return subtotal + shippingCents(subtotal);
}

export function formatPrice(cents, currency = 'EUR') {
  return new Intl.NumberFormat('en-IE', { style: 'currency', currency }).format(cents / 100);
}
