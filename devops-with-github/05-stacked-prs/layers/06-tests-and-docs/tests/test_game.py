import sqlite3
from contextlib import closing

import pytest

from db import migrate
from game import game_state
from models import Player, Target, Throw, list_throws, record_throw


def test_streak_is_per_player_and_resets_after_a_non_center():
    state = game_state([
        Throw(Player.BLUE, Target.CENTER), Throw(Player.ORANGE, Target.CENTER),
        Throw(Player.BLUE, Target.CENTER), Throw(Player.BLUE, Target.MISS),
        Throw(Player.BLUE, Target.CENTER),
    ])
    assert state["scores"] == {"blue": 17, "orange": 5}
    assert state["winner"] is None


def test_first_player_to_reach_or_exceed_21_wins():
    state = game_state([Throw(Player.ORANGE, Target.CENTER)] * 4)
    assert state["scores"] == {"blue": 0, "orange": 26}
    assert state["winner"] == "orange"


def test_migration_is_repeatable_and_database_checks_target_values():
    with closing(sqlite3.connect(":memory:")) as connection:
        migrate(connection)
        with connection:
            record_throw(connection, Throw(Player.BLUE, Target.OUTER))
        migrate(connection)
        assert list_throws(connection) == [Throw(Player.BLUE, Target.OUTER)]
        with pytest.raises(sqlite3.IntegrityError):
            connection.execute("INSERT INTO throws (player, target) VALUES ('blue', 'illegal')")
