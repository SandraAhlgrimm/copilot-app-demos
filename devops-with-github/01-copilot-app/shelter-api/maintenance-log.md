# Tailspin Shelter API · Maintenance records

Fictional, benign upkeep notes for the slide 38 demo. Not security findings.

## MR-7 · Node.js engine range is too loose

- **Logged:** 2026-12-02 by the volunteer dev team
- **Where:** `package.json` (`"engines": { "node": ">=22" }`)
- **Observation:** The range accepts any future major version. The team only tests on Node.js 22 and 24 (current LTS lines).
- **Suggested follow-up:** Narrow the range to the tested LTS lines and say which versions are supported in a short note.

## MR-9 · Pet data has no shape check on startup

- **Logged:** 2026-12-09 by the front desk
- **Where:** `data/pets.json`, `src/pets.js`
- **Observation:** A typo in `status` (`"avialable"`) made a dog vanish from `GET /pets` for a day. Nothing warned anyone.
- **Suggested follow-up:** Validate each record when it's loaded (required fields, known `species` and `status` values) and fail with a clear message naming the record `id`.

## MR-11 · Shift rota spreadsheet moved

- **Logged:** 2026-12-12 by the volunteer coordinator
- **Observation:** Housekeeping only; no code involved. Already done.
- **Status:** Closed.
