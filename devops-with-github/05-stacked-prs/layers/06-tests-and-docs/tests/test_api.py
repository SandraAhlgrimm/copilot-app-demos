from concurrent.futures import ThreadPoolExecutor
import json
from threading import Thread
from urllib.error import HTTPError
from urllib.request import Request, urlopen

import pytest

from server import create_server


@pytest.fixture
def api(tmp_path):
    with create_server(tmp_path / "test.sqlite3", port=0) as server:
        worker = Thread(target=server.serve_forever)
        worker.start()
        try:
            yield f"http://127.0.0.1:{server.server_port}"
        finally:
            server.shutdown()
            worker.join()


def request(api, path, payload=None):
    data = None if payload is None else json.dumps(payload).encode()
    try:
        result = urlopen(Request(api + path, data=data, headers={"Content-Type": "application/json"}), timeout=3)
    except HTTPError as error:
        result = error
    with result:
        return result.status, json.load(result)


def test_validation_and_saved_game(api):
    assert request(api, "/api/game") == (200, {
        "throws": [], "scores": {"blue": 0, "orange": 0}, "winner": None,
    })
    assert request(api, "/api/throws", {"player": "blue", "target": "invalid"})[0] == 400
    assert request(api, "/api/throws", {"player": "orange", "target": "outer"})[0] == 201
    status, state = request(api, "/api/game")
    assert status == 200
    assert state["throws"] == [{"player": "orange", "target": "outer"}]
    assert state["scores"] == {"blue": 0, "orange": 2}


def test_concurrent_finishing_throws_only_record_one_winner(api):
    toss = {"player": "blue", "target": "center"}
    for _ in range(3):
        assert request(api, "/api/throws", toss)[0] == 201
    with ThreadPoolExecutor(max_workers=2) as pool:
        futures = [pool.submit(request, api, "/api/throws", toss) for _ in range(2)]
        assert sorted(future.result()[0] for future in futures) == [201, 409]
    _, state = request(api, "/api/game")
    assert state["winner"] == "blue"
    assert state["scores"]["blue"] == 26
    assert len(state["throws"]) == 4
