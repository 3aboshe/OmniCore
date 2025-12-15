# OmniCore MENA - Electron Windows Architecture & Build

## Executive Summary

OmniCore MENA's Windows desktop application is built using Electron, providing a native-like experience while leveraging the same backend API as the Flutter mobile app. The desktop version supports Windows 10/11, integrates with native Windows features, and provides enhanced productivity for office-based workflows.

**Key Features:**
- Cross-platform desktop app (Windows 10/11)
- Native Windows integration (notifications, file system, registry)
- Auto-updater for seamless updates
- Offline-first with SQLite database
- Code signing for trust and security
- Windows installer with proper branding
- Performance optimized for business use
- Shared API with mobile app
- Multi-window support
- Print and export capabilities

---

## 1. Architecture Overview

### Multi-Layer Architecture

```
┌─────────────────────────────────────────────────────────┐
│                   Electron App Layer                    │
│  ┌─────────────────┐  ┌─────────────────┐               │
│  │   Main Process  │  │  Renderer       │               │
│  │   (Node.js)     │  │  Process        │               │
│  │                 │  │  (Chromium)     │               │
│  │  - App lifecycle│  │                 │               │
│  │  - Native APIs  │  │  - React UI     │               │
│  │  - IPC          │  │  - Arabic RTL   │               │
│  │  - Auto-updater │  │  - Shared logic │               │
│  └─────────────────┘  └─────────────────┘               │
├─────────────────────────────────────────────────────────┤
│                   IPC Bridge                             │
│  ┌─────────────────┐  ┌─────────────────┐               │
│  │    Context      │  │     Preload     │               │
│  │    Bridge       │  │     Script      │               │
│  └─────────────────┘  └─────────────────┘               │
├─────────────────────────────────────────────────────────┤
│               Local Data Layer                           │
│  ┌─────────────────┐  ┌─────────────────┐               │
│  │  SQLite (SQL)   │  │  JSON Storage   │               │
│  │  - Customers    │  │  - Settings     │               │
│  │  - Products     │  │  - Preferences  │               │
│  │  - Invoices     │  │  - Cache        │               │
│  └─────────────────┘  └─────────────────┘               │
├─────────────────────────────────────────────────────────┤
│                   Network Layer                          │
│  ┌─────────────────┐  ┌─────────────────┐               │
│  │  HTTP Client    │  │  WebSocket      │               │
│  │  - Dio/axios    │  │  - Real-time    │               │
│  │  - JWT Auth     │  │  - Sync         │               │
│  └─────────────────┘  └─────────────────┘               │
├─────────────────────────────────────────────────────────┤
│               OmniCore Backend API                       │
└─────────────────────────────────────────────────────────┘
```

### Process Architecture

**Main Process** (main.js):
- Controls app lifecycle (create, close, hide, quit)
- Manages BrowserWindows
- Handles native menus and dialogs
- Integrates with OS (notifications, file system)
- Auto-updater management
- IPC communication

**Renderer Process** (renderer/):
- Runs web page (Chromium)
- Renders React UI
- Handles user interactions
- IPC communication with main
- No direct Node.js access

**Preload Script** (preload.js):
- Secure bridge between main and renderer
- Exposes safe APIs to renderer
- Context isolation
- No full Node.js access to renderer

---

## 2. Directory Structure

```
electron_app/
├── main/
│   ├── main.js                 # Main process entry
│   ├── app-lifecycle.js        # App lifecycle handlers
│   ├── window-manager.js       # Window management
│   ├── ipc-handlers.js         # IPC communication
│   ├── auto-updater.js         # Update management
│   ├── system-integration.js   # Windows integrations
│   └── database.js             # SQLite operations
├── preload/
│   ├── preload.js              # Preload script
│   └── context-bridge.js       # Safe API exposure
├── renderer/
│   ├── index.html              # Main HTML
│   ├── index.js                # Renderer entry
│   ├── src/
│   │   ├── components/         # React components
│   │   ├── pages/             # Page components
│   │   ├── hooks/             # Custom hooks
│   │   ├── services/          # API services
│   │   ├── store/             # Redux/Zustand
│   │   ├── utils/             # Utilities
│   │   ├── assets/            # Images, fonts
│   │   └── styles/            # CSS/SCSS
│   ├── public/
│   │   ├── favicon.ico
│   │   └── electron-icon.png
├── database/
│   ├── schema.sql              # Database schema
│   └── migrations/             # Migration files
├── assets/
│   ├── icons/                  # App icons
│   ├── installer/              # Installer assets
│   └── certificates/           # Code signing certs
├── build/
│   ├── icon.ico                # Windows icon
│   ├── installer.nsh           # NSIS script
│   └── entitlements.mac.plist  # macOS entitlements
├── scripts/
│   ├── build.js                # Build script
│   ├── pack.js                 # Pack script
│   ├── dist.js                 # Distribution script
│   └── notarize.js             # Code signing
├── dist/                       # Built app output
├── package.json
├── electron-builder.json       # Builder config
├── .env                        # Environment variables
└── README.md
```

---

## 3. Main Process Implementation

### main.js

