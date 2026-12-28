# Repair Shop Management System

A desktop app for laptop, mobile and electronics repair shops, built with Python, PySide6 and SQLite.

![Customer list](docs/screenshots/customers.png)
![Edit customer](docs/screenshots/edit-form.png)
![Edit customer](docs/screenshots/add-customer.png)

## Features
- Customer list with search
- Add and edit customers
- 15-table SQLite database designed from an ER diagram, with rules enforced by the database
- Input checks with clear error messages

## Planned
- Devices, repair job tracking, parts inventory, warranties, printable job sheets and invoices

## Run it
```
git clone https://github.com/loganathankajamugan/repair-shop-system.git
cd repair-shop-system
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
python -m data.setup_db
python main.py
```

## Database design
![ER diagram](docs/er-diagram.png)

This is a learning project. All sample data is made up.
