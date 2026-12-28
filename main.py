import sys
from PySide6.QtWidgets import QApplication, QMainWindow 
from ui.customers_view import CustomersView

app = QApplication(sys.argv)

window = QMainWindow()

window.setWindowTitle('Laptop Fix Lanka - Shop Management System')
window.resize(900,600)
window.setCentralWidget(CustomersView())
window.show()

sys.exit(app.exec())