# AI Linux Operator Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use compose:subagent (recommended) or compose:execute to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a Python GUI application that lets AI operate Linux servers via SSH through natural language commands.

**Architecture:** PySide6 GUI with QThread workers for SSH and OpenAI API calls. Signal/slot mechanism for thread-safe communication. Modular design with separate components for GUI, SSH, AI, and command execution.

**Tech Stack:** Python 3.10+, PySide6, paramiko, openai

## Global Constraints

- Python 3.10+ required
- PySide6 for GUI (Qt6)
- paramiko for SSH
- openai SDK for AI integration
- All network operations must use QThread
- Signal/slot for thread-safe UI updates

---

## File Structure

```
ai-linux-operator/
├── main.py                      # Entry point
├── requirements.txt             # Dependencies
├── src/
│   ├── __init__.py
│   ├── app.py                   # QApplication setup
│   ├── gui/
│   │   ├── __init__.py
│   │   ├── main_window.py       # Main window
│   │   ├── chat_widget.py       # Chat interface
│   │   ├── terminal_input.py    # Terminal input box
│   │   ├── connection_panel.py  # Connection panel
│   │   └── settings_dialog.py   # Settings dialog
│   ├── core/
│   │   ├── __init__.py
│   │   ├── ssh_worker.py        # SSH worker thread
│   │   ├── ai_worker.py         # AI worker thread
│   │   └── command_executor.py  # Command executor
│   └── utils/
│       ├── __init__.py
│       └── config.py            # Configuration
└── tests/
    ├── __init__.py
    ├── test_ssh_worker.py
    ├── test_ai_worker.py
    └── test_command_executor.py
```

---

### Task 1: Project Setup

**Covers:** (S2 - Tech Stack)

**Files:**
- Create: `requirements.txt`
- Create: `main.py`
- Create: `src/__init__.py`
- Create: `src/gui/__init__.py`
- Create: `src/core/__init__.py`
- Create: `src/utils/__init__.py`
- Create: `tests/__init__.py`

- [ ] **Step 1: Create requirements.txt**

```txt
PySide6>=6.5.0
paramiko>=3.0.0
openai>=1.0.0
```

- [ ] **Step 2: Create main.py entry point**

```python
#!/usr/bin/env python3
"""AI Linux Operator - Main entry point."""

import sys
from src.app import run

if __name__ == "__main__":
    sys.exit(run())
```

- [ ] **Step 3: Create __init__.py files**

Create empty `__init__.py` in:
- `src/`
- `src/gui/`
- `src/core/`
- `src/utils/`
- `tests/`

- [ ] **Step 4: Verify project structure**

Run: `ls -la` and verify all directories and files exist.

- [ ] **Step 5: Commit**

```bash
git init
git add .
git commit -m "feat: initialize project structure"
```

---

### Task 2: Configuration Management

**Covers:** [S4 - SettingsDialog]

**Files:**
- Create: `src/utils/config.py`
- Create: `tests/test_config.py`

**Interfaces:**
- Produces: `AppConfig` class with methods `load()`, `save()`, `get_api_key()`, `set_api_key()`, etc.

- [ ] **Step 1: Write the failing test**

```python
# tests/test_config.py
import pytest
from src.utils.config import AppConfig

def test_config_load_default():
    config = AppConfig()
    assert config.get_api_key() == ""
    assert config.get_model() == "gpt-4"

def test_config_set_api_key():
    config = AppConfig()
    config.set_api_key("test-key")
    assert config.get_api_key() == "test-key"

def test_config_set_model():
    config = AppConfig()
    config.set_model("gpt-3.5-turbo")
    assert config.get_model() == "gpt-3.5-turbo"
```

- [ ] **Step 2: Run test to verify it fails**

Run: `pytest tests/test_config.py -v`
Expected: FAIL with "ModuleNotFoundError: No module named 'src.utils.config'"

- [ ] **Step 3: Write minimal implementation**

```python
# src/utils/config.py
"""Configuration management."""

import json
from pathlib import Path

CONFIG_DIR = Path.home() / ".ai-linux-operator"
CONFIG_FILE = CONFIG_DIR / "config.json"

DEFAULT_CONFIG = {
    "api_key": "",
    "model": "gpt-4",
    "temperature": 0.7,
    "max_tokens": 1000,
    "ssh_host": "",
    "ssh_port": 22,
    "ssh_username": "",
}

class AppConfig:
    def __init__(self):
        self._config = DEFAULT_CONFIG.copy()
        self.load()

    def load(self):
        if CONFIG_FILE.exists():
            with open(CONFIG_FILE, "r") as f:
                saved = json.load(f)
                self._config.update(saved)

    def save(self):
        CONFIG_DIR.mkdir(parents=True, exist_ok=True)
        with open(CONFIG_FILE, "w") as f:
            json.dump(self._config, f, indent=2)

    def get_api_key(self) -> str:
        return self._config.get("api_key", "")

    def set_api_key(self, key: str):
        self._config["api_key"] = key
        self.save()

    def get_model(self) -> str:
        return self._config.get("model", "gpt-4")

    def set_model(self, model: str):
        self._config["model"] = model
        self.save()

    def get_temperature(self) -> float:
        return self._config.get("temperature", 0.7)

    def set_temperature(self, temp: float):
        self._config["temperature"] = temp
        self.save()

    def get_max_tokens(self) -> int:
        return self._config.get("max_tokens", 1000)

    def set_max_tokens(self, tokens: int):
        self._config["max_tokens"] = tokens
        self.save()

    def get_ssh_host(self) -> str:
        return self._config.get("ssh_host", "")

    def set_ssh_host(self, host: str):
        self._config["ssh_host"] = host
        self.save()

    def get_ssh_port(self) -> int:
        return self._config.get("ssh_port", 22)

    def set_ssh_port(self, port: int):
        self._config["ssh_port"] = port
        self.save()

    def get_ssh_username(self) -> str:
        return self._config.get("ssh_username", "")

    def set_ssh_username(self, username: str):
        self._config["ssh_username"] = username
        self.save()
```

