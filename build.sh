#!/bin/bash
# Universal build script

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

echo "==================================="
echo "AI Linux Operator - Build Tool"
echo "==================================="
echo ""
echo "Platform: $(uname -s)"
echo ""

# Check dependencies
echo "Checking dependencies..."

if ! command -v python3 &> /dev/null; then
    echo "Error: python3 not found"
    exit 1
fi

if ! command -v node &> /dev/null; then
    echo "Error: node not found. Install from https://nodejs.org"
    exit 1
fi

if ! command -v npm &> /dev/null; then
    echo "Error: npm not found"
    exit 1
fi

echo "All dependencies found!"
echo ""

# Build backend
echo "[1/3] Building Python backend..."
python3 -m PyInstaller --onefile --name backend --clean --noconfirm --distpath dist src/backend/app.py
echo "Backend built: dist/backend"
echo ""

# Install npm packages
echo "[2/3] Installing Electron dependencies..."
npm install
echo ""

# Build Electron app
echo "[3/3] Building Electron app..."
if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "Target: macOS"
    npm run build:mac
elif [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]]; then
    echo "Target: Windows"
    npm run build:win
else
    echo "Target: Linux"
    npm run build:linux 2>/dev/null || echo "Linux build not configured"
fi

echo ""
echo "==================================="
echo "Build complete!"
echo "Check the 'dist' folder for output"
echo "==================================="
