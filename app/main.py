"""AETHER desktop application entry point."""

import sys

from PySide6.QtCore import Qt
from PySide6.QtWidgets import QApplication, QLabel, QVBoxLayout, QWidget


class AetherWindow(QWidget):
    def __init__(self) -> None:
        super().__init__()
        self.setWindowTitle("AETHER")
        self.setWindowFlags(Qt.WindowType.Window | Qt.WindowType.WindowStaysOnTopHint)
        self.setMinimumSize(340, 180)

        title = QLabel("AETHER")
        title.setObjectName("title")
        subtitle = QLabel("Your assistant is taking shape.")
        subtitle.setAlignment(Qt.AlignmentFlag.AlignCenter)
        status = QLabel("Voice and AI features are not connected yet.")
        status.setAlignment(Qt.AlignmentFlag.AlignCenter)
        status.setWordWrap(True)

        layout = QVBoxLayout(self)
        layout.addStretch()
        layout.addWidget(title)
        layout.addWidget(subtitle)
        layout.addWidget(status)
        layout.addStretch()

        self.setStyleSheet(
            "QWidget { background: #101521; color: #e8edf7; }"
            "QLabel#title { color: #8bb8ff; font-size: 24px; font-weight: 700; }"
        )


def main() -> int:
    app = QApplication(sys.argv)
    window = AetherWindow()
    window.show()
    return app.exec()


if __name__ == "__main__":
    raise SystemExit(main())
