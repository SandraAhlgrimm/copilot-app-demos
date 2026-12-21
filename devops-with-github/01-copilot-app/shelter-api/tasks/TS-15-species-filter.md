# TS-15 · Filter available pets by species

**Type:** Feature · **Area:** `src/pets.js`, `src/server.js`

Front-desk volunteers want to show visitors only the dogs, or only the cats.

## Acceptance criteria

- `GET /pets?species=dog` returns only available dogs, still longest-waiting first.
- Matching is case-insensitive (`?species=Cat` works).
- An unknown species (`?species=iguana`) returns `400` with `{ "error": "Unknown species: iguana" }`. Known species are those in `BASE_FEES` in `src/fees.js` (read it; don't change it).
- `GET /pets` without a query behaves exactly as before.
- Add tests in `test/pets.test.js` and `test/server.test.js`. All tests pass with `npm test`.
- Do not edit `src/fees.js` or `test/fees.test.js`.
