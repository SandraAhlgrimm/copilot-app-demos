from contextlib import closing
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
from pathlib import Path
import sqlite3

from db import migrate
from game import game_state
from models import Player, Target, Throw, list_throws, record_throw


class Handler(BaseHTTPRequestHandler):
    def send_json(self, status, value):
        body = json.dumps(value).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path != "/api/game":
            return self.send_json(404, {"error": "Not found"})
        with closing(sqlite3.connect(self.server.database)) as connection:
            state = game_state(list_throws(connection))
        self.send_json(200, state)

    def do_POST(self):
        if self.path != "/api/throws":
            return self.send_json(404, {"error": "Not found"})
        try:
            length = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            return self.send_json(400, {"error": "Invalid Content-Length"})
        if not 0 < length <= 1024:
            return self.send_json(400, {"error": "Expected a JSON body of up to 1024 bytes"})
        try:
            payload = json.loads(self.rfile.read(length))
            throw = Throw(Player(payload["player"]), Target(payload["target"]))
        except (KeyError, TypeError, ValueError):
            return self.send_json(400, {"error": "Expected a valid player and target"})

        with closing(sqlite3.connect(self.server.database)) as connection, connection:
            connection.execute("BEGIN IMMEDIATE")
            throws = list_throws(connection)
            winner = game_state(throws).get("winner")
            if not winner:
                record_throw(connection, throw)
                state = game_state([*throws, throw])
        if winner:
            return self.send_json(409, {"error": "Game already has a winner"})
        self.send_json(201, state)


def create_server(database, port=4175):
    with closing(sqlite3.connect(database)) as connection:
        migrate(connection)
    server = ThreadingHTTPServer(("127.0.0.1", port), Handler)
    server.database = database
    return server


if __name__ == "__main__":
    with create_server(Path(__file__).with_name("ringtoss.sqlite3")) as server:
        print("Ring Toss API: http://127.0.0.1:4175/api/game", flush=True)
        server.serve_forever()