- [ ] **Step 4: Run test to verify it passes**

Run: `pytest tests/test_config.py -v`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add src/utils/config.py tests/test_config.py
git commit -m "feat: add configuration management"
```

---

### Task 3: SSH Worker

**Covers:** [S3 - Architecture], [S4 - SSHWorker]

**Files:**
- Create: `src/core/ssh_worker.py`
- Create: `tests/test_ssh_worker.py`

**Interfaces:**
- Produces: `SSHWorker(QThread)` class
- Signals: `connected`, `disconnected`, `output(str)`, `error(str)`
- Methods: `connect(host, port, username, password, pem_path)`, `disconnect()`, `execute_command(cmd)`

- [ ] **Step 1: Write the failing test**

```python
# tests/test_ssh_worker.py
import pytest
from unittest.mock import Mock, patch
from PySide6.QtCore import QCoreApplication
from src.core.ssh_worker import SSHWorker

@pytest.fixture
def app():
    return QCoreApplication([])

def test_ssh_worker_creation(app):
    worker = SSHWorker()
    assert worker is not None
    assert worker.isRunning() is False

def test_ssh_worker_signals_exist(app):
    worker = SSHWorker()
    assert hasattr(worker, 'connected')
    assert hasattr(worker, 'disconnected')
    assert hasattr(worker, 'output')
    assert hasattr(worker, 'error')
```

- [ ] **Step 2: Run test to verify it fails**

Run: `pytest tests/test_ssh_worker.py -v`
Expected: FAIL with "ModuleNotFoundError"

- [ ] **Step 3: Write minimal implementation**

```python
# src/core/ssh_worker.py
"""SSH Worker thread for remote operations."""

from PySide6.QtCore import QThread, Signal
import paramiko

class SSHWorker(QThread):
    connected = Signal()
    disconnected = Signal()
    output = Signal(str)
    error = Signal(str)

    def __init__(self):
        super().__init__()
        self._client = None
        self._command = None

    def connect(self, host: str, port: int, username: str,
                password: str = None, pem_path: str = None):
        self._host = host
        self._port = port
        self._username = username
        self._password = password
        self._pem_path = pem_path
        self._command = "connect"
        self.start()

    def disconnect(self):
        if self._client:
            self._client.close()
            self._client = None
            self.disconnected.emit()

    def execute_command(self, cmd: str):
        if not self._client:
            self.error.emit("Not connected to server")
            return
        self._command = cmd
        self.start()

    def run(self):
        try:
            if self._command == "connect":
                self._do_connect()
            elif self._command:
                self._do_execute(self._command)
        except Exception as e:
            self.error.emit(str(e))

    def _do_connect(self):
        self._client = paramiko.SSHClient()
        self._client.set_missing_host_key_policy(paramiko.AutoAddPolicy())

        connect_kwargs = {
            "hostname": self._host,
            "port": self._port,
            "username": self._username,
        }

        if self._pem_path:
            connect_kwargs["key_filename"] = self._pem_path
        elif self._password:
            connect_kwargs["password"] = self._password

        self._client.connect(**connect_kwargs)
        self.connected.emit()

    def _do_execute(self, cmd: str):
        stdin, stdout, stderr = self._client.exec_command(cmd)
        output = stdout.read().decode()
        error_output = stderr.read().decode()

        if output:
            self.output.emit(output)
        if error_output:
            self.error.emit(error_output)
```

- [ ] **Step 4: Run test to verify it passes**

Run: `pytest tests/test_ssh_worker.py -v`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add src/core/ssh_worker.py tests/test_ssh_worker.py
git commit -m "feat: add SSH worker thread"
```

---

### Task 4: AI Worker

**Covers:** [S3 - Architecture], [S4 - AIWorker]

**Files:**
- Create: `src/core/ai_worker.py`
- Create: `tests/test_ai_worker.py`

**Interfaces:**
- Produces: `AIWorker(QThread)` class
- Signals: `response_ready(str)`, `error(str)`
- Methods: `send_prompt(prompt, api_key, model, temperature, max_tokens)`

- [ ] **Step 1: Write the failing test**

