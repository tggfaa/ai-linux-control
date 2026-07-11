#!/usr/bin/env python3
"""Build Python backend into standalone executable."""

import subprocess
import sys
import os
import shutil

def build_backend():
    print("Building Python backend...")

    # Clean previous build
    for dir_name in ['build', 'dist']:
        if os.path.exists(dir_name):
            shutil.rmtree(dir_name)

    # Build with PyInstaller
    cmd = [
        sys.executable, '-m', 'PyInstaller',
        '--onefile',
        '--name', 'backend',
        '--clean',
        '--noconfirm',
        '--distpath', 'dist',
        '--workpath', 'build',
        '--specpath', 'build',
        'src/backend/app.py'
    ]

    result = subprocess.run(cmd, capture_output=True, text=True)

    if result.returncode != 0:
        print("Build failed:")
        print(result.stderr)
        return False

    print("Backend built successfully!")
    print(f"Output: dist/backend")

    # Create platform-specific output
    if sys.platform == 'darwin':
        print("macOS build complete")
    elif sys.platform == 'win32':
        print("Windows build complete")

    return True

if __name__ == '__main__':
    success = build_backend()
    sys.exit(0 if success else 1)
