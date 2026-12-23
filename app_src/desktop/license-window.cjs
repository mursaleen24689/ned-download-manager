const { BrowserWindow, ipcMain } = require('electron');

let activationWindow = null;

function openLicenseWindow({ parent, iconPath, license }) {
  if (activationWindow && !activationWindow.isDestroyed()) {
    activationWindow.focus();
    return activationWindow;
  }

  activationWindow = new BrowserWindow({
    width: 460,
    height: 310,
    resizable: false,
    minimizable: false,
    maximizable: false,
    title: 'Activate NED Download Manager',
    icon: iconPath,
    parent: parent && !parent.isDestroyed() ? parent : undefined,
    modal: false,
    autoHideMenuBar: true,
    backgroundColor: '#f5f7fa',
    webPreferences: {
      contextIsolation: true,
      nodeIntegration: true,
      contextIsolation: false,
    },
  });

  activationWindow.setMenu(null);

  const status = license.getStatus();
  const statusText = status.activated
    ? `Licensed (${status.key})`
    : `Free Trial: ${status.freeDownloadsUsed} / ${status.maxFreeDownloads} free downloads used`;

  const html = `<!doctype html>
<html>
<head>
<meta charset="utf-8">
<style>
  body { font-family: "Segoe UI", Tahoma, sans-serif; margin: 0; padding: 18px 20px; background: #f5f7fa; color: #1b2430; }
  h2 { margin: 0 0 6px; font-size: 16px; color: #0f2c59; }
  p { margin: 0 0 12px; font-size: 12px; line-height: 1.45; color: #42526a; }
  .badge { display: inline-block; padding: 4px 10px; border-radius: 4px; font-size: 11px; font-weight: 600; margin-bottom: 12px; background: ${status.activated ? '#dff5e3' : '#fff3cd'}; color: ${status.activated ? '#166534' : '#854d0e'}; }
  input { width: 100%; box-sizing: border-box; padding: 9px 10px; font-size: 13px; font-family: Consolas, monospace; border: 1px solid #b5c2d3; border-radius: 4px; text-transform: uppercase; letter-spacing: 0.5px; }
  .actions { display: flex; justify-content: flex-end; gap: 8px; margin-top: 14px; }
  button { padding: 7px 16px; font-size: 12px; border-radius: 4px; border: 1px solid #9aa8ba; background: #fff; cursor: pointer; }
  button.primary { background: #0f4c81; color: #fff; border-color: #0f4c81; font-weight: 600; }
  #msg { margin-top: 10px; font-size: 12px; min-height: 16px; }
  .credit { margin-top: 16px; padding-top: 10px; border-top: 1px solid #dbe2ea; font-size: 10px; color: #64748b; }
</style>
</head>
<body>
  <h2>NED Download Manager Activation</h2>
  <div class="badge" id="badge">${statusText}</div>
  <p>Enter your activation key to unlock unlimited downloads, browser integration (Chrome, Edge, Brave, Opera, Firefox), and all features.</p>
  <input id="key" type="text" placeholder="NEDDM-XXXX-XXXX-XXXX-XXXX" ${status.activated ? 'disabled' : ''}>
  <div id="msg"></div>
  <div class="actions">
    <button id="closeBtn">Close</button>
    <button class="primary" id="activateBtn" ${status.activated ? 'disabled' : ''}>Activate</button>
  </div>
  <div class="credit">Zia Ul Mursaleen · Computer Attendant · Dept. of Metallurgical Engineering · NED University of Engineering &amp; Technology</div>
  <script>
    const { ipcRenderer } = require('electron');
    const msg = document.getElementById('msg');
    const badge = document.getElementById('badge');
    const keyInput = document.getElementById('key');
    const btn = document.getElementById('activateBtn');
    document.getElementById('closeBtn').onclick = () => window.close();
    btn.onclick = async () => {
      const res = await ipcRenderer.invoke('ned-license:activate', keyInput.value);
      if (res.ok) {
        msg.style.color = '#166534';
        msg.textContent = 'Activated successfully! All features are now unlocked.';
        badge.style.background = '#dff5e3';
        badge.style.color = '#166534';
        badge.textContent = 'Licensed (' + res.status.key + ')';
        keyInput.disabled = true;
        btn.disabled = true;
      } else {
        msg.style.color = '#b91c1c';
        msg.textContent = res.error || 'Invalid activation key.';
      }
    };
  </script>
</body>
</html>`;

  activationWindow.loadURL('data:text/html;charset=utf-8,' + encodeURIComponent(html));
  activationWindow.on('closed', () => { activationWindow = null; });
  return activationWindow;
}

function registerLicenseIpc(license) {
  ipcMain.removeHandler('ned-license:activate');
  ipcMain.handle('ned-license:activate', (_event, key) => license.activate(key));
}

module.exports = { openLicenseWindow, registerLicenseIpc };
