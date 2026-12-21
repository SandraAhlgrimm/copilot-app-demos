from pathlib import Path
import sqlite3


MIGRATION = Path(__file__).with_name("migrations") / "001_create_throws.sql"


def migrate(connection: sqlite3.Connection) -> None:
    connection.execute("BEGIN IMMEDIATE")
    try:
        version = connection.execute("PRAGMA user_version").fetchone()[0]
        if version == 0:
            connection.execute(MIGRATION.read_text(encoding="utf-8"))
            connection.execute("PRAGMA user_version = 1")
        elif version != 1:
            raise RuntimeError(f"Unsupported database schema version: {version}")
        connection.commit()
    except BaseException:
        connection.rollback()
        raise
