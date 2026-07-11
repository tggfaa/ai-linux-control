# AI Linux Operator - Distribution Guide

## Current Build Status

- [x] Python backend built: `dist/backend` (14.7MB executable)
- [ ] Electron app packaging (requires Node.js)

## Option 1: Run Without Electron (Immediate)

The app works as a web application. No Electron needed:

```bash
cd /Users/a1111/Desktop/coding/test01

# Start the backend
./dist/backend &

# Open in browser
open electron/index.html
```

The app runs at `http://127.0.0.1:5000` (backend) and opens the HTML file directly.

## Option 2: Build Electron App (Requires Node.js)

### Install Node.js

1. Download from https://nodejs.org (LTS version)
2. Or use Homebrew: `brew install node`

### Build Steps

```bash
cd /Users/a1111/Desktop/coding/test01

# Install dependencies
npm install

# Build for macOS
npm run build:mac

# Build for Windows (requires Windows or Wine)
npm run build:win
```

### Build Output

After building:

- **macOS**: `dist/AI Linux Operator.app` + `dist/AI Linux Operator.dmg`
- **Windows**: `dist/AI Linux Operator.exe` + installer

## Option 3: Create Standalone App Bundle

Create a zip that includes everything:

```bash
cd /Users/a1111/Desktop/coding/test01

# Create app bundle
mkdir -p "AI Linux Operator"
cp -r dist/backend "AI Linux Operator/"
cp -r electron "AI Linux Operator/"
cp start.sh "AI Linux Operator/"
chmod +x "AI Linux Operator/start.sh"

# Create zip
zip -r "AI Linux Operator.zip" "AI Linux Operator/"
rm -rf "AI Linux Operator"
```

This creates `AI Linux Operator.zip` that users can:
1. Unzip
2. Run `./start.sh`
3. Open `electron/index.html` in browser

## Platform-Specific Notes

### macOS
- The `dist/backend` executable works on macOS (built for x86_64)
- For Apple Silicon (M1/M2/M3), rebuild with `--target-architecture arm64`

### Windows
- Build on Windows or use Wine
- The `.exe` backend is not cross-compilable from macOS
- Recommend building on Windows directly

## Troubleshooting

### Backend won't start
- Check if port 5000 is in use: `lsof -i :5000`
- Kill existing backend: `kill $(lsof -t -i:5000)`

### Cannot connect to SSH
- Ensure SSH server is running on target
- Check firewall settings
- Verify credentials

### OpenAI API errors
- Verify API key is valid
- Check account has credits
- Ensure correct model is selected
