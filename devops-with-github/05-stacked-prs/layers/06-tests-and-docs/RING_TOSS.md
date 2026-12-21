# Play Ring Toss

Requires Python 3.11+ and Node.js 22.12+ (or a newer supported LTS).

1. Start the API: `python server.py`.
2. In another terminal, enter `frontend`, run `npm ci`, then run `npm run dev`.
3. Open `http://127.0.0.1:5175`. Choose a player, then record a throw. The game saves locally in `ringtoss.sqlite3`. To restart from an empty game, stop the API and delete only that file in your demo checkout.

Miss = 0, outer ring = 2, center ring = 5. From a player's second consecutive
center onward, each center adds a two-point bonus. An intervening throw by the
other player does not break the streak. The first player to reach at least 21
wins. For a fast rehearsal, score four consecutive centers for Blue: **5 → 12 →
19 → 26**. The app disables throws when a winner is announced; the API rejects
any subsequent throw with `409`.

`GET /api/game` returns the ordered throws, scores and winner. `POST /api/throws`
accepts JSON with `player` (`blue` or `orange`) and `target` (`miss`, `outer`, or
`center`) and returns the new state. Invalid values return `400`.

Backend checks: `python -m pip install -r requirements-dev.txt`, then
`python -m pytest -q`. Frontend build: `npm run build` in `frontend`.
