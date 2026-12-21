from data.database import get_connection

conn = get_connection()
try:
    conn.execute(
        "INSERT INTO devices (customer_id, device_type, brand, model) VALUES (?, ?, ?, ?)",
        (999, "Laptop", "Test", "Test"),
    )
    print("accepted, no error")
except Exception as error:
    print("rejected:", error)
conn.close()