```python
# tests/test_ai_worker.py
import pytest
from unittest.mock import Mock, patch
from PySide6.QtCore import QCoreApplication
from src.core.ai_worker import AIWorker

@pytest.fixture
def app():
    return QCoreApplication([])

def test_ai_worker_creation(app):
    worker = AIWorker()
    assert worker is not None
    assert worker.isRunning() is False

def test_ai_worker_signals_exist(app):
    worker = AIWorker()
    assert hasattr(worker, 'response_ready')
    assert hasattr(worker, 'error')
```

- [ ] **Step 2: Run test to verify it fails**

Run: `pytest tests/test_ai_worker.py -v`
Expected: FAIL with "ModuleNotFoundError"

- [ ] **Step 3: Write minimal implementation**

```python
# src/core/ai_worker.py
"""AI Worker thread for OpenAI API calls."""

from PySide6.QtCore import QThread, Signal
from openai import OpenAI

class AIWorker(QThread):
    response_ready = Signal(str)
    error = Signal(str)

    def __init__(self):
        super().__init__()
        self._prompt = None
        self._api_key = None
        self._model = None
        self._temperature = 0.7
        self._max_tokens = 1000

    def send_prompt(self, prompt: str, api_key: str, model: str = "gpt-4",
                    temperature: float = 0.7, max_tokens: int = 1000):
        self._prompt = prompt
        self._api_key = api_key
        self._model = model
        self._temperature = temperature
        self._max_tokens = max_tokens
        self.start()

    def run(self):
        try:
            client = OpenAI(api_key=self._api_key)

            system_prompt = """You are a Linux command assistant. Convert user requests to Linux commands.
Return ONLY the command(s) to execute, no explanations. Use markdown code blocks for commands."""

            response = client.chat.completions.create(
                model=self._model,
                messages=[
                    {"role": "system", "content": system_prompt},
                    {"role": "user", "content": self._prompt}
                ],
                temperature=self._temperature,
                max_tokens=self._max_tokens
            )

            result = response.choices[0].message.content
            self.response_ready.emit(result)
        except Exception as e:
            self.error.emit(str(e))
```

- [ ] **Step 4: Run test to verify it passes**

Run: `pytest tests/test_ai_worker.py -v`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add src/core/ai_worker.py tests/test_ai_worker.py
git commit -m "feat: add AI worker thread"
```

---

### Task 5: Command Executor

**Covers:** [S3 - Architecture], [S4 - CommandExecutor]

**Files:**
- Create: `src/core/command_executor.py`
- Create: `tests/test_command_executor.py`

**Interfaces:**
- Produces: `CommandExecutor` class
- Methods: `parse_commands(ai_response) -> List[str]`, `set_ssh_worker(worker)`, `execute(cmd)`

- [ ] **Step 1: Write the failing test**

```python
# tests/test_command_executor.py
import pytest
from src.core.command_executor import CommandExecutor

def test_parse_single_command():
    response = "```bash\nls -la\n```"
    commands = CommandExecutor.parse_commands(response)
    assert commands == ["ls -la"]

def test_parse_multiple_commands():
    response = "```bash\ncd /tmp\nls -la\n```"
    commands = CommandExecutor.parse_commands(response)
    assert commands == ["cd /tmp", "ls -la"]

def test_parse_plain_command():
    response = "ls -la"
    commands = CommandExecutor.parse_commands(response)
    assert commands == ["ls -la"]

def test_parse_empty_response():
    response = ""
    commands = CommandExecutor.parse_commands(response)
    assert commands == []
```

- [ ] **Step 2: Run test to verify it fails**

Run: `pytest tests/test_command_executor.py -v`
Expected: FAIL with "ModuleNotFoundError"

- [ ] **Step 3: Write minimal implementation**

```python
# src/core/command_executor.py
"""Command executor for parsing and running commands."""

import re
from typing import List, Optional
from PySide6.QtCore import QObject, Signal

class CommandExecutor(QObject):
    command_executed = Signal(str, str)  # command, output
    command_error = Signal(str, str)  # command, error

    def __init__(self):
        super().__init__()
        self._ssh_worker = None

    def set_ssh_worker(self, worker):
        self._ssh_worker = worker
        worker.output.connect(lambda out: self.command_executed.emit(self._current_cmd, out))
        worker.error.connect(lambda err: self.command_error.emit(self._current_cmd, err))

    @staticmethod
    def parse_commands(ai_response: str) -> List[str]:
        commands = []
        code_block_pattern = r'```(?:bash|sh|shell)?\s*\n(.*?)```'
        matches = re.findall(code_block_pattern, ai_response, re.DOTALL)

        if matches:
            for match in matches:
                for line in match.strip().split('\n'):
                    cmd = line.strip()
                    if cmd:
                        commands.append(cmd)
        else:
            lines = ai_response.strip().split('\n')
            for line in lines:
                cmd = line.strip()
                if cmd:
                    commands.append(cmd)

        return commands

    def execute(self, cmd: str):
        if not self._ssh_worker:
            self.command_error.emit(cmd, "No SSH connection")
            return
        self._current_cmd = cmd
        self._ssh_worker.execute_command(cmd)
