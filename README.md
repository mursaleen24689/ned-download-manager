<p align="center"><img src="./banner.svg" width="100%" alt="NED Download Manager for Windows x64"></p>

<p align="center">
  <a href="https://github.com/mursaleen24689/ned-download-manager/releases/latest/download/NED-Download-Manager-Setup.exe"><img src="https://img.shields.io/badge/Download_for_Windows-005C59?style=for-the-badge&amp;logo=windows&amp;logoColor=white" alt="Download Windows installer"></a>
  <a href="https://github.com/mursaleen24689/ned-download-manager/releases/latest"><img src="https://img.shields.io/github/v/release/mursaleen24689/ned-download-manager?style=for-the-badge&amp;label=Latest&amp;color=12658C" alt="Latest release"></a>
  <a href="./LICENSE"><img src="https://img.shields.io/badge/License-MIT-193556?style=for-the-badge" alt="MIT license"></a>
</p>

<p align="center"><a href='https://mursaleen24689.github.io/ned-download-manager/'>Project overview</a> · <a href='#installation'>Installation</a> · <a href="#browser-setup">Browser setup</a> · <a href="#activation">Activation</a> · <a href="#updates">Updates</a> · <a href="https://github.com/mursaleen24689/ned-download-manager/issues">Support</a></p>

# NED Download Manager for Windows

NED Download Manager lets you schedule large transfers, limit bandwidth and organize downloads by file type. The companion browser extension can send links and supported media to the desktop queue.

| Feature | What you can do |
| --- | --- |
| **Transfers** | Download in segments and resume interrupted files when the server supports it. |
| **Queue** | Set a start time, cap simultaneous downloads or pause the whole queue. |
| **Browser controls** | Choose whether to send downloads to the app, keep them in the browser or ask each time. |
| **Video controls** | Toggle download buttons with **Alt + Shift + D**. Available formats depend on the source. |

## Installation

1. [Download the Windows installer](https://github.com/mursaleen24689/ned-download-manager/releases/latest/download/NED-Download-Manager-Setup.exe). For manual upgrades, exit the running application from the system tray first.
2. Run **NED-Download-Manager-Setup.exe** under your usual Windows account.
3. Open the app and choose **Add URL** to start a transfer.

The Windows installer is unsigned. Compare its SHA-256 digest with **SHA256SUMS.txt** on the [release page](https://github.com/mursaleen24689/ned-download-manager/releases/latest). Only download files and media you have permission to save.

## Browser setup

Activate the app first, then open **Help → Browser integration** and choose your browser. Use **Copy path** to copy the bundled extension folder.

| Browser | Enter in the address bar |
| --- | --- |
| Google Chrome | `chrome://extensions` |
| Microsoft Edge | `edge://extensions` |

Disable any previous integration. Turn on **Developer mode**, select **Load unpacked** and choose the copied folder. Return to the desktop app, click **Refresh** and reload open media tabs.

The [standalone extension ZIP](https://github.com/mursaleen24689/ned-download-manager/releases/latest/download/NED-Browser-Extension.zip) is optional. Extract it to a permanent folder before loading it. After a desktop update, reload the extension. If using a separate ZIP, replace that folder with the latest extracted files first.

The extension uses page and download access to detect links and media. Selected requests can include sign-in headers needed for the transfer. The native connector passes the request to the local desktop application. Use developer mode only with code you trust.

## Activation

The distributed build includes **three completed desktop downloads**. Failed and cancelled transfers do not consume a trial slot. Browser integration requires activation.

Open **Help → Activate License**, copy your installation ID and send it privately to the license issuer. Open the returned **.ned** file or paste the **NED1** code. Activation works offline. Legacy keys issued before 0.3.0 need replacement.

## Updates

The desktop app checks the NED release channel shortly after launch and every six hours while running. Use **Help → Check for updates** to check immediately. Approve the download and choose **Restart and install** after active transfers finish.

[Automatic releases](https://github.com/mursaleen24689/ned-download-manager/actions/workflows/sync-upstream-release.yml) check for newer stable source versions. Compatible updates receive the NED customizations, run through the Windows tests and are published automatically. A failing candidate does not replace the working release.

<details><summary><strong>Build and maintenance</strong></summary>

[Release engineering guide](./MAINTENANCE.md) · [Current source revision](./channel.json) · [Workflow](./.github/workflows/sync-upstream-release.yml)

Report issues with the installed version, Windows version, browser and steps to reproduce. Remove signed URLs, private files, credentials and activation information before sharing logs.

</details>

## Contact

For license requests, activation help, or project inquiries, email Mursaleen at [mursaleen@neduet.edu.pk](mailto:mursaleen@neduet.edu.pk). Please include the project name in the subject.

## License

The source is available under the [MIT License](./LICENSE). Retain the [original copyright and permission notice](./app_src/LICENSE) and applicable [third-party notices](./app_src/THIRD-PARTY.md) when redistributing.