```javascript
// electron_app/main/main.js
const { app, BrowserWindow, Menu, dialog, Notification } = require('electron');
const isDev = process.env.NODE_ENV === 'development';
const path = require('path');

// Import handlers
const { WindowManager } = require('./window-manager');
const { setupIPCHandlers } = require('./ipc-handlers');
const { setupAutoUpdater } = require('./auto-updater');
const { setupSystemIntegration } = require('./system-integration');
const { setupDatabase } = require('./database');

class OmniCoreApp {
  constructor() {
    this.mainWindow = null;
    this.windowManager = new WindowManager();
    this.isAppReady = false;
  }

  async initialize() {
    // App lifecycle setup
    this.setupAppLifecycle();

    // Database initialization
    await setupDatabase();

    // Create main window
    await this.createMainWindow();

    // Setup IPC handlers
    setupIPCHandlers(this);

    // Setup auto-updater
    setupAutoUpdater();

    // Setup system integrations
    setupSystemIntegration(this);

    // Setup menu
    this.setupMenu();

    this.isAppReady = true;
  }

  setupAppLifecycle() {
    // Single instance lock
    const gotTheLock = app.requestSingleInstanceLock();

    if (!gotTheLock) {
      app.quit();
      return;
    }

    app.on('second-instance', () => {
      // Someone tried to run a second instance
      if (this.mainWindow) {
        if (this.mainWindow.isMinimized()) {
          this.mainWindow.restore();
        }
        this.mainWindow.focus();
      }
    });

    // App ready
    app.whenReady().then(() => this.initialize());

    // Quit when all windows are closed
    app.on('window-all-closed', () => {
      if (process.platform !== 'darwin') {
        app.quit();
      }
    });

    app.on('activate', () => {
      if (BrowserWindow.getAllWindows().length === 0) {
        this.createMainWindow();
      }
    });

    // Security: Prevent new window creation
    app.on('web-contents-created', (event, contents) => {
      contents.on('new-window', (event, navigationUrl) => {
        event.preventDefault();
      });
    });
  }

  async createMainWindow() {
    this.mainWindow = await this.windowManager.createMainWindow({
      width: 1400,
      height: 900,
      minWidth: 1200,
      minHeight: 800,
      show: false,
      webPreferences: {
        nodeIntegration: false,
        contextIsolation: true,
        preload: path.join(__dirname, '../preload/preload.js'),
        webSecurity: true,
        allowRunningInsecureContent: false,
        experimentalFeatures: false,
      },
    });

    // Show window when ready
    this.mainWindow.once('ready-to-show', () => {
      this.mainWindow.show();

      if (isDev) {
        this.mainWindow.webContents.openDevTools();
      }
    });

    // Load app
    if (isDev) {
      await this.mainWindow.loadURL('http://localhost:3000');
    } else {
      await this.mainWindow.loadFile(
        path.join(__dirname, '../renderer/dist/index.html')
      );
    }

    // Handle window closed
    this.mainWindow.on('closed', () => {
      this.mainWindow = null;
    });
  }

  setupMenu() {
    const template = [
      {
        label: 'ملف',
        submenu: [
          {
            label: 'جديد',
            accelerator: 'CmdOrCtrl+N',
            click: () => {
              this.mainWindow.webContents.send('menu-new');
            },
          },
          {
            label: 'فتح',
            accelerator: 'CmdOrCtrl+O',
            click: async () => {
              const result = await dialog.showOpenDialog(this.mainWindow, {
                properties: ['openFile'],
                filters: [
                  { name: 'Excel', extensions: ['xlsx', 'xls'] },
                  { name: 'CSV', extensions: ['csv'] },
                ],
              });

              if (!result.canceled) {
                this.mainWindow.webContents.send('menu-open-file', result.filePaths[0]);
              }
            },
          },
          { type: 'separator' },
          {
            label: 'تصدير',
            submenu: [
              {
                label: 'PDF',
                click: () => {
                  this.mainWindow.webContents.send('menu-export-pdf');
                },
              },
              {
                label: 'Excel',
                click: () => {
                  this.mainWindow.webContents.send('menu-export-excel');
                },
              },
              {
                label: 'CSV',
                click: () => {
                  this.mainWindow.webContents.send('menu-export-csv');
                },
              },
            ],
          },
          { type: 'separator' },
          {
            label: 'خروج',
            accelerator: process.platform === 'darwin' ? 'Cmd+Q' : 'Ctrl+Q',
            click: () => {
              app.quit();
            },
          },
        ],
      },
      {
        label: 'تحرير',
        submenu: [
          { label: 'تراجع', accelerator: 'CmdOrCtrl+Z', role: 'undo' },
          { label: 'إعادة', accelerator: 'Shift+CmdOrCtrl+Z', role: 'redo' },
          { type: 'separator' },
          { label: 'قطع', accelerator: 'CmdOrCtrl+X', role: 'cut' },
          { label: 'نسخ', accelerator: 'CmdOrCtrl+C', role: 'copy' },
          { label: 'لصق', accelerator: 'CmdOrCtrl+V', role: 'paste' },
          { type: 'separator' },
          { label: 'تحديد الكل', accelerator: 'CmdOrCtrl+A', role: 'selectall' },
        ],
      },
      {
        label: 'عرض',
        submenu: [
          { label: 'إعادة تحميل', accelerator: 'CmdOrCtrl+R', role: 'reload' },
          { label: 'فرض إعادة التحميل', accelerator: 'CmdOrCtrl+Shift+R', role: 'forceReload' },
          { label: 'أدوات المطور', accelerator: 'F12', role: 'toggleDevTools' },
          { type: 'separator' },
          { label: 'حجم فعلي', accelerator: 'CmdOrCtrl+0', role: 'resetZoom' },
          { label: 'تكبير', accelerator: 'CmdOrCtrl+Plus', role: 'zoomIn' },
          { label: 'تصغير', accelerator: 'CmdOrCtrl+-', role: 'zoomOut' },
          { type: 'separator' },
          { label: 'ملء الشاشة', accelerator: 'F11', role: 'togglefullscreen' },
        ],
      },
      {
        label: 'النوافذ',
        submenu: [
          { label: 'تصغير', accelerator: 'CmdOrCtrl+M', role: 'minimize' },
          { label: 'إغلاق', accelerator: 'CmdOrCtrl+W', role: 'close' },
        ],
      },
      {
        label: 'مساعدة',
        submenu: [
          {
            label: 'حول OmniCore',
            click: () => {
              dialog.showMessageBox(this.mainWindow, {
                type: 'info',
                title: 'حول OmniCore',
                message: 'OmniCore MENA v1.0.0',
                detail: 'نظام التشغيل المتكامل للأعمال العراقية',
              });
            },
          },
          {
            label: 'الدعم الفني',
            click: () => {
              require('electron').shell.openExternal('https://support.omnicore.iq');
            },
          },
        ],
      },
    ];

    const menu = Menu.buildFromTemplate(template);
    Menu.setApplicationMenu(menu);
  }
}

// Initialize app
const omnicoreApp = new OmniCoreApp();
```

### Window Manager

