@echo off
REM Build script for Windows

echo ===================================
echo Building AI Linux Operator for Windows
echo ===================================

REM Navigate to project root
cd /d "%~dp0.."

REM Step 1: Build Python backend
echo.
echo [1/3] Building Python backend...
python -m PyInstaller --onefile --name backend --clean --noconfirm --distpath dist src\backend\app.py

REM Step 2: Install Node dependencies
echo.
echo [2/3] Installing Electron dependencies...
call npm install

REM Step 3: Build Electron app
echo.
echo [3/3] Building Electron app for Windows...
call npm run build:win

echo.
echo ===================================
echo Build complete!
echo Output: dist\
echo ===================================

pause
