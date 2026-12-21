from dataclasses import asdict

from models import Player, Target, Throw


POINTS = {Target.MISS: 0, Target.OUTER: 2, Target.CENTER: 5}
STREAK_BONUS = 2
WINNING_SCORE = 21


def game_state(throws: list[Throw]) -> dict:
    scores = dict.fromkeys(Player, 0)
    streaks = dict.fromkeys(Player, 0)
    winner = None
    for throw in throws:
        player, target = throw.player, throw.target
        streaks[player] = streaks[player] + 1 if target == Target.CENTER else 0
        bonus = STREAK_BONUS if streaks[player] >= 2 else 0
        scores[player] += POINTS[target] + bonus
        if scores[player] >= WINNING_SCORE:
            winner = player
            break
    return {"throws": [asdict(throw) for throw in throws], "scores": scores, "winner": winner}