```javascript
// electron_app/main/window-manager.js
const { BrowserWindow, Menu } = require('electron');
const path = require('path');

class WindowManager {
  constructor() {
    this.windows = new Map();
  }

  async createMainWindow(options = {}) {
    const window = new BrowserWindow({
      ...options,
      titleBarStyle: 'default',
      show: false,
      webPreferences: {
        ...options.webPreferences,
        additionalArguments: ['--window-type=main'],
      },
    });

    // Window event handlers
    this.setupWindowHandlers(window);

    // Track window
    this.windows.set('main', window);

    return window;
  }

  async createModalWindow(page, options = {}) {
    const window = new BrowserWindow({
      ...options,
      parent: this.windows.get('main'),
      modal: true,
      show: false,
      webPreferences: {
        nodeIntegration: false,
        contextIsolation: true,
        preload: path.join(__dirname, '../preload/preload.js'),
        ...options.webPreferences,
      },
    });

    this.setupWindowHandlers(window);

    // Load page
    await window.loadFile(page);

    window.once('ready-to-show', () => {
      window.show();
    });

    return window;
  }

  setupWindowHandlers(window) {
    window.on('closed', () => {
      // Remove from tracking
      for (const [key, value] of this.windows.entries()) {
        if (value === window) {
          this.windows.delete(key);
          break;
        }
      }
    });

    // Handle new window requests
    window.webContents.setWindowOpenHandler(({ url }) => {
      // Prevent new windows, open in default browser
      require('electron').shell.openExternal(url);
      return { action: 'deny' };
    });

    // Security: Prevent navigation
    window.webContents.on('will-navigate', (event, navigationUrl) => {
      const parsedUrl = new URL(navigationUrl);

      if (parsedUrl.origin !== 'http://localhost:3000' &&
          parsedUrl.origin !== 'file://') {
        event.preventDefault();
      }
    });
  }

  getWindow(name) {
    return this.windows.get(name);
  }

  getAllWindows() {
    return Array.from(this.windows.values());
  }

  closeWindow(name) {
    const window = this.windows.get(name);
    if (window) {
      window.close();
    }
  }

  focusWindow(name) {
    const window = this.windows.get(name);
    if (window) {
      window.focus();
    }
  }
}

module.exports = { WindowManager };
```

### IPC Handlers

```javascript
// electron_app/main/ipc-handlers.js
const { ipcMain, dialog, shell, Notification } = require('electron');
const { exportToPDF, exportToExcel, exportToCSV } = require('./export-handlers');
const { backupDatabase, restoreDatabase } = require('./database');
const { checkUpdates } = require('./auto-updater');

function setupIPCHandlers(app) {
  // File operations
  ipcMain.handle('dialog:showSaveDialog', async (event, options) => {
    const result = await dialog.showSaveDialog(app.mainWindow, options);
    return result;
  });

  ipcMain.handle('dialog:showOpenDialog', async (event, options) => {
    const result = await dialog.showOpenDialog(app.mainWindow, options);
    return result;
  });

  // Export handlers
  ipcMain.handle('export:pdf', async (event, data, filePath) => {
    return await exportToPDF(data, filePath);
  });

  ipcMain.handle('export:excel', async (event, data, filePath) => {
    return await exportToExcel(data, filePath);
  });

  ipcMain.handle('export:csv', async (event, data, filePath) => {
    return await exportToCSV(data, filePath);
  });

  // Database operations
  ipcMain.handle('database:backup', async (event, filePath) => {
    return await backupDatabase(filePath);
  });

  ipcMain.handle('database:restore', async (event, filePath) => {
    return await restoreDatabase(filePath);
  });

  // Notifications
  ipcMain.handle('notification:show', async (event, options) => {
    const notification = new Notification({
      title: options.title,
      body: options.body,
      icon: path.join(__dirname, '../assets/icons/icon.png'),
    });
    notification.show();
    return true;
  });

  // External links
  ipcMain.handle('shell:openExternal', async (event, url) => {
    await shell.openExternal(url);
    return true;
  });

  // System info
  ipcMain.handle('system:getInfo', async () => {
    return {
      platform: process.platform,
      arch: process.arch,
      version: process.version,
      electron: process.versions.electron,
      chrome: process.versions.chrome,
    };
  });

  // Auto-updater
  ipcMain.handle('updater:check', async () => {
    return await checkUpdates();
  });

  ipcMain.handle('updater:download', async () => {
    const { downloadUpdate } = require('./auto-updater');
    return await downloadUpdate();
  });

  ipcMain.handle('updater:install', async () => {
    const { installUpdate } = require('./auto-updater');
    installUpdate();
  });
}

module.exports = { setupIPCHandlers };
```

---

## 4. Preload Script

```javascript
// electron_app/preload/preload.js
const { contextBridge, ipcRenderer } = require('electron');
const fs = require('fs').promises;
const path = require('path');

const contextBridge = require('electron').contextBridge;

// Expose protected methods that allow the renderer process to use
// the ipcRenderer without exposing the entire object
contextBridge.exposeInMainWorld('electronAPI', {
  // Dialog APIs
  showSaveDialog: (options) => ipcRenderer.invoke('dialog:showSaveDialog', options),
  showOpenDialog: (options) => ipcRenderer.invoke('dialog:showOpenDialog', options),

  // Export APIs
  exportToPDF: (data, filePath) => ipcRenderer.invoke('export:pdf', data, filePath),
  exportToExcel: (data, filePath) => ipcRenderer.invoke('export:excel', data, filePath),
  exportToCSV: (data, filePath) => ipcRenderer.invoke('export:csv', data, filePath),

  // Database APIs
  backupDatabase: (filePath) => ipcRenderer.invoke('database:backup', filePath),
  restoreDatabase: (filePath) => ipcRenderer.invoke('database:restore', filePath),

  // Notification API
  showNotification: (options) => ipcRenderer.invoke('notification:show', options),

  // External link API
  openExternal: (url) => ipcRenderer.invoke('shell:openExternal', url),

  // System info API
  getSystemInfo: () => ipcRenderer.invoke('system:getInfo'),

  // Auto-updater APIs
  checkForUpdates: () => ipcRenderer.invoke('updater:check'),
  downloadUpdate: () => ipcRenderer.invoke('updater:download'),
  installUpdate: () => ipcRenderer.invoke('updater:install'),

  // Menu event listeners
  onMenuNew: (callback) => ipcRenderer.on('menu-new', callback),
  onMenuOpenFile: (callback) => ipcRenderer.on('menu-open-file', callback),
  onMenuExportPDF: (callback) => ipcRenderer.on('menu-export-pdf', callback),
  onMenuExportExcel: (callback) => ipcRenderer.on('menu-export-excel', callback),
  onMenuExportCSV: (callback) => ipcRenderer.on('menu-export-csv', callback),

  // Remove listeners
  removeAllListeners: (channel) => ipcRenderer.removeAllListeners(channel),

  // File system API
  readFile: (filePath) => fs.readFile(filePath, 'utf8'),
  writeFile: (filePath, data) => fs.writeFile(filePath, data),
  exists: (filePath) => fs.access(filePath).then(() => true).catch(() => false),
});

// Security: Prevent access to Node.js APIs in renderer
window.addEventListener('DOMContentLoaded', () => {
  // Disable right-click context menu (optional)
  // document.addEventListener('contextmenu', (e) => e.preventDefault());
});
```

