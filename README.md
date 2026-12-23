# NED Download Manager

[Download Windows setup](https://github.com/mursaleen24689/ned-download-manager/releases/latest/download/NED-Download-Manager-Setup.exe) · [Release notes](https://github.com/mursaleen24689/ned-download-manager/releases/latest) · [Browser extension ZIP](https://github.com/mursaleen24689/ned-download-manager/releases/latest/download/NED-Browser-Extension.zip)

A Windows desktop download manager with queues, scheduled transfers, resume support where available, and a companion extension for detecting media. Available formats depend on the site and the source. Only download content you are permitted to save.

## Installing or upgrading

Exit the running application from the tray before installing. Run the Windows setup file under your usual account. The installer is unsigned. Use the release checksums to compare downloads. An older installer might still check a different update feed. Install 0.3.0 manually once to switch to this release channel.

## Trial and offline activation

Three completed desktop downloads are included. Failed and cancelled transfers cost nothing. Additional queued downloads wait until activation. Browser integration requires an active license.

1. Select **Help → Activate License** and copy your installation ID.
2. Give that ID to the license issuer. No passwords or browser details are needed.
3. Open the returned **.ned** file in the activation window or paste its NED1 code.

Version 0.3.0 starts a new trial counter and replaces legacy keys. Request a new license for each installation. Keep your application data when updating. The installation ID is random and stored locally.

## Chrome and Edge setup

1. Activate and open **Help → Browser integration**. Select your browser and copy the folder path.
2. Disable the previous integration to avoid duplicate prompts. Visit **chrome://extensions** or **edge://extensions**.
3. Enable **Developer mode**, select **Load unpacked**, and choose the copied folder that contains manifest.json. Use this developer option only for trusted builds. Alternatively extract the release ZIP to a permanent folder and select that folder.
4. Return to the app, select **Refresh**, and reload the video tab. After updates, reload the extension too. For a separately extracted ZIP, replace its contents first.

The extension requests access to web pages and downloads for media detection, context menus and transfer to the desktop application. It uses a local native messaging connector. Organizational browser policies can restrict unpacked extensions. No store listing is required for this manual setup.

## Release engineering

The desktop updater checks this repository for NED releases. Keep the installer and latest.yml together. The scheduled compatibility check reports upstream changes every six hours. A maintainer must merge and test upstream changes before release. Version 0.3.0 uses the customized 0.1.2 source base and does not include all changes from the earlier automated 0.2.2 package.

Run the regression suite with Node 24 after installing dependencies in app_src. The packaging script requires a prepared NED Windows runtime under app/ with matching executable metadata, browser launcher and FFmpeg resources, the packaged dependencies under app_src/node_modules, PowerShell 7, NSIS 3 and @electron/asar. The source checkout alone lacks the runtime binaries.

```powershell
npm install --prefix app_src --ignore-scripts
node --test regression.test.cjs "app_src/extension/*.test.cjs" "app_src/integration/*.test.cjs"
./build.ps1 -Asar "path\to\asar.cmd"
```

Use [the MIT license](app_src/LICENSE) and [third-party notices](app_src/THIRD-PARTY.md) when redistributing.
