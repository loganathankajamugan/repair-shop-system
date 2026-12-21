import sys
from PySide6.QtWidgets import QApplication, QMainWindow  

app = QApplication(sys.argv)

window = QMainWindow()

window.setWindowTitle('Laptop Fix Lanka - Shop Management System')
window.resize(900,600)
window.show()

sys.exit(app.exec())