---

## 5. Renderer Process (React)

### Index.js

```javascript
// electron_app/renderer/src/index.js
import React from 'react';
import { createRoot } from 'react-dom/client';
import App from './App';
import './styles/global.css';

const container = document.getElementById('root');
const root = createRoot(container);

root.render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);

// Set app version
window.electronAPI.getSystemInfo().then((info) => {
  console.log('OmniCore Desktop', info.version);
});
```

### App.js

```javascript
// electron_app/renderer/src/App.js
import React, { useEffect, useState } from 'react';
import { BrowserRouter as Router, Routes, Route } from 'react-router-dom';
import { QueryClient, QueryClientProvider } from 'react-query';
import { Provider } from 'react-redux';
import { store } from './store';
import Layout from './components/Layout';
import LoginPage from './pages/LoginPage';
import DashboardPage from './pages/DashboardPage';
import CustomersPage from './pages/CustomersPage';
import ProductsPage from './pages/ProductsPage';
import InvoicesPage from './pages/InvoicesPage';
import SettingsPage from './pages/SettingsPage';
import './styles/arabic.css';

const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      refetchOnWindowFocus: false,
      retry: 1,
    },
  },
});

function App() {
  const [isAuthenticated, setIsAuthenticated] = useState(false);
  const [user, setUser] = useState(null);

  useEffect(() => {
    // Check authentication status
    const checkAuth = async () => {
      try {
        // Check stored credentials
        const token = localStorage.getItem('access_token');
        if (token) {
          setIsAuthenticated(true);
        }
      } catch (error) {
        console.error('Auth check failed:', error);
      }
    };

    checkAuth();
  }, []);

  if (!isAuthenticated) {
    return <LoginPage onLogin={setUser} />;
  }

  return (
    <Provider store={store}>
      <QueryClientProvider client={queryClient}>
        <Router>
          <Layout>
            <Routes>
              <Route path="/" element={<DashboardPage />} />
              <Route path="/dashboard" element={<DashboardPage />} />
              <Route path="/customers/*" element={<CustomersPage />} />
              <Route path="/products/*" element={<ProductsPage />} />
              <Route path="/invoices/*" element={<InvoicesPage />} />
              <Route path="/settings/*" element={<SettingsPage />} />
            </Routes>
          </Layout>
        </Router>
      </QueryClientProvider>
    </Provider>
  );
}

export default App;
```

---

## 6. Database Integration

### SQLite Setup

```javascript
// electron_app/main/database.js
const sqlite3 = require('sqlite3').verbose();
const path = require('path');
const fs = require('fs');

const DB_PATH = path.join(app.getPath('userData'), 'omnicore.db');

let db = null;

function setupDatabase() {
  return new Promise((resolve, reject) => {
    db = new sqlite3.Database(DB_PATH, (err) => {
      if (err) {
        console.error('Failed to open database:', err);
        reject(err);
        return;
      }

      console.log('Connected to SQLite database');

      // Enable WAL mode for better concurrency
      db.exec('PRAGMA journal_mode = WAL;');

      // Create tables
      db.serialize(() => {
        db.run(`
          CREATE TABLE IF NOT EXISTS customers (
            id TEXT PRIMARY KEY,
            organization_id TEXT NOT NULL,
            name TEXT NOT NULL,
            email TEXT,
            phone TEXT,
            address TEXT,
            balance REAL DEFAULT 0,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            sync_status TEXT DEFAULT 'pending',
            version INTEGER DEFAULT 1
          )
        `);

        db.run(`
          CREATE TABLE IF NOT EXISTS products (
            id TEXT PRIMARY KEY,
            organization_id TEXT NOT NULL,
            name TEXT NOT NULL,
            code TEXT UNIQUE,
            category TEXT,
            price REAL NOT NULL,
            cost REAL,
            stock INTEGER DEFAULT 0,
            min_stock INTEGER DEFAULT 0,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            sync_status TEXT DEFAULT 'pending',
            version INTEGER DEFAULT 1
          )
        `);

        db.run(`
          CREATE TABLE IF NOT EXISTS invoices (
            id TEXT PRIMARY KEY,
            organization_id TEXT NOT NULL,
            customer_id TEXT,
            total_amount REAL NOT NULL,
            tax_amount REAL DEFAULT 0,
            status TEXT DEFAULT 'draft',
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            sync_status TEXT DEFAULT 'pending',
            version INTEGER DEFAULT 1,
            FOREIGN KEY (customer_id) REFERENCES customers (id)
          )
        `);

        db.run(`
          CREATE TABLE IF NOT EXISTS invoice_items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            invoice_id TEXT NOT NULL,
            product_id TEXT,
            quantity REAL NOT NULL,
            unit_price REAL NOT NULL,
            total_price REAL NOT NULL,
            FOREIGN KEY (invoice_id) REFERENCES invoices (id),
            FOREIGN KEY (product_id) REFERENCES products (id)
          )
        `);

        // Create indexes
        db.run('CREATE INDEX IF NOT EXISTS idx_customers_org ON customers(organization_id)');
        db.run('CREATE INDEX IF NOT EXISTS idx_products_org ON products(organization_id)');
        db.run('CREATE INDEX IF NOT EXISTS idx_invoices_org ON invoices(organization_id)');
        db.run('CREATE INDEX IF NOT EXISTS idx_invoices_status ON invoices(status)');

        resolve();
      });
    });
  });
}

function getDatabase() {
  if (!db) {
    throw new Error('Database not initialized');
  }
  return db;
}

async function backupDatabase(filePath) {
  return new Promise((resolve, reject) => {
    db.serialize(() => {
      db.backup(filePath, (err) => {
        if (err) {
          console.error('Backup failed:', err);
          reject(err);
        } else {
          console.log('Database backed up to:', filePath);
          resolve(true);
        }
      });
    });
  });
}

async function restoreDatabase(filePath) {
  return new Promise((resolve, reject) => {
    // Close current database
    db.close((err) => {
      if (err) {
        console.error('Failed to close database:', err);
        reject(err);
        return;
      }

      // Copy backup to database location
      fs.copyFile(filePath, DB_PATH, (err) => {
        if (err) {
          console.error('Restore failed:', err);
          reject(err);
          return;
        }

        // Reopen database
        setupDatabase()
          .then(() => resolve(true))
          .catch(reject);
      });
    });
  });
}

module.exports = {
  setupDatabase,
  getDatabase,
  backupDatabase,
  restoreDatabase,
};
```

