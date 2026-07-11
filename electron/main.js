const { app, BrowserWindow } = require('electron');
const path = require('path');
const { spawn } = require('child_process');
const net = require('net');

let mainWindow;
let backendProcess;
const BACKEND_PORT = 8080;

function getBackendPath() {
  if (app.isPackaged) {
    if (process.platform === 'win32') {
      return path.join(process.resourcesPath, 'backend', 'backend.exe');
    }
    return path.join(process.resourcesPath, 'backend', 'backend');
  }
  if (process.platform === 'win32') {
    return path.join(__dirname, '..', 'dist', 'backend.exe');
  }
  return path.join(__dirname, '..', 'dist', 'backend');
}

function startBackend() {
  const backendPath = getBackendPath();
  const isWindows = process.platform === 'win32';

  backendProcess = spawn(backendPath, [], {
    cwd: app.isPackaged ? process.resourcesPath : path.join(__dirname, '..'),
    stdio: 'pipe',
    detached: false,
    shell: isWindows
  });

  backendProcess.stdout.on('data', (data) => {
    console.log('Backend:', data.toString());
  });

  backendProcess.stderr.on('data', (data) => {
    console.error('Backend:', data.toString());
  });

  backendProcess.on('error', (err) => {
    console.error('Failed to start backend:', err);
  });

  backendProcess.on('exit', (code) => {
    console.log('Backend exited with code:', code);
  });
}

function waitForBackend(port, timeout = 15000) {
  return new Promise((resolve, reject) => {
    const startTime = Date.now();
    const check = () => {
      const socket = new net.Socket();
      socket.setTimeout(1000);
      socket.once('connect', () => {
        socket.destroy();
        resolve();
      });
      socket.once('timeout', () => {
        socket.destroy();
        if (Date.now() - startTime > timeout) {
          reject(new Error('Backend startup timeout'));
        } else {
          setTimeout(check, 500);
        }
      });
      socket.once('error', () => {
        if (Date.now() - startTime > timeout) {
          reject(new Error('Backend startup timeout'));
        } else {
          setTimeout(check, 500);
        }
      });
      socket.connect(port, '127.0.0.1');
    };
    check();
  });
}

function createWindow() {
  mainWindow = new BrowserWindow({
    width: 1280,
    height: 800,
    title: 'AI Linux Operator',
    icon: path.join(__dirname, 'icon.png'),
    webPreferences: {
      nodeIntegration: false,
      contextIsolation: true
    }
  });

  mainWindow.loadFile(path.join(__dirname, 'index.html'));

  mainWindow.on('closed', () => {
    mainWindow = null;
  });

  mainWindow.on('close', () => {
    if (backendProcess) {
      backendProcess.kill();
    }
  });
}

app.whenReady().then(async () => {
  startBackend();

  try {
    await waitForBackend(BACKEND_PORT);
    console.log('Backend is ready');
  } catch (err) {
    console.error('Backend failed to start:', err);
  }

  createWindow();
});

app.on('window-all-closed', () => {
  if (backendProcess) {
    backendProcess.kill();
  }
  app.quit();
});

app.on('activate', () => {
  if (BrowserWindow.getAllWindows().length === 0) {
    createWindow();
  }
});
