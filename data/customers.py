from data.database import get_connection


def _clean_customer_input(full_name, phone):
    """Strip spaces and check the required fields. Returns (full_name, phone)."""
    full_name = (full_name or "").strip()
    phone = (phone or "").strip()
    if not full_name:
        raise ValueError("Name is required for accepting your repair work")
    if not phone:
        raise ValueError("Phone number is required for contacting you")
    return full_name, phone


def add_customer(full_name, phone, email=None, address=None):
    """Save a new customer and return the new id."""
    full_name, phone = _clean_customer_input(full_name, phone)
    email = (email or "").strip() or None        # an empty box is saved as NULL, not as empty text
    address = (address or "").strip() or None
    conn = get_connection()
    try:
        cursor = conn.execute(
            "INSERT INTO customers (full_name, phone, email, address) VALUES (?, ?, ?, ?)",
            (full_name, phone, email, address),
        )
        conn.commit()
        return cursor.lastrowid
    finally:
        conn.close()


def list_customers():
    """All customers, ordered by name."""
    conn = get_connection()
    try:
        return conn.execute("SELECT * FROM customers ORDER BY full_name").fetchall()
    finally:
        conn.close()


def get_customer(customer_id):
    """One customer as a row, or None if there is no such customer."""
    conn = get_connection()
    try:
        return conn.execute(
            "SELECT * FROM customers WHERE id = ?", (customer_id,)
        ).fetchone()
    finally:
        conn.close()


def search_customers(text):
    """Customers whose name or phone contains the text."""
    conn = get_connection()
    try:
        return conn.execute(
            "SELECT * FROM customers WHERE full_name LIKE ? OR phone LIKE ? ORDER BY full_name",
            (f"%{text}%", f"%{text}%"),
        ).fetchall()
    finally:
        conn.close()


def update_customer(customer_id, full_name, phone, email=None, address=None):
    """Change a customer. Returns True if a row was changed, False if the id does not exist."""
    full_name, phone = _clean_customer_input(full_name, phone)
    email = (email or "").strip() or None
    address = (address or "").strip() or None
    conn = get_connection()
    try:
        cursor = conn.execute(
            "UPDATE customers SET full_name = ?, phone = ?, email = ?, address = ? WHERE id = ?",
            (full_name, phone, email, address, customer_id),
        )
        conn.commit()
        return cursor.rowcount == 1
    finally:
        conn.close()