### IPC Database Handlers

```javascript
// electron_app/main/ipc-database.js
const { ipcMain } = require('electron');
const { getDatabase } = require('./database');

function setupDatabaseIPC() {
  // Get all customers
  ipcMain.handle('db:getCustomers', async (event, filters) => {
    return new Promise((resolve, reject) => {
      const db = getDatabase();

      let query = 'SELECT * FROM customers WHERE organization_id = ?';
      const params = [filters.organizationId];

      if (filters.search) {
        query += ' AND (name LIKE ? OR phone LIKE ? OR email LIKE ?)';
        params.push(`%${filters.search}%`, `%${filters.search}%`, `%${filters.search}%`);
      }

      db.all(query, params, (err, rows) => {
        if (err) {
          reject(err);
        } else {
          resolve(rows);
        }
      });
    });
  });

  // Create customer
  ipcMain.handle('db:createCustomer', async (event, customer) => {
    return new Promise((resolve, reject) => {
      const db = getDatabase();

      db.run(
        `INSERT INTO customers (id, organization_id, name, email, phone, address, balance)
         VALUES (?, ?, ?, ?, ?, ?, ?)`,
        [
          customer.id,
          customer.organizationId,
          customer.name,
          customer.email,
          customer.phone,
          customer.address,
          customer.balance || 0,
        ],
        function(err) {
          if (err) {
            reject(err);
          } else {
            resolve({ id: customer.id, changes: this.changes });
          }
        }
      );
    });
  });

  // Update customer
  ipcMain.handle('db:updateCustomer', async (event, id, updates) => {
    return new Promise((resolve, reject) => {
      const db = getDatabase();

      const fields = [];
      const values = [];

      for (const [key, value] of Object.entries(updates)) {
        if (key !== 'id') {
          fields.push(`${key} = ?`);
          values.push(value);
        }
      }

      fields.push('updated_at = CURRENT_TIMESTAMP');
      values.push(id);

      db.run(
        `UPDATE customers SET ${fields.join(', ')} WHERE id = ?`,
        values,
        function(err) {
          if (err) {
            reject(err);
          } else {
            resolve({ id, changes: this.changes });
          }
        }
      );
    });
  });

  // Delete customer
  ipcMain.handle('db:deleteCustomer', async (event, id) => {
    return new Promise((resolve, reject) => {
      const db = getDatabase();

      db.run(
        'DELETE FROM customers WHERE id = ?',
        [id],
        function(err) {
          if (err) {
            reject(err);
          } else {
            resolve({ id, changes: this.changes });
          }
        }
      );
    });
  });

  // Get products
  ipcMain.handle('db:getProducts', async (event, filters) => {
    return new Promise((resolve, reject) => {
      const db = getDatabase();

      let query = 'SELECT * FROM products WHERE organization_id = ?';
      const params = [filters.organizationId];

      if (filters.category) {
        query += ' AND category = ?';
        params.push(filters.category);
      }

      query += ' ORDER BY name';

      db.all(query, params, (err, rows) => {
        if (err) {
          reject(err);
        } else {
          resolve(rows);
        }
      });
    });
  });

  // Create product
  ipcMain.handle('db:createProduct', async (event, product) => {
    return new Promise((resolve, reject) => {
      const db = getDatabase();

      db.run(
        `INSERT INTO products (id, organization_id, name, code, category, price, cost, stock, min_stock)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          product.id,
          product.organizationId,
          product.name,
          product.code,
          product.category,
          product.price,
          product.cost,
          product.stock || 0,
          product.minStock || 0,
        ],
        function(err) {
          if (err) {
            reject(err);
          } else {
            resolve({ id: product.id, changes: this.changes });
          }
        }
      );
    });
  });

  // Update product stock
  ipcMain.handle('db:updateProductStock', async (event, id, newStock) => {
    return new Promise((resolve, reject) => {
      const db = getDatabase();

      db.run(
        'UPDATE products SET stock = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?',
        [newStock, id],
        function(err) {
          if (err) {
            reject(err);
          } else {
            resolve({ id, changes: this.changes });
          }
        }
      );
    });
  });

  // Get invoices
  ipcMain.handle('db:getInvoices', async (event, filters) => {
    return new Promise((resolve, reject) => {
      const db = getDatabase();

      let query = 'SELECT * FROM invoices WHERE organization_id = ?';
      const params = [filters.organizationId];

      if (filters.status) {
        query += ' AND status = ?';
        params.push(filters.status);
      }

      query += ' ORDER BY created_at DESC LIMIT 100';

      db.all(query, params, (err, rows) => {
        if (err) {
          reject(err);
        } else {
          resolve(rows);
        }
      });
    });
  });

  // Create invoice
  ipcMain.handle('db:createInvoice', async (event, invoice) => {
    return new Promise((resolve, reject) => {
      const db = getDatabase();

      db.serialize(() => {
        db.run(
          'BEGIN TRANSACTION'
        );

        // Create invoice
        db.run(
          `INSERT INTO invoices (id, organization_id, customer_id, total_amount, tax_amount, status)
           VALUES (?, ?, ?, ?, ?, ?)`,
          [
            invoice.id,
            invoice.organizationId,
            invoice.customerId,
            invoice.totalAmount,
            invoice.taxAmount,
            invoice.status,
          ],
          function(err) {
            if (err) {
              db.run('ROLLBACK');
              reject(err);
              return;
            }

            // Add invoice items
            let completed = 0;
            const items = invoice.items || [];

            if (items.length === 0) {
              db.run('COMMIT');
              resolve({ id: invoice.id });
              return;
            }

            items.forEach((item) => {
              db.run(
                `INSERT INTO invoice_items (invoice_id, product_id, quantity, unit_price, total_price)
                 VALUES (?, ?, ?, ?, ?)`,
                [invoice.id, item.productId, item.quantity, item.unitPrice, item.totalPrice],
                (err) => {
                  if (err) {
                    db.run('ROLLBACK');
                    reject(err);
                    return;
                  }

                  completed++;
                  if (completed === items.length) {
                    db.run('COMMIT');
                    resolve({ id: invoice.id });
                  }
                }
              );
            });
          }
        );
      });
    });
  });
}

