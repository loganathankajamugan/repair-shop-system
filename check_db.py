from data.database import get_connection

conn = get_connection()
print(conn.execute("PRAGMA foreign_keys").fetchone())
rows = conn.execute("SELECT id, full_name, phone FROM customers").fetchall()
for customer in rows:
    print(f"{customer[0]}: {customer[1]} - {customer[2]}")
conn.close()