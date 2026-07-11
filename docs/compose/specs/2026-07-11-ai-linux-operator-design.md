# AI Linux Operator - Design Specification

## [S1] Problem

Build an application that:
- Allows AI to operate Linux servers via SSH terminal
- Converts natural language to executable commands
- Provides a conversational GUI interface
- Supports OpenAI API with user-provided credentials
- Supports password and PEM authentication
- Includes manual terminal input for direct command execution

## [S2] Solution Overview

A Python desktop application with:

1. **Chat Interface**: Similar to ChatGPT - user types natural language, AI converts to commands and executes
2. **SSH Manager**: Handles connection to remote Linux servers (password/PEM)
3. **AI Engine**: Integrates OpenAI API for command generation
4. **Command Executor**: Runs commands on remote server and captures output
5. **Manual Terminal**: Direct command input at bottom for bypassing AI

**Tech Stack**:
- Python 3.10+
- PySide6 (Qt6 for Python)
- paramiko (SSH library)
- openai (OpenAI SDK)
- asyncio + QThread for async operations

## [S3] Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     GUI Layer (PySide6)                      │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐  │
│  │ Chat Widget │  │ Connection  │  │ Settings Dialog     │  │
│  │ (对话界面)   │  │ Panel       │  │ (API配置)           │  │
│  └─────────────┘  └─────────────┘  └─────────────────────┘  │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │ Terminal Input Box (底部手动命令输入)                    │ │
│  └─────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
                              │ signals/slots
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                   Service Layer (QThread)                    │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐  │
│  │ SSH Worker  │  │ AI Worker   │  │ Command Executor    │  │
│  │ (连接管理)   │  │ (OpenAI)    │  │ (命令执行)          │  │
│  └─────────────┘  └─────────────┘  └─────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                   External Services                         │
│  ┌─────────────────────────┐  ┌─────────────────────────┐   │
│  │ OpenAI API              │  │ Remote Linux Server     │   │
│  │ (command generation)    │  │ (SSH connection)        │   │
│  └─────────────────────────┘  └─────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

**Key Design Decisions**:
1. QThread for all network operations (SSH, AI API calls)
2. Signal/slot mechanism for thread-safe UI updates
3. Separate worker classes for each external service
4. Command confirmation before execution (safety)
5. Manual terminal input for direct command execution

## [S4] Components

### 1. MainWindow
- Main application window
- Menu bar (File, Edit, View, Help)
- Central widget with chat interface
- Status bar showing connection status

### 2. ChatWidget
- Scrollable message list (user messages + AI responses)
- Input field with send button
- Supports code blocks with syntax highlighting
- Auto-scrolls to bottom

### 3. TerminalInputBox
- Fixed at bottom of window
- Direct command input field
- Execute button
- Command history (up/down arrow)

### 4. ConnectionPanel
- Server hostname/IP input
- Port input (default 22)
- Username input
- Password input (with toggle visibility)
- PEM file selector
- Connect/Disconnect buttons
- Connection status indicator

### 5. SettingsDialog
- OpenAI API key input
- Model selection (gpt-4, gpt-3.5-turbo, etc.)
- Temperature slider
- Max tokens input

### 6. SSHWorker (QThread)
- Connect/disconnect to server
- Execute commands
- Signals: connected, disconnected, output, error

### 7. AIWorker (QThread)
- Send prompts to OpenAI API
- Parse responses
- Signals: response_ready, error

### 8. CommandExecutor
- Parse AI response to extract commands
- Execute via SSHWorker
- Capture output
- Safety check (optional dangerous command warning)

## [S5] Data Flow

### Natural Language Mode:
```
User Input → AIWorker → OpenAI API → Response Parser → Command Extraction
                                                              ↓
User ← ChatWidget ← CommandExecutor ← SSHWorker ← Remote Server
```

### Manual Command Mode:
```
Terminal Input Box → CommandExecutor → SSHWorker → Remote Server
                                                         ↓
User ← Terminal Output ← SSHWorker ← Command Output
```

### Connection Flow:
```
User → ConnectionPanel → SSHWorker → paramiko → Remote Server
                                                       ↓
Status ← ConnectionPanel ← SSHWorker ← Connection Result
```

## [S6] Error Handling

### SSH Errors:
- Connection timeout → Show retry dialog
- Authentication failed → Show error, clear password
- Connection lost → Auto-reconnect attempt, notify user

### AI Errors:
- API key invalid → Show settings dialog
- Rate limit exceeded → Show wait message with retry
- Invalid response → Show error, allow retry

### Command Errors:
- Command not found → Show suggestion
- Permission denied → Show warning
- Dangerous command (rm -rf, etc.) → Confirmation dialog

### UI Errors:
- Thread crash → Graceful degradation, show error message
- Network timeout → Timeout message with cancel option

## [S7] Testing

### Unit Tests:
- SSHWorker connection/disconnection
- AIWorker API calls (mock)
- CommandExecutor parsing
- Settings validation

### Integration Tests:
- Full workflow: input → AI → command → execute → output
- Connection with password/PEM
- Error scenarios

### Manual Testing:
- GUI responsiveness during long operations
- Thread safety verification
- Cross-platform compatibility (Windows/Mac/Linux)
