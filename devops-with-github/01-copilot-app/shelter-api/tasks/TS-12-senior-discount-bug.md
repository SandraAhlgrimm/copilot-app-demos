# TS-12 · Senior discount applied before a pet's birthday

**Type:** Bug · **Area:** `src/fees.js`

Adopters were charged half price for Juniper (`p-102`, cat, born 2018-12-30) on 2026-12-21. She is still 7 on that date, so the fee should be the full $90.

`ageInYears` only subtracts calendar years, so every pet "ages" on 1 January instead of on its birthday.

## Acceptance criteria

- Age is counted in completed years: a pet turns 8 on its eighth birthday, not before.
- `adoptionFee({ species: 'cat', born: '2018-12-30' }, '2026-12-21')` returns `90`.
- `adoptionFee({ species: 'cat', born: '2018-12-30' }, '2026-12-30')` returns `45`.
- Leap-day birthdays (`2016-02-29`) turn a year older on 1 March in non-leap years.
- Add regression tests in `test/fees.test.js`. All tests pass with `npm test`.
- Change only `src/fees.js` and `test/fees.test.js`.