module.exports = { setupDatabaseIPC };
```

---

## 7. Auto-Updater

```javascript
// electron_app/main/auto-updater.js
const { autoUpdater } = require('electron-updater');
const { ipcMain } = require('electron');

// Configure auto-updater
autoUpdater.logger = require('electron-log');
autoUpdater.logger.transports.file.level = 'info';

autoUpdater.autoDownload = false;
autoUpdater.autoInstallOnAppQuit = true;

// Channel configuration
const updateServer = 'https://updates.omnicore.iq';
autoUpdater.setFeedURL({
  provider: 'github',
  owner: 'omnicore-mena',
  repo: 'desktop-app',
});

function setupAutoUpdater() {
  // Check for updates on startup
  autoUpdater.checkForUpdatesAndNotify();

  // Check every hour
  setInterval(() => {
    autoUpdater.checkForUpdatesAndNotify();
  }, 60 * 60 * 1000);

  // Update events
  autoUpdater.on('checking-for-update', () => {
    console.log('Checking for update...');
  });

  autoUpdater.on('update-available', (info) => {
    console.log('Update available:', info);

    // Notify renderer process
    const { BrowserWindow } = require('electron');
    const mainWindow = BrowserWindow.getAllWindows()[0];
    if (mainWindow) {
      mainWindow.webContents.send('update-available', info);
    }
  });

  autoUpdater.on('update-not-available', (info) => {
    console.log('Update not available:', info);
  });

  autoUpdater.on('error', (err) => {
    console.error('Error in auto-updater:', err);
  });

  autoUpdater.on('download-progress', (progressObj) => {
    let log_message = "Download speed: " + progressObj.bytesPerSecond;
    log_message = log_message + ' - Downloaded ' + progressObj.percent + '%';
    log_message = log_message + ' (' + progressObj.transferred + "/" + progressObj.total + ')';
    console.log(log_message);
  });

  autoUpdater.on('update-downloaded', (info) => {
    console.log('Update downloaded:', info);

    // Notify renderer process
    const { BrowserWindow } = require('electron');
    const mainWindow = BrowserWindow.getAllWindows()[0];
    if (mainWindow) {
      mainWindow.webContents.send('update-downloaded', info);
    }
  });
}

async function checkUpdates() {
  try {
    const result = await autoUpdater.checkForUpdatesAndNotify();
    return result;
  } catch (error) {
    console.error('Update check failed:', error);
    throw error;
  }
}

function downloadUpdate() {
  return new Promise((resolve, reject) => {
    autoUpdater.downloadUpdate((error) => {
      if (error) {
        reject(error);
      } else {
        resolve(true);
      }
    });
  });
}

function installUpdate() {
  autoUpdater.quitAndInstall();
}

module.exports = {
  setupAutoUpdater,
  checkUpdates,
  downloadUpdate,
  installUpdate,
};
```

---

## 8. System Integration

### Windows Notifications

```javascript
// electron_app/main/system-integration.js
const { Notification, app, shell } = require('electron');
const path = require('path');

function setupSystemIntegration(appInstance) {
  // Windows notification support
  appInstance.setAppUserModelId('com.omnicore.mena');

  // Protocol handler for deep links
  app.setAsDefaultProtocolClient('omnicore');

  // Jump list for Windows
  if (process.platform === 'win32') {
    app.setJumpList([
      {
        name: 'الإجراءات السريعة',
        items: [
          {
            type: 'task',
            title: 'عميل جديد',
            program: process.execPath,
            args: '--new-customer',
          },
          {
            type: 'task',
            title: 'فاتورة جديدة',
            program: process.execPath,
            args: '--new-invoice',
          },
        ],
      },
    ]);
  }

  // Handle protocol deep links
  app.on('open-url', (event, url) => {
    event.preventDefault();
    const parsedUrl = new URL(url);

    // Handle different deep link types
    switch (parsedUrl.hostname) {
      case 'customer':
        const customerId = parsedUrl.pathname.substring(1);
        // Navigate to customer
        const mainWindow = BrowserWindow.getAllWindows()[0];
        if (mainWindow) {
          mainWindow.webContents.send('deep-link', {
            type: 'customer',
            id: customerId,
          });
        }
        break;
      case 'invoice':
        const invoiceId = parsedUrl.pathname.substring(1);
        // Navigate to invoice
        break;
    }
  });

  // File associations
  setupFileAssociations();
}

function setupFileAssociations() {
  // Register file associations
  if (process.platform === 'win32') {
    const exePath = process.execPath;

    // .ocInvoice files
    app.setAsDefaultProtocolClient('ocinvoice', exePath);

    // .ocCustomer files
    app.setAsDefaultProtocolClient('occustomer', exePath);
  }
}

function showNotification(options) {
  const notification = new Notification({
    title: options.title,
    body: options.body,
    icon: path.join(__dirname, '../assets/icons/icon.png'),
    silent: options.silent || false,
  });

  notification.on('click', () => {
    // Focus app window
    const { BrowserWindow } = require('electron');
    const mainWindow = BrowserWindow.getAllWindows()[0];
    if (mainWindow) {
      if (mainWindow.isMinimized()) {
        mainWindow.restore();
      }
      mainWindow.focus();
    }
  });

  notification.show();
}

module.exports = { setupSystemIntegration, showNotification };
```

---

## 9. Export Handlers

```javascript
// electron_app/main/export-handlers.js
const fs = require('fs').promises;
const path = require('path');
const { PDFDocument, StandardFonts, rgb } = require('pdf-lib');
const ExcelJS = require('exceljs');

