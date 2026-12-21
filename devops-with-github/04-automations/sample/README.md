# Mugshot Store checkout (demo code)

A tiny checkout module for the slide 55 demos. The seeded issues, the review PR, and the Repo audit PRs all point at these files.

| File | What it does |
|---|---|
| `shipping.mjs` | Flat €4.99 shipping; free at or above €50.00 (5000 cents). |
| `cart.mjs` | Subtotal, header-badge item count, total with shipping, euro formatting. |
| `*.test.mjs` | `node --test` (Node 24). |
| `shipping-policy.yml` | Workflow template. In the sandbox it goes to `.github/workflows/`. It is not active in this repository. |

## Store rules the automations rely on

- Prices are whole cents (integers) everywhere. Never use floating-point euros for money.
- `cart.mjs` and `shipping.mjs` run in the customer's browser. Staff discounts are applied server-side only.
- Free shipping uses the subtotal **before** discounts.
- The header badge shows the total number of units in the cart, so 3 mugs and 1 shirt is 4.
- Discount codes are not supported yet.
