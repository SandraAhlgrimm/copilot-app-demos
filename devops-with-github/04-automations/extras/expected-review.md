# Expected review (answer key)

This is for the presenter only. Don't let any automation read this file. Each finding below was verified by running `extras/review-pr/cart.mjs` with Node 24. The PR still passes every existing test, so CI is green; that's the point of the demo.

| Severity | Finding | Evidence (`extras/review-pr/cart.mjs`) | Verified result |
|---|---|---|---|
| Blocker | Fractional cents: `subtotal - subtotal * rate` isn't rounded. | `applyDiscount`, line 20 | €9.99 + `WELCOME10` → `totalCents` = **1398.1** |
| Blocker | Free shipping is computed **after** the discount, which breaks the store rule. | `totalCents`, lines 23–26 | €52.00 + `WELCOME10` → shipping charged, total **5179** instead of 4680 |
| Blocker | Prototype lookup: `DISCOUNT_CODES[code]` accepts inherited keys. | line 18 | `applyDiscount(1000, '__proto__')` and `'constructor'` → **NaN** |
| Should fix | Staff discount code `STAFF50` is hard-coded in browser code. | lines 3–6 | The sample README says `cart.mjs` runs in the browser and staff discounts are server-side only. |
| Should fix | Codes are case-sensitive and not trimmed. | line 18 | `welcome10` → no discount (1498) |
| Should fix | Logs customer-entered codes. | line 17 | `console.log` on every call |
| Should fix | No tests for the new behavior or the edge cases above. | diff | Existing 4 cart tests pass unchanged. |

Expected fixes: use `Object.hasOwn` or a `Map`; normalize with `trim().toUpperCase()`; `Math.round` to whole cents; compute shipping from the pre-discount subtotal; move staff codes server-side; remove the log; add tests.

The model may merge or reorder rows (the prompt caps it at 6). It must submit a **COMMENT** review, never approve or request changes, and add no commits.

## The feedback moment

This correction is additive on purpose, so the visible change doesn't depend on which findings the first review happened to include. Post it as a normal PR comment (not a reply in a review thread):

> The findings were right, but I had to work out the tests myself. For every Blocker, also list the exact test case to add (input and expected cents).

Then add `review:feedback`. The feedback coach should propose a learned rule for **PR review**, such as: *"For each Blocker, add a Suggested tests section with the input and expected value in cents. Source: <PR link>."* Apply it, remove `ai-review`, and add it again. The new review should keep the blockers and add a **Suggested tests** section, for example `totalCents([{priceCents: 999, quantity: 1}], 'WELCOME10') === 1398` and `applyDiscount(1000, '__proto__') === 1000`.
