from data.database import get_connection
from data.customers import (
    add_customer, get_customer, list_customers, search_customers, update_customer,
)


def show(row):
    print(f"{row['id']}: {row['full_name']} - {row['phone']} | {row['email']} | {row['address']}")


print("--- list_customers ---")
for customer in list_customers():
    show(customer)

print("--- get_customer ---")
show(get_customer(1))
print("missing customer:", get_customer(9999))

print("--- search_customers ---")
print("search 'nim':", [c["full_name"] for c in search_customers("nim")])
print("search '077100':", len(search_customers("077100")))

print("--- add, update, validate ---")
new_id = add_customer("Mail Test", "0770000055", "mail@example.com", "Colombo")
show(get_customer(new_id))

print("update:", update_customer(new_id, "Mail Test 2", "0770000056", "new@example.com", "Kandy"))
show(get_customer(new_id))
print("update missing customer:", update_customer(9999, "X", "0770000000"))

try:
    update_customer(new_id, "", "0770000000")
except ValueError as error:
    print("rejected:", error)

# clean up: remove the test customer so the database stays as it was
conn = get_connection()
try:
    conn.execute("DELETE FROM customers WHERE id = ?", (new_id,))
    conn.commit()
finally:
    conn.close()
print("test customer removed")