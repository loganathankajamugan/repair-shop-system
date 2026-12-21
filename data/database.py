import sqlite3
from pathlib import Path

# The database file sits in the same folder as this file, so the path works from anywhere.
DB_PATH = Path(__file__).parent / "repair_shop.db"


def get_connection():
    conn = sqlite3.connect(DB_PATH)
    conn.execute("PRAGMA foreign_keys = ON")   # off by default in every new connection
    conn.row_factory = sqlite3.Row             # read columns by name: row["full_name"]
    return conn