```

- [ ] **Step 4: Run test to verify it passes**

Run: `pytest tests/test_command_executor.py -v`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add src/core/command_executor.py tests/test_command_executor.py
git commit -m "feat: add command executor"
```

---

### Task 6: Application Class

**Covers:** [S2 - Solution Overview]

**Files:**
- Create: `src/app.py`

**Interfaces:**
- Produces: `run()` function that starts the application

- [ ] **Step 1: Write application setup**

```python
# src/app.py
"""Application setup and entry point."""

import sys
from PySide6.QtWidgets import QApplication
from PySide6.QtCore import Qt
from src.gui.main_window import MainWindow
from src.utils.config import AppConfig

def run() -> int:
    app = QApplication(sys.argv)
    app.setApplicationName("AI Linux Operator")
    app.setOrganizationName("AILinuxOperator")

    config = AppConfig()
    window = MainWindow(config)
    window.show()

    return app.exec()
```

- [ ] **Step 2: Verify imports work**

Run: `python -c "from src.app import run; print('OK')"`
Expected: OK

- [ ] **Step 3: Commit**

```bash
git add src/app.py
git commit -m "feat: add application class"
```

---

### Task 7: Main Window

**Covers:** [S3 - Architecture], [S4 - MainWindow]

**Files:**
- Create: `src/gui/main_window.py`

**Interfaces:**
- Consumes: `AppConfig`
- Produces: `MainWindow(QMainWindow)` class

- [ ] **Step 1: Write main window implementation**

```python
# src/gui/main_window.py
"""Main application window."""

from PySide6.QtWidgets import (
    QMainWindow, QWidget, QVBoxLayout, QHBoxLayout,
    QSplitter, QStatusBar, QMenuBar, QMenu, QAction
)
from PySide6.QtCore import Qt
from src.utils.config import AppConfig
from src.gui.chat_widget import ChatWidget
from src.gui.connection_panel import ConnectionPanel
from src.gui.terminal_input import TerminalInputBox
from src.core.ssh_worker import SSHWorker
from src.core.ai_worker import AIWorker
from src.core.command_executor import CommandExecutor

class MainWindow(QMainWindow):
    def __init__(self, config: AppConfig):
        super().__init__()
        self.config = config
        self.setWindowTitle("AI Linux Operator")
        self.setMinimumSize(1000, 700)

        self._setup_workers()
        self._setup_ui()
        self._setup_menu()
        self._setup_status_bar()
        self._connect_signals()

    def _setup_workers(self):
        self.ssh_worker = SSHWorker()
        self.ai_worker = AIWorker()
        self.executor = CommandExecutor()
        self.executor.set_ssh_worker(self.ssh_worker)

    def _setup_ui(self):
        central = QWidget()
        self.setCentralWidget(central)
        layout = QVBoxLayout(central)
        layout.setContentsMargins(0, 0, 0, 0)

        splitter = QSplitter(Qt.Vertical)

        top_widget = QWidget()
        top_layout = QHBoxLayout(top_widget)
        top_layout.setContentsMargins(0, 0, 0, 0)

        self.connection_panel = ConnectionPanel(self.config)
        self.chat_widget = ChatWidget()

        top_layout.addWidget(self.connection_panel, 1)
        top_layout.addWidget(self.chat_widget, 3)

        self.terminal_input = TerminalInputBox()

        splitter.addWidget(top_widget)
        splitter.addWidget(self.terminal_input)
        splitter.setSizes([500, 150])

        layout.addWidget(splitter)

    def _setup_menu(self):
        menubar = self.menuBar()

        file_menu = menubar.addMenu("File")
        settings_action = QAction("Settings", self)
        settings_action.triggered.connect(self._open_settings)
        file_menu.addAction(settings_action)

        file_menu.addSeparator()
        quit_action = QAction("Quit", self)
        quit_action.triggered.connect(self.close)
        file_menu.addAction(quit_action)

    def _setup_status_bar(self):
        self.status_bar = QStatusBar()
        self.setStatusBar(self.status_bar)
        self.status_bar.showMessage("Disconnected")

    def _connect_signals(self):
        self.ssh_worker.connected.connect(self._on_connected)
        self.ssh_worker.disconnected.connect(self._on_disconnected)
        self.ssh_worker.output.connect(self._on_output)
        self.ssh_worker.error.connect(self._on_error)

        self.ai_worker.response_ready.connect(self._on_ai_response)
        self.ai_worker.error.connect(self._on_ai_error)

        self.chat_widget.message_sent.connect(self._on_user_message)
        self.terminal_input.command_sent.connect(self._on_manual_command)

        self.connection_panel.connect_requested.connect(self._on_connect)
        self.connection_panel.disconnect_requested.connect(self._on_disconnect)

    def _on_connected(self):
        self.status_bar.showMessage("Connected")
        self.chat_widget.add_system_message("Connected to server")

    def _on_disconnected(self):
        self.status_bar.showMessage("Disconnected")

    def _on_output(self, output: str):
        self.chat_widget.add_system_message(f"Output:\n{output}")

    def _on_error(self, error: str):
        self.chat_widget.add_error_message(f"Error: {error}")

    def _on_user_message(self, message: str):
        self.chat_widget.add_user_message(message)
        if not self.config.get_api_key():
            self.chat_widget.add_error_message("Please set API key in Settings")
            return
        self.ai_worker.send_prompt(
            message,
            self.config.get_api_key(),
            self.config.get_model(),
            self.config.get_temperature(),
            self.config.get_max_tokens()
        )

    def _on_ai_response(self, response: str):
        self.chat_widget.add_ai_message(response)
        commands = CommandExecutor.parse_commands(response)
        for cmd in commands:
            self.executor.execute(cmd)

    def _on_ai_error(self, error: str):
        self.chat_widget.add_error_message(f"AI Error: {error}")

    def _on_manual_command(self, command: str):
        self.executor.execute(command)

    def _on_connect(self, host, port, username, password, pem_path):
        self.status_bar.showMessage("Connecting...")
        self.ssh_worker.connect(host, port, username, password, pem_path)

    def _on_disconnect(self):
        self.ssh_worker.disconnect()

    def _open_settings(self):
        from src.gui.settings_dialog import SettingsDialog
        dialog = SettingsDialog(self.config, self)
        dialog.exec()
```

