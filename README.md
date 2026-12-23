# NED Download Manager

A fast, lightweight Windows download manager with segmented multi-connection transfers, browser video capture, offline license key activation, and automatic updates.

---

## Features

- **Segmented Downloads:** Multi-connection transfers with pause, resume, queue management, and a built-in scheduler.
- **Browser Integration:** Supports Chrome, Microsoft Edge, Brave, Opera, and Firefox with an enhanced floating video download bar (`↓ Download this video ▾`) for selecting video/audio formats, qualities, and bitrates.
- **Edge & Chrome Auto-Registration:** Automatically registers external extension entries during installation.
- **Offline License Activation:**
  - Free trial supports up to **3 downloads**.
  - Unlimited downloads and browser integration unlock immediately with a valid activation key (`NEDDM-XXXX-XXXX-XXXX-XXXX`) via **Help → Activate License…**.
- **Automatic Updates:** Checks this repository's Releases page for new versions and installs updates seamlessly.

---

## Build Instructions

### Prerequisites
- Node.js
- Python 3 with Pillow (`pip install pillow`)
- NSIS (`C:\Program Files (x86)\NSIS\makensis.exe`)

### Build Steps
1. Pack the application bundle:
   ```powershell
   npx -y @electron/asar pack app_src app\resources\app.asar --unpack "**/node_modules/ffmpeg-static/**"
   ```
2. Compile the Windows installer:
   ```powershell
   & "C:\Program Files (x86)\NSIS\makensis.exe" installer.nsi
   ```
   Output: `NED-Download-Manager-Setup.exe`
