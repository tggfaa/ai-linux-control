#!/bin/bash
# Start AI Linux Operator

cd "$(dirname "$0")"

echo "==================================="
echo " AI Linux Operator"
echo "==================================="
echo ""

# Kill any existing backend
lsof -ti:5000 | xargs kill 2>/dev/null || true

# Start backend
echo "Starting backend server..."
./dist/backend &
BACKEND_PID=$!

sleep 2

# Check if backend started
if kill -0 $BACKEND_PID 2>/dev/null; then
    echo "Backend running on http://127.0.0.1:5000"
    echo ""
    echo "Opening application..."
    echo "If browser doesn't open, visit: file://$(pwd)/electron/index.html"
    echo ""
    open electron/index.html 2>/dev/null || echo "Open electron/index.html in your browser"
else
    echo "Failed to start backend"
    exit 1
fi

echo ""
echo "Press Ctrl+C to stop"
trap "kill $BACKEND_PID 2>/dev/null; exit" INT TERM
wait
