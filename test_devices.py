from data.database import get_connection
from data.devices import add_device, get_device, list_devices_for_customer, update_device

print("--- 1. Save a device for customer 1 and read it back ---")
new_id = add_device(1, "Laptop", "Test Brand", "Test Model", "SN-TEST-001")
device = get_device(new_id)
print("owner:", device["owner_name"], "| device:", device["brand"], device["model"])

print("--- 2. A device for customer 9999 ---")
try:
    add_device(9999, "Laptop", "Test Brand", "Test Model")
    print("PROBLEM: it was saved")
except ValueError as error:
    print("rejected:", error)

print("--- 3. A device with an empty brand ---")
try:
    add_device(1, "Laptop", "   ", "Test Model")
    print("PROBLEM: it was saved")
except ValueError as error:
    print("rejected:", error)

print("--- 4. Lists of devices ---")
print("customer 1:", [d["model"] for d in list_devices_for_customer(1)])
print("customer 5:", list_devices_for_customer(5))

print("--- 5. Update the test device, then clean up ---")
print("update:", update_device(new_id, "Mobile", "Test Brand 2", "Test Model 2"))
print("after update:", get_device(new_id)["brand"])
print("update missing device:", update_device(9999, "Laptop", "X", "Y"))

conn = get_connection()
try:
    conn.execute("DELETE FROM devices WHERE id = ?", (new_id,))
    conn.commit()
finally:
    conn.close()
print("test device removed")