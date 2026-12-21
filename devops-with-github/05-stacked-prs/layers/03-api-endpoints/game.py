from dataclasses import asdict
from models import Throw


def game_state(throws: list[Throw]) -> dict:
    return {"throws": [asdict(throw) for throw in throws]}