- [ ] **Step 2: Verify syntax**

Run: `python -m py_compile src/gui/main_window.py`
Expected: No errors

- [ ] **Step 3: Commit**

```bash
git add src/gui/main_window.py
git commit -m "feat: add main window"
```

---

### Task 8: Chat Widget

**Covers:** [S3 - Architecture], [S4 - ChatWidget]

**Files:**
- Create: `src/gui/chat_widget.py`

**Interfaces:**
- Produces: `ChatWidget(QWidget)` class
- Signals: `message_sent(str)`
- Methods: `add_user_message(msg)`, `add_ai_message(msg)`, `add_system_message(msg)`, `add_error_message(msg)`

- [ ] **Step 1: Write chat widget implementation**

```python
# src/gui/chat_widget.py
"""Chat interface widget."""

from PySide6.QtWidgets import (
    QWidget, QVBoxLayout, QTextEdit, QLineEdit,
    QPushButton, QHBoxLayout, QLabel
)
from PySide6.QtCore import Signal, Qt
from PySide6.QtGui import QFont, QTextCursor

class ChatWidget(QWidget):
    message_sent = Signal(str)

    def __init__(self):
        super().__init__()
        self._setup_ui()

    def _setup_ui(self):
        layout = QVBoxLayout(self)
        layout.setContentsMargins(0, 0, 0, 0)

        self.chat_display = QTextEdit()
        self.chat_display.setReadOnly(True)
        self.chat_display.setStyleSheet("""
            QTextEdit {
                background-color: #1e1e1e;
                color: #d4d4d4;
                border: none;
                padding: 10px;
                font-family: 'Consolas', 'Monaco', monospace;
            }
        """)
        layout.addWidget(self.chat_display)

        input_layout = QHBoxLayout()

        self.input_field = QLineEdit()
        self.input_field.setPlaceholderText("Describe what you want to do...")
        self.input_field.setStyleSheet("""
            QLineEdit {
                background-color: #2d2d2d;
                color: #d4d4d4;
                border: 1px solid #3c3c3c;
                border-radius: 4px;
                padding: 8px;
                font-size: 14px;
            }
        """)
        self.input_field.returnPressed.connect(self._on_send)
        input_layout.addWidget(self.input_field)

        self.send_button = QPushButton("Send")
        self.send_button.setStyleSheet("""
            QPushButton {
                background-color: #0e639c;
                color: white;
                border: none;
                border-radius: 4px;
                padding: 8px 16px;
                font-weight: bold;
            }
            QPushButton:hover {
                background-color: #1177bb;
            }
        """)
        self.send_button.clicked.connect(self._on_send)
        input_layout.addWidget(self.send_button)

        layout.addLayout(input_layout)

    def _on_send(self):
        text = self.input_field.text().strip()
        if text:
            self.message_sent.emit(text)
            self.input_field.clear()

    def add_user_message(self, message: str):
        self._append_message("You", message, "#4fc3f7")

    def add_ai_message(self, message: str):
        self._append_message("AI", message, "#81c784")

    def add_system_message(self, message: str):
        self._append_message("System", message, "#90a4ae")

    def add_error_message(self, message: str):
        self._append_message("Error", message, "#e57373")

    def _append_message(self, sender: str, message: str, color: str):
        self.chat_display.append(
            f'<span style="color: {color}; font-weight: bold;">{sender}:</span>'
            f'<br><pre style="color: #d4d4d4; white-space: pre-wrap;">{message}</pre>'
        )
        cursor = self.chat_display.textCursor()
        cursor.movePosition(QTextCursor.End)
        self.chat_display.setTextCursor(cursor)
```

- [ ] **Step 2: Verify syntax**

Run: `python -m py_compile src/gui/chat_widget.py`
Expected: No errors

- [ ] **Step 3: Commit**

```bash
git add src/gui/chat_widget.py
git commit -m "feat: add chat widget"
```

---

### Task 9: Connection Panel

**Covers:** [S3 - Architecture], [S4 - ConnectionPanel]

