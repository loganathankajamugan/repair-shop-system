import sqlite3

from data.database import get_connection


def _clean_device_input(device_type, brand, model):
    """Strip spaces and check the required fields. Returns (device_type, brand, model)."""
    device_type = (device_type or "").strip()
    brand = (brand or "").strip()
    model = (model or "").strip()
    if not device_type:
        raise ValueError("Device type is required for accepting your repair work")
    if not brand:
        raise ValueError("Device brand is required for accepting your repair work")
    if not model:
        raise ValueError("Device model is required for accepting your repair work")
    return device_type, brand, model


def add_device(customer_id, device_type, brand, model, serial_number=None):
    """Save a new device and return the new id."""
    device_type, brand, model = _clean_device_input(device_type, brand, model)
    serial_number = (serial_number or "").strip() or None   # an empty serial becomes NULL
    conn = get_connection()
    try:
        cursor = conn.execute(
            "INSERT INTO devices (customer_id, device_type, brand, model, serial_number) "
            "VALUES (?, ?, ?, ?, ?)",
            (customer_id, device_type, brand, model, serial_number),
        )
        conn.commit()
        return cursor.lastrowid
    except sqlite3.IntegrityError:
        raise ValueError("That customer does not exist")
    finally:
        conn.close()


def get_device(device_id):
    """One device, with its owner's name as owner_name, or None if there is no such device."""
    conn = get_connection()
    try:
        return conn.execute(
            "SELECT devices.*, customers.full_name AS owner_name "
            "FROM devices JOIN customers ON customers.id = devices.customer_id "
            "WHERE devices.id = ?",
            (device_id,),
        ).fetchone()
    finally:
        conn.close()


def list_devices_for_customer(customer_id):
    """All devices of one customer (an empty list if there are none)."""
    conn = get_connection()
    try:
        return conn.execute(
            "SELECT * FROM devices WHERE customer_id = ? ORDER BY id",
            (customer_id,),
        ).fetchall()
    finally:
        conn.close()


def update_device(device_id, device_type, brand, model, serial_number=None):
    """Change a device. Returns True if a row was changed, False if the id does not exist."""
    device_type, brand, model = _clean_device_input(device_type, brand, model)
    serial_number = (serial_number or "").strip() or None
    conn = get_connection()
    try:
        cursor = conn.execute(
            "UPDATE devices SET device_type = ?, brand = ?, model = ?, serial_number = ? WHERE id = ?",
            (device_type, brand, model, serial_number, device_id),
        )
        conn.commit()
        return cursor.rowcount == 1
    finally:
        conn.close()