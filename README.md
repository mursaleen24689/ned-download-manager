# NED Download Manager

Customized Windows download manager with segmented transfers, browser video capture, offline license key activation, and NED University branding.

**Maintained by:**  
Zia Ul Mursaleen  
Computer Attendant  
Department of Metallurgical Engineering  
NED University of Engineering & Technology

---

## Features

- **Segmented Downloads:** Fast multi-connection downloads with pause, resume, queue, and scheduler support.
- **Browser Integration:** Supports Chrome, Edge, Brave, Opera, and Firefox with an enhanced IDM-style floating video download bar (`↓ Download this video ▾`) for selecting video/audio formats, qualities, and bitrates.
- **Edge & Chrome Auto-Registration:** The NSIS installer registers the external extension keys (`dnolinbkicmedadaigcedkmndcpahmml`) automatically for both Chrome and Microsoft Edge.
- **Offline License Key Management:**
  - Free version allows up to **3 downloads** total.
  - Browser integration and unlimited downloads remain locked until activated with a valid key (`NEDDM-XXXX-XXXX-XXXX-XXXX`).
  - Activate anytime via **Help → Activate License…**.
- **NED University Branding:** Custom app name, NED logo icons (`16px`–`256px` and `.ico`), and About dialog attribution.

---

## License Key Generator

Use `license-generator.py` to generate offline HMAC-SHA256 activation keys:

```powershell
# Generate 1 key
python license-generator.py

# Generate 5 keys with a label
python license-generator.py 5 "Metallurgy Lab"
```

Generated keys are printed and appended to `generated-keys.txt` *(ignored by git for security)*.

---

## Build Instructions

### Prerequisites
- Node.js (for `npx @electron/asar`)
- Python 3 with Pillow (`pip install pillow`)
- NSIS (`C:\Program Files (x86)\NSIS\makensis.exe`)

### Build Steps
1. Repack `app_src` into `app\resources\app.asar`:
   ```powershell
   npx -y @electron/asar pack app_src app\resources\app.asar --unpack "**/node_modules/ffmpeg-static/**"
   ```
2. Compile the Windows installer:
   ```powershell
   & "C:\Program Files (x86)\NSIS\makensis.exe" installer.nsi
   ```
   Output: `NED-Download-Manager-Setup.exe`

---

## Forwarding Updates from Awesome Downloader to Your GitHub Repo

To prevent upstream updates from overwriting your NED branding and license system:

1. **Point `app\resources\app-update.yml` to your GitHub repo:**
   ```yaml
   owner: <YOUR_GITHUB_USERNAME>
   repo: ned-download-manager
   provider: github
   releaseType: release
   updaterCacheDirName: ned-download-manager-updater
   ```
2. **Whenever `Ahmadkhattak1/awesome-downloader` releases a new version:**
   - Download the new `Awesome-Downloader-Setup.exe` release.
   - Extract it, re-apply your NED customizations (`app_src` edits, icons, `license.cjs`, `license-window.cjs`, `content.js`, and your `app-update.yml`).
   - Bump the version in `app_src\package.json` and `installer.nsi`.
   - Rebuild `NED-Download-Manager-Setup.exe`.
   - Create a new **GitHub Release** on your repo (`v0.x.x`) and upload `NED-Download-Manager-Setup.exe` + `latest.yml`.
3. Installed copies of **NED Download Manager** will then automatically detect and download your rebranded update from your own GitHub repository.