**Files:**
- Create: `src/gui/connection_panel.py`

**Interfaces:**
- Produces: `ConnectionPanel(QWidget)` class
- Signals: `connect_requested(str, int, str, str, str)`, `disconnect_requested`
- Consumes: `AppConfig`

- [ ] **Step 1: Write connection panel implementation**

```python
# src/gui/connection_panel.py
"""SSH connection panel widget."""

from PySide6.QtWidgets import (
    QWidget, QVBoxLayout, QLabel, QLineEdit,
    QPushButton, QSpinBox, QFileDialog, QGroupBox,
    QFormLayout, QHBoxLayout, QRadioButton
)
from PySide6.QtCore import Signal
from src.utils.config import AppConfig

class ConnectionPanel(QWidget):
    connect_requested = Signal(str, int, str, str, str)
    disconnect_requested = Signal()

    def __init__(self, config: AppConfig):
        super().__init__()
        self.config = config
        self._setup_ui()

    def _setup_ui(self):
        layout = QVBoxLayout(self)

        group = QGroupBox("SSH Connection")
        group_layout = QFormLayout()

        self.host_input = QLineEdit()
        self.host_input.setPlaceholderText("hostname or IP")
        self.host_input.setText(self.config.get_ssh_host())
        group_layout.addRow("Host:", self.host_input)

        self.port_input = QSpinBox()
        self.port_input.setRange(1, 65535)
        self.port_input.setValue(self.config.get_ssh_port())
        group_layout.addRow("Port:", self.port_input)

        self.username_input = QLineEdit()
        self.username_input.setPlaceholderText("username")
        self.username_input.setText(self.config.get_ssh_username())
        group_layout.addRow("Username:", self.username_input)

        auth_group = QWidget()
        auth_layout = QVBoxLayout(auth_group)
        auth_layout.setContentsMargins(0, 0, 0, 0)

        self.password_radio = QRadioButton("Password")
        self.pem_radio = QRadioButton("PEM File")
        self.password_radio.setChecked(True)

        auth_layout.addWidget(self.password_radio)
        auth_layout.addWidget(self.pem_radio)

        self.password_input = QLineEdit()
        self.password_input.setEchoMode(QLineEdit.Password)
        self.password_input.setPlaceholderText("password")
        auth_layout.addWidget(self.password_input)

        pem_widget = QWidget()
        pem_layout = QHBoxLayout(pem_widget)
        pem_layout.setContentsMargins(0, 0, 0, 0)
        self.pem_input = QLineEdit()
        self.pem_input.setPlaceholderText("path to .pem file")
        self.pem_input.setEnabled(False)
        self.pem_browse_btn = QPushButton("Browse")
        self.pem_browse_btn.setEnabled(False)
        self.pem_browse_btn.clicked.connect(self._browse_pem)
        pem_layout.addWidget(self.pem_input)
        pem_layout.addWidget(self.pem_browse_btn)
        auth_layout.addWidget(pem_widget)

        self.password_radio.toggled.connect(self._toggle_auth)
        self.pem_radio.toggled.connect(self._toggle_auth)

        group_layout.addRow("Auth:", auth_group)

        button_layout = QHBoxLayout()
        self.connect_btn = QPushButton("Connect")
        self.connect_btn.setStyleSheet("""
            QPushButton {
                background-color: #4caf50;
                color: white;
                border: none;
                border-radius: 4px;
                padding: 8px 16px;
            }
            QPushButton:hover {
                background-color: #5cbf60;
            }
        """)
        self.connect_btn.clicked.connect(self._on_connect)

        self.disconnect_btn = QPushButton("Disconnect")
        self.disconnect_btn.setStyleSheet("""
            QPushButton {
                background-color: #f44336;
                color: white;
                border: none;
                border-radius: 4px;
                padding: 8px 16px;
            }
            QPushButton:hover {
                background-color: #ff5252;
            }
        """)
        self.disconnect_btn.clicked.connect(self._on_disconnect)
        self.disconnect_btn.setEnabled(False)

        button_layout.addWidget(self.connect_btn)
        button_layout.addWidget(self.disconnect_btn)
        group_layout.addRow("", button_layout)

        group.setLayout(group_layout)
        layout.addWidget(group)
        layout.addStretch()

    def _toggle_auth(self):
        is_password = self.password_radio.isChecked()
        self.password_input.setEnabled(is_password)
        self.pem_input.setEnabled(not is_password)
        self.pem_browse_btn.setEnabled(not is_password)

    def _browse_pem(self):
        path, _ = QFileDialog.getOpenFileName(
            self, "Select PEM File", "", "PEM Files (*.pem);;All Files (*)"
        )
        if path:
            self.pem_input.setText(path)

    def _on_connect(self):
        host = self.host_input.text().strip()
        port = self.port_input.value()
        username = self.username_input.text().strip()

        if self.password_radio.isChecked():
            password = self.password_input.text()
            pem_path = None
        else:
            password = None
            pem_path = self.pem_input.text().strip() or None

        self.connect_requested.emit(host, port, username, password, pem_path)

    def _on_disconnect(self):
        self.disconnect_requested.emit()
```

