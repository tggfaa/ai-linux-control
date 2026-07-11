# ai-linux-control
用ai对话和手工结合的方式操控终端 ai写的


AI-powered Linux server operator with GUI. Control your servers using natural language commands.

## Features

- SSH connection with password or PEM key authentication
- Natural language to Linux command conversion using OpenAI
- Direct command execution terminal
- Modern, responsive GUI

## Quick Start

### Run from source

```bash
# Install Python dependencies
pip3 install flask flask-cors requests

# Start the backend
python3 src/backend/app.py &

# Open the app in browser
open electron/index.html
```

### Build executable

```bash
# Install dependencies
pip3 install pyinstaller
npm install

# Build for your platform
./build.sh
```

## Build Output

- **macOS**: `dist/AI Linux Operator.app` and `dist/AI Linux Operator.dmg`
- **Windows**: `dist/AI Linux Operator.exe` (portable) and installer

## Usage

1. Launch the app
2. Enter SSH connection details in the sidebar
3. Click Connect
4. Enter your OpenAI API key
5. Type natural language commands or use the terminal input

## Development

```
project/
├── electron/           # Electron frontend
│   ├── main.js        # Electron main process
│   ├── index.html     # UI
│   └── preload.js     # Security preload
├── src/
│   └── backend/
│       └── app.py     # Python Flask API
├── build/             # Build scripts
└── dist/              # Build output
```
