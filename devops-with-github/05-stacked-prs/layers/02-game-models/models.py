from dataclasses import dataclass
from enum import StrEnum
import sqlite3


class Player(StrEnum):
    BLUE = "blue"
    ORANGE = "orange"


class Target(StrEnum):
    MISS = "miss"
    OUTER = "outer"
    CENTER = "center"


@dataclass(frozen=True)
class Throw:
    player: Player
    target: Target


def list_throws(connection: sqlite3.Connection) -> list[Throw]:
    rows = connection.execute("SELECT player, target FROM throws ORDER BY id")
    return [Throw(Player(player), Target(target)) for player, target in rows]


def record_throw(connection: sqlite3.Connection, throw: Throw) -> None:
    connection.execute(
        "INSERT INTO throws (player, target) VALUES (?, ?)", (throw.player, throw.target)
    )