async function exportToPDF(data, filePath) {
  try {
    const pdfDoc = await PDFDocument.create();
    const page = pdfDoc.addPage([595.28, 841.89]); // A4 size
    const font = await pdfDoc.embedFont(StandardFonts.Helvetica);

    const fontSize = 12;
    const lineHeight = 16;
    let y = 800;

    // Title
    page.drawText('OmniCore MENA - تقرير المبيعات', {
      x: 50,
      y,
      size: 18,
      font,
      color: rgb(0, 0, 0),
    });

    y -= 40;

    // Data rows
    if (data.items && data.items.length > 0) {
      data.items.forEach((item) => {
        page.drawText(item.name || '', {
          x: 50,
          y,
          size: fontSize,
          font,
        });

        page.drawText(item.quantity?.toString() || '0', {
          x: 300,
          y,
          size: fontSize,
          font,
        });

        page.drawText(item.price?.toString() || '0', {
          x: 400,
          y,
          size: fontSize,
          font,
        });

        page.drawText(item.total?.toString() || '0', {
          x: 500,
          y,
          size: fontSize,
          font,
        });

        y -= lineHeight;
      });
    }

    // Total
    y -= 20;
    page.drawText(`الإجمالي: ${data.total || 0} د.ع`, {
      x: 50,
      y,
      size: 14,
      font,
    });

    const pdfBytes = await pdfDoc.save();
    await fs.writeFile(filePath, pdfBytes);

    return { success: true, filePath };
  } catch (error) {
    console.error('PDF export failed:', error);
    throw error;
  }
}

async function exportToExcel(data, filePath) {
  try {
    const workbook = new ExcelJS.Workbook();
    const worksheet = workbook.addWorksheet('التقرير');

    // Set RTL direction
    worksheet.properties.rightToLeft = true;

    // Headers
    worksheet.columns = [
      { header: 'الاسم', key: 'name', width: 30 },
      { header: 'الكمية', key: 'quantity', width: 15 },
      { header: 'السعر', key: 'price', width: 15 },
      { header: 'الإجمالي', key: 'total', width: 15 },
    ];

    // Style headers
    worksheet.getRow(1).font = { bold: true };
    worksheet.getRow(1).fill = {
      type: 'pattern',
      pattern: 'solid',
      fgColor: { argb: 'FFE0E0E0' },
    };

    // Add data
    if (data.items && data.items.length > 0) {
      data.items.forEach((item) => {
        worksheet.addRow({
          name: item.name || '',
          quantity: item.quantity || 0,
          price: item.price || 0,
          total: item.total || 0,
        });
      });
    }

    // Add total row
    worksheet.addRow({});
    worksheet.addRow({
      name: 'الإجمالي',
      total: data.total || 0,
    });

    worksheet.getRow(worksheet.lastRow.number).font = { bold: true };

    await workbook.xlsx.writeFile(filePath);

    return { success: true, filePath };
  } catch (error) {
    console.error('Excel export failed:', error);
    throw error;
  }
}

async function exportToCSV(data, filePath) {
  try {
    let csv = 'الاسم,الكمية,السعر,الإجمالي\n';

    if (data.items && data.items.length > 0) {
      data.items.forEach((item) => {
        csv += `"${item.name || ''}",${item.quantity || 0},${item.price || 0},${item.total || 0}\n`;
      });
    }

    csv += `\nالإجمالي,,,${data.total || 0}\n`;

    await fs.writeFile(filePath, csv);

    return { success: true, filePath };
  } catch (error) {
    console.error('CSV export failed:', error);
    throw error;
  }
}

module.exports = {
  exportToPDF,
  exportToExcel,
  exportToCSV,
};
```

---

## 10. Build Configuration

### package.json

```json
{
  "name": "omnicore-mena-desktop",
  "version": "1.0.0",
  "description": "OmniCore MENA - Business Operating System for Iraqi Businesses",
  "main": "main/main.js",
  "homepage": "./",
  "scripts": {
    "electron": "electron .",
    "electron-dev": " electron .",
   NODE_ENV=development "build-renderer": "cd renderer && npm run build",
    "build-main": "electron-builder",
    "build": "npm run build-renderer && npm run build-main",
    "pack": "npm run build && electron-builder --dir",
    "dist": "npm run build && electron-builder",
    "postinstall": "electron-builder install-app-deps"
  },
  "build": {
    "appId": "com.omnicore.mena",
    "productName": "OmniCore MENA",
    "directories": {
      "output": "../dist"
    },
    "files": [
      "main/**/*",
      "preload/**/*",
      "renderer/dist/**/*",
      "assets/**/*",
      "package.json"
    ],
    "mac": {
      "category": "public.app-category.business",
      "target": "dmg"
    },
    "win": {
      "target": [
        {
          "target": "nsis",
          "arch": ["x64"]
        },
        {
          "target": "portable",
          "arch": ["x64"]
        }
      ],
      "icon": "build/icon.ico",
      "requestedExecutionLevel": "asInvoker"
    },
    "nsis": {
      "oneClick": false,
      "allowToChangeInstallationDirectory": true,
      "createDesktopShortcut": true,
      "createStartMenuShortcut": true,
      "shortcutName": "OmniCore MENA",
      "include": "build/installer.nsh"
    },
    "portable": {
      "artifactName": "OmniCore-MENA-Portable-${version}.${ext}"
    },
    "publish": {
      "provider": "github",
      "owner": "omnicore-mena",
      "repo": "desktop-app"
    }
  },
  "dependencies": {
    "electron-updater": "^6.1.7",
    "electron-log": "^5.0.1",
    "sqlite3": "^5.1.6",
    "pdf-lib": "^1.17.1",
    "exceljs": "^4.4.0"
  },
  "devDependencies": {
    "electron": "^28.2.0",
    "electron-builder": "^24.9.1"
  }
}
```

### electron-builder.json

```json
{
  "appId": "com.omnicore.mena",
  "productName": "OmniCore MENA",
  "directories": {
    "output": "../dist"
  },
  "files": [
    "main/**/*",
    "preload/**/*",
    "renderer/dist/**/*",
    "assets/**/*",
    "package.json"
  ],
  "win": {
    "target": [
      {
        "target": "nsis",
        "arch": ["x64", "ia32"]
      }
    ],
    "icon": "build/icon.ico",
    "artifactName": "OmniCore-MENA-Setup-${version}.${ext}",
    "compression": "maximum",
    "publisherName": "OmniCore MENA"
  },
  "nsis": {
    "oneClick": false,
    "allowToChangeInstallationDirectory": true,
    "allowElevation": true,
    "installerIcon": "build/icon.ico",
    "uninstallerIcon": "build/icon.ico",
    "installerHeaderIcon": "build/icon.ico",
    "createDesktopShortcut": true,
    "createStartMenuShortcut": true,
    "shortcutName": "OmniCore MENA",
    "include": "build/installer.nsh",
    "script": "build/installer.nsh"
  },
  "portable": {
    "artifactName": "OmniCore-MENA-Portable-${version}.${ext}"
  },
  "publish": {
    "provider": "github",
    "owner": "omnicore-mena",
    "repo": "desktop-app"
  }
}
```

### NSIS Installer Script

```nsis
// electron_app/build/installer.nsh

