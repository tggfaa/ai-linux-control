#!/bin/bash
# Build portable package for Windows

set -e

cd "$(dirname "$0")"

echo "==================================="
echo "Building AI Linux Operator for Windows"
echo "==================================="

# Check if we can cross-compile
if command -v wine &> /dev/null; then
    echo "Wine found, attempting cross-compilation..."
    # This would require PyInstaller with Wine, complex setup
fi

# Create portable package
PACKAGE_DIR="dist/AI-Linux-Operator-Windows"
rm -rf "${PACKAGE_DIR}"
mkdir -p "${PACKAGE_DIR}"

# Note: We can't create a real Windows EXE from macOS
# This creates a package with instructions
cat > "${PACKAGE_DIR}/README-WINDOWS.txt" << 'EOF'
AI Linux Operator - Windows Version
=====================================

Requirements:
- Python 3.10+ installed (https://python.org)
- OpenSSH (included in Windows 10+)

Installation:
1. Install Python from https://python.org
   - Check "Add Python to PATH" during installation
2. Open Command Prompt or PowerShell
3. Navigate to this folder
4. Run: pip install flask flask-cors requests
5. Run: python src\backend\app.py
6. Open index.html in your browser

Quick Start (batch file):
Double-click start-windows.bat

Troubleshooting:
- If "python" not found, restart terminal or add Python to PATH
- If port 8080 in use, edit src\backend\app.py and change port
EOF

# Copy backend source
mkdir -p "${PACKAGE_DIR}/src/backend"
cp src/backend/app.py "${PACKAGE_DIR}/src/backend/"

# Copy frontend
mkdir -p "${PACKAGE_DIR}/electron"
cp electron/* "${PACKAGE_DIR}/electron/"

# Copy requirements
cp requirements.txt "${PACKAGE_DIR}/"

# Create batch file
cat > "${PACKAGE_DIR}/start-windows.bat" << 'EOF'
@echo off
echo Starting AI Linux Operator...
echo.
echo If this is first time, run: pip install flask flask-cors requests
echo.
start "" http://127.0.0.1:8080
python src\backend\app.py
pause
EOF

# Create ZIP
cd dist
zip -r "AI-Linux-Operator-Windows.zip" "AI-Linux-Operator-Windows"
cd ..

rm -rf "${PACKAGE_DIR}"

echo ""
echo "==================================="
echo "Windows package: dist/AI-Linux-Operator-Windows.zip"
echo "==================================="