- [ ] **Step 2: Verify syntax**

Run: `python -m py_compile src/gui/connection_panel.py`
Expected: No errors

- [ ] **Step 3: Commit**

```bash
git add src/gui/connection_panel.py
git commit -m "feat: add connection panel"
```

---

### Task 10: Terminal Input

**Covers:** [S3 - Architecture], [S4 - TerminalInputBox]

**Files:**
- Create: `src/gui/terminal_input.py`

**Interfaces:**
- Produces: `TerminalInputBox(QWidget)` class
- Signals: `command_sent(str)`

- [ ] **Step 1: Write terminal input implementation**

```python
# src/gui/terminal_input.py
"""Terminal input box widget."""

from PySide6.QtWidgets import (
    QWidget, QHBoxLayout, QLineEdit, QPushButton, QLabel
)
from PySide6.QtCore import Signal
from PySide6.QtGui import QFont

class TerminalInputBox(QWidget):
    command_sent = Signal(str)

    def __init__(self):
        super().__init__()
        self._history = []
        self._history_index = -1
        self._setup_ui()

    def _setup_ui(self):
        layout = QHBoxLayout(self)
        layout.setContentsMargins(10, 5, 10, 5)

        prompt = QLabel("$")
        prompt.setStyleSheet("color: #4caf50; font-weight: bold; font-size: 14px;")
        prompt.setFont(QFont("Monaco", 14))
        layout.addWidget(prompt)

        self.command_input = QLineEdit()
        self.command_input.setPlaceholderText("Type a command directly...")
        self.command_input.setStyleSheet("""
            QLineEdit {
                background-color: #1e1e1e;
                color: #4caf50;
                border: 1px solid #3c3c3c;
                border-radius: 4px;
                padding: 8px;
                font-family: 'Consolas', 'Monaco', monospace;
                font-size: 14px;
            }
        """)
        self.command_input.returnPressed.connect(self._on_execute)
        layout.addWidget(self.command_input)

        self.execute_btn = QPushButton("Execute")
        self.execute_btn.setStyleSheet("""
            QPushButton {
                background-color: #ff9800;
                color: white;
                border: none;
                border-radius: 4px;
                padding: 8px 16px;
                font-weight: bold;
            }
            QPushButton:hover {
                background-color: #ffb74d;
            }
        """)
        self.execute_btn.clicked.connect(self._on_execute)
        layout.addWidget(self.execute_btn)

    def _on_execute(self):
        command = self.command_input.text().strip()
        if command:
            self._history.append(command)
            self._history_index = len(self._history)
            self.command_sent.emit(command)
            self.command_input.clear()

    def keyPressEvent(self, event):
        from PySide6.QtCore import Qt
        if event.key() == Qt.Key_Up and self._history:
            if self._history_index > 0:
                self._history_index -= 1
                self.command_input.setText(self._history[self._history_index])
        elif event.key() == Qt.Key_Down and self._history:
            if self._history_index < len(self._history) - 1:
                self._history_index += 1
                self.command_input.setText(self._history[self._history_index])
            else:
                self._history_index = len(self._history)
                self.command_input.clear()
        else:
            super().keyPressEvent(event)
```

- [ ] **Step 2: Verify syntax**

Run: `python -m py_compile src/gui/terminal_input.py`
Expected: No errors

- [ ] **Step 3: Commit**

```bash
git add src/gui/terminal_input.py
git commit -m "feat: add terminal input box"
```

---

### Task 11: Settings Dialog

**Covers:** [S3 - Architecture], [S4 - SettingsDialog]

**Files:**
- Create: `src/gui/settings_dialog.py`

**Interfaces:**
- Produces: `SettingsDialog(QDialog)` class
- Consumes: `AppConfig`

- [ ] **Step 1: Write settings dialog implementation**

