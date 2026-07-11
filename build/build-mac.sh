#!/bin/bash
# Build script for macOS

set -e

echo "==================================="
echo "Building AI Linux Operator for macOS"
echo "==================================="

# Navigate to project root
cd "$(dirname "$0")/.."

# Step 1: Build Python backend
echo ""
echo "[1/3] Building Python backend..."
python3 -m PyInstaller --onefile --name backend --clean --noconfirm --distpath dist src/backend/app.py

# Step 2: Install Node dependencies
echo ""
echo "[2/3] Installing Electron dependencies..."
npm install

# Step 3: Build Electron app
echo ""
echo "[3/3] Building Electron app for macOS..."
npm run build:mac

echo ""
echo "==================================="
echo "Build complete!"
echo "Output: dist/"
echo "==================================="