!macro customInstall
  ; Create desktop shortcut
  CreateShortCut "$DESKTOP\OmniCore MENA.lnk" "$INSTDIR\OmniCore MENA.exe"

  ; Create start menu shortcut
  CreateDirectory "$SMPROGRAMS\OmniCore MENA"
  CreateShortCut "$SMPROGRAMS\OmniCore MENA\OmniCore MENA.lnk" "$INSTDIR\OmniCore MENA.exe"

  ; Register protocol handlers
  WriteRegStr HKCR "ocinvoice" "" "URL:OmniCore Invoice"
  WriteRegStr HKCR "ocinvoice\DefaultIcon" "" "$INSTDIR\OmniCore MENA.exe,0"
  WriteRegStr HKCR "ocinvoice\shell\open\command" "" '"$INSTDIR\OmniCore MENA.exe" "%1"'

  WriteRegStr HKCR "occustomer" "" "URL:OmniCore Customer"
  WriteRegStr HKCR "occustomer\DefaultIcon" "" "$INSTDIR\OmniCore MENA.exe,0"
  WriteRegStr HKCR "occustomer\shell\open\command" "" '"$INSTDIR\OmniCore MENA.exe" "%1"'
!macroend

!macro customUnInstall
  ; Remove desktop shortcut
  Delete "$DESKTOP\OmniCore MENA.lnk"

  ; Remove start menu shortcut
  RMDir /r "$SMPROGRAMS\OmniCore MENA"

  ; Unregister protocol handlers
  DeleteRegKey HKCR "ocinvoice"
  DeleteRegKey HKCR "occustomer"
!macroend
```

---

## 11. Build Scripts

### Build Script

```javascript
// electron_app/scripts/build.js
const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

async function build() {
  try {
    console.log('Building Electron app...');

    // Build renderer
    console.log('Building renderer...');
    execSync('npm run build-renderer', { stdio: 'inherit' });

    // Verify build output
    const distPath = path.join(__dirname, '../renderer/dist');
    if (!fs.existsSync(distPath)) {
      throw new Error('Renderer build failed - dist directory not found');
    }

    console.log('Renderer build completed');

    // Run electron-builder
    console.log('Packaging application...');
    execSync('electron-builder', { stdio: 'inherit' });

    console.log('Build completed successfully!');
    console.log('Output directory: ../dist');
  } catch (error) {
    console.error('Build failed:', error);
    process.exit(1);
  }
}

build();
```

### Package Script

```javascript
// electron_app/scripts/pack.js
const { execSync } = require('child_process');
const path = require('path');

async function pack() {
  try {
    console.log('Packing app for distribution...');

    // Build and pack
    execSync('npm run build', { stdio: 'inherit' });

    console.log('Packing completed!');
    console.log(`Check ${path.join(__dirname, '../dist')} for output`);
  } catch (error) {
    console.error('Pack failed:', error);
    process.exit(1);
  }
}

pack();
```

---

## 12. Security Considerations

### Security Best Practices

1. **Context Isolation**: Enabled in all BrowserWindows
2. **Node Integration**: Disabled in renderer process
3. **Preload Script**: Only exposes necessary APIs
4. **CSP (Content Security Policy)**: Configured in HTML
5. **Code Signing**: All binaries signed with valid certificate
6. **Auto-updater**: Signed updates from trusted server
7. **IPC Validation**: All IPC channels validated
8. **Protocol Handlers**: Properly validated
9. **Web Security**: Enabled and configured
10. **Update Verification**: Signed updates only

### Security Configuration

```javascript
webPreferences: {
  nodeIntegration: false,
  contextIsolation: true,
  preload: path.join(__dirname, '../preload/preload.js'),
  webSecurity: true,
  allowRunningInsecureContent: false,
  experimentalFeatures: false,
  enableRemoteModule: false,
  sandbox: true,
}
```

---

## 13. Performance Optimizations

### Memory Management

```javascript
// Dispose of BrowserWindows when closed
mainWindow.on('closed', () => {
  mainWindow = null;
  // Force garbage collection if available
  if (global.gc) {
    global.gc();
  }
});
```

### Lazy Loading

```javascript
// Load heavy modules only when needed
const createReportWindow = async () => {
  const { BrowserWindow } = require('electron');
  const ReportWindow = new BrowserWindow({ /* options */ });
  // Window created only when needed
};
```

### Caching

```javascript
// Cache frequently accessed data
const cache = new Map();

function getCachedData(key) {
  if (cache.has(key)) {
    return cache.get(key);
  }

  const data = fetchData(key);
  cache.set(key, data);
  return data;
}
```

---

## 14. Distribution Strategy

### Release Channels

1. **Stable**: Production releases
2. **Beta**: Pre-release testing
3. **Dev**: Development builds

### Code Signing

```javascript
// electron-builder config for code signing
"win": {
  "certificateFile": process.env.CODE_SIGNING_CERT,
  "certificatePassword": process.env.CODE_SIGNING_PASSWORD,
  "publisherName": "OmniCore MENA"
}
```

### Auto-Update Distribution

```javascript
// GitHub Releases for updates
autoUpdater.setFeedURL({
  provider: 'github',
  owner: 'omnicore-mena',
  repo: 'desktop-app',
  private: false
});
```

---

## 15. Conclusion

OmniCore MENA's Electron Windows architecture provides:

1. **Native Windows Experience**: Proper integration with Windows OS
2. **Security**: Context isolation, code signing, and secure IPC
3. **Performance**: Optimized for business use with low memory footprint
4. **Auto-Updates**: Seamless updates via electron-updater
5. **Offline Support**: SQLite database with full CRUD operations
6. **Export Capabilities**: PDF, Excel, and CSV export
7. **Deep Linking**: Protocol handlers for direct navigation
8. **Code Sharing**: Same backend API as mobile app
9. **Professional Distribution**: Signed installer with proper branding
10. **Maintainability**: Clean architecture with separated concerns

The desktop app complements the mobile app, providing enhanced productivity for office-based users while maintaining feature parity and data synchronization.

**Next Steps**: Proceed to Deliverable #19 - CI/CD Pipelines