```python
# src/gui/settings_dialog.py
"""Settings dialog for API configuration."""

from PySide6.QtWidgets import (
    QDialog, QVBoxLayout, QFormLayout, QLineEdit,
    QComboBox, QSlider, QPushButton, QLabel, QSpinBox
)
from PySide6.QtCore import Qt
from src.utils.config import AppConfig

class SettingsDialog(QDialog):
    def __init__(self, config: AppConfig, parent=None):
        super().__init__(parent)
        self.config = config
        self.setWindowTitle("Settings")
        self.setMinimumWidth(400)
        self._setup_ui()

    def _setup_ui(self):
        layout = QVBoxLayout(self)

        form = QFormLayout()

        self.api_key_input = QLineEdit()
        self.api_key_input.setEchoMode(QLineEdit.Password)
        self.api_key_input.setText(self.config.get_api_key())
        self.api_key_input.setPlaceholderText("sk-...")
        form.addRow("API Key:", self.api_key_input)

        self.model_combo = QComboBox()
        self.model_combo.addItems(["gpt-4", "gpt-4-turbo", "gpt-3.5-turbo"])
        self.model_combo.setCurrentText(self.config.get_model())
        form.addRow("Model:", self.model_combo)

        temp_widget = QWidget()
        temp_layout = QVBoxLayout(temp_widget)
        temp_layout.setContentsMargins(0, 0, 0, 0)

        self.temp_slider = QSlider(Qt.Horizontal)
        self.temp_slider.setRange(0, 100)
        self.temp_slider.setValue(int(self.config.get_temperature() * 100))

        self.temp_label = QLabel(f"{self.config.get_temperature():.2f}")
        self.temp_slider.valueChanged.connect(
            lambda v: self.temp_label.setText(f"{v/100:.2f}")
        )

        temp_layout.addWidget(self.temp_slider)
        temp_layout.addWidget(self.temp_label)
        form.addRow("Temperature:", temp_widget)

        self.max_tokens_input = QSpinBox()
        self.max_tokens_input.setRange(100, 4000)
        self.max_tokens_input.setValue(self.config.get_max_tokens())
        form.addRow("Max Tokens:", self.max_tokens_input)

        layout.addLayout(form)

        button_layout = QVBoxLayout()

        save_btn = QPushButton("Save")
        save_btn.setStyleSheet("""
            QPushButton {
                background-color: #2196f3;
                color: white;
                border: none;
                border-radius: 4px;
                padding: 10px;
                font-weight: bold;
            }
            QPushButton:hover {
                background-color: #42a5f5;
            }
        """)
        save_btn.clicked.connect(self._save)
        button_layout.addWidget(save_btn)

        cancel_btn = QPushButton("Cancel")
        cancel_btn.clicked.connect(self.reject)
        button_layout.addWidget(cancel_btn)

        layout.addLayout(button_layout)

    def _save(self):
        self.config.set_api_key(self.api_key_input.text())
        self.config.set_model(self.model_combo.currentText())
        self.config.set_temperature(self.temp_slider.value() / 100)
        self.config.set_max_tokens(self.max_tokens_input.value())
        self.accept()
```

- [ ] **Step 2: Verify syntax**

Run: `python -m py_compile src/gui/settings_dialog.py`
Expected: No errors

- [ ] **Step 3: Commit**

```bash
git add src/gui/settings_dialog.py
git commit -m "feat: add settings dialog"
```

---

### Task 12: Integration Test

**Covers:** [S7 - Testing]

**Files:**
- Create: `tests/test_integration.py`

- [ ] **Step 1: Write integration test**

```python
# tests/test_integration.py
"""Integration tests for the application."""

import pytest
from PySide6.QtCore import QCoreApplication
from src.utils.config import AppConfig
from src.core.ssh_worker import SSHWorker
from src.core.ai_worker import AIWorker
from src.core.command_executor import CommandExecutor

@pytest.fixture
def app():
    return QCoreApplication([])

def test_config_initialization(app):
    config = AppConfig()
    assert config.get_api_key() == "" or isinstance(config.get_api_key(), str)

def test_ssh_worker_initialization(app):
    worker = SSHWorker()
    assert worker is not None
    assert not worker.isRunning()

def test_ai_worker_initialization(app):
    worker = AIWorker()
    assert worker is not None
    assert not worker.isRunning()

def test_command_executor_parse():
    response = "```bash\nls -la\necho hello\n```"
    commands = CommandExecutor.parse_commands(response)
    assert commands == ["ls -la", "echo hello"]

def test_command_executor_with_ssh(app):
    executor = CommandExecutor()
    ssh_worker = SSHWorker()
    executor.set_ssh_worker(ssh_worker)
    assert executor._ssh_worker is ssh_worker
```

- [ ] **Step 2: Run integration tests**

Run: `pytest tests/test_integration.py -v`
Expected: PASS

- [ ] **Step 3: Commit**

```bash
git add tests/test_integration.py
git commit -m "feat: add integration tests"
```

---

### Task 13: Final Verification

**Covers:** [S7 - Testing]

- [ ] **Step 1: Run all tests**

Run: `pytest tests/ -v`
Expected: All tests PASS

- [ ] **Step 2: Verify application starts**

Run: `python main.py`
Expected: Application window opens without errors

- [ ] **Step 3: Final commit**

```bash
git add .
git commit -m "feat: complete AI Linux Operator application"
```

---

## Self-Review

**1. Spec coverage:**
- [S1] Problem: Covered by all tasks (the whole application)
- [S2] Solution Overview: Tasks 1, 6
- [S3] Architecture: Tasks 3, 4, 5, 7, 8, 9, 10
- [S4] Components: Tasks 2, 3, 4, 5, 7, 8, 9, 10, 11
- [S5] Data Flow: Tasks 7, 8, 9, 10 (integrated in main_window)
- [S6] Error Handling: Tasks 3, 4, 5 (error signals)
- [S7] Testing: Tasks 1, 2, 3, 4, 5, 12, 13

**2. Placeholder scan:** No TBD, TODO, or incomplete steps found.

**3. Type consistency:** All interfaces match across tasks. Signal names and method signatures are consistent.

---

## Execution Handoff

Plan saved. How would you like to execute it?

- [ ] Subagent, always - Fresh subagent per task, remember for future
- [ ] Subagent, this time - Fresh subagent per task, just this once
- [ ] Inline, always - Execute in this session, remember for future
- [ ] Inline, this time - Execute in this session, just this once
