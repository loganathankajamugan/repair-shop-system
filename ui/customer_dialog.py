from PySide6.QtWidgets import (
    QDialog, QFormLayout, QHBoxLayout, QLineEdit, QMessageBox, QPushButton, QVBoxLayout,
)
from data.customers import add_customer,update_customer


class CustomerDialog(QDialog):
    def __init__(self, parent=None, customer=None):
        super().__init__(parent)
        self.customer = customer
        self.setWindowTitle("Edit customer" if customer else "Add customer")

        self.name_input = QLineEdit()
        self.phone_input = QLineEdit()
        self.email_input = QLineEdit()
        self.address_input = QLineEdit()
              
        form = QFormLayout()
        form.addRow("Name *", self.name_input)
        form.addRow("Phone *", self.phone_input)
        form.addRow("Email", self.email_input)
        form.addRow("Address", self.address_input)

        save_button = QPushButton("Save")
        cancel_button = QPushButton("Cancel")
        save_button.clicked.connect(self.save)
        cancel_button.clicked.connect(self.reject)

        buttons = QHBoxLayout()
        buttons.addStretch()
        buttons.addWidget(cancel_button)
        buttons.addWidget(save_button)

        layout = QVBoxLayout()
        layout.addLayout(form)
        layout.addLayout(buttons)
        self.setLayout(layout)

        if customer:
            self.name_input.setText(customer["full_name"])
            self.phone_input.setText(customer["phone"])
            self.email_input.setText(customer["email"] or "")
            self.address_input.setText(customer["address"] or "")
    def save(self):
        name = self.name_input.text()
        phone = self.phone_input.text()
        email = self.email_input.text()
        address = self.address_input.text()
        try:
            if self.customer:
                if not update_customer(self.customer["id"], name, phone, email, address):
                    QMessageBox.warning(self, "Cannot save", "This customer no longer exists")
                    return
            else:
                add_customer(name, phone, email, address)
        except ValueError as error:
            QMessageBox.warning(self, "Cannot save", str(error))
            return
        self.accept()