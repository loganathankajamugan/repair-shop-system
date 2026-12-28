from PySide6.QtWidgets import (
    QAbstractItemView, QLabel, QLineEdit, QTableWidget, QTableWidgetItem,
    QVBoxLayout, QWidget,QHeaderView, QPushButton, QHBoxLayout
)
from data.customers import list_customers, search_customers,get_customer
from ui.customer_dialog import CustomerDialog
class CustomersView(QWidget):
    def __init__(self):
        super().__init__()

        self.search_box = QLineEdit()
        self.search_box.setPlaceholderText("Search by name or phone...")
        self.search_box.textChanged.connect(self.load_customers)
        add_button = QPushButton("Add Customer")
        add_button.clicked.connect(self.open_add_dialog)

        self.table = QTableWidget()
        self.table.setColumnCount(5)
        self.table.setHorizontalHeaderLabels(["ID", "Name", "Phone", "Email", "Address"])
        self.table.setEditTriggers(QAbstractItemView.EditTrigger.NoEditTriggers)

        header = self.table.horizontalHeader()
        self.table.setColumnWidth(0, 60)    # ID
        self.table.setColumnWidth(1, 200)   # Name
        self.table.setColumnWidth(2, 140)   # Phone
        self.table.setColumnWidth(3, 240)   # Email
        header.setStretchLastSection(True)  # Address takes the remaining width
        
        self.table.verticalHeader().setVisible(False)
        self.table.setSelectionBehavior(QAbstractItemView.SelectionBehavior.SelectRows)
        self.table.setAlternatingRowColors(True)

        self.count_label = QLabel()

        top_row = QHBoxLayout()
        top_row.addWidget(self.search_box)
        top_row.addWidget(add_button)

        layout = QVBoxLayout()
        layout.addLayout(top_row) 
        layout.addWidget(self.search_box)
        layout.addWidget(self.table)
        layout.addWidget(self.count_label)
        self.setLayout(layout)

        self.load_customers()
        
        self.table.cellDoubleClicked.connect(self.open_edit_dialog)

    def open_edit_dialog(self, row, column):
        customer_id = int(self.table.item(row, 0).text())
        customer = get_customer(customer_id)
        if customer is None:
            return
        dialog = CustomerDialog(self, customer)
        if dialog.exec():
            self.load_customers()
    def load_customers(self):
        text = self.search_box.text().strip()
        customers = search_customers(text) if text else list_customers()

        self.table.setRowCount(len(customers))
        for row_number, customer in enumerate(customers):
            self.table.setItem(row_number, 0, QTableWidgetItem(str(customer["id"])))
            self.table.setItem(row_number, 1, QTableWidgetItem(customer["full_name"]))
            self.table.setItem(row_number, 2, QTableWidgetItem(customer["phone"] or ""))
            self.table.setItem(row_number, 3, QTableWidgetItem(customer["email"] or ""))
            self.table.setItem(row_number, 4, QTableWidgetItem(customer["address"] or ""))
        self.count_label.setText(f"{len(customers)} customers")

    def open_add_dialog(self):
        dialog = CustomerDialog(self)
        if dialog.exec():
            self.load_customers()