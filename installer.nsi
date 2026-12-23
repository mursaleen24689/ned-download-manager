!include "MUI2.nsh"

Name "NED Download Manager"
OutFile "C:\Users\DISPATCH\.gemini\antigravity\scratch\ned-downloader\NED-Download-Manager-Setup.exe"
InstallDir "$LOCALAPPDATA\Programs\NED Download Manager"
InstallDirRegKey HKCU "Software\NED Download Manager" "Install_Dir"
RequestExecutionLevel user
SetCompressor /SOLID lzma

!define MUI_ICON "C:\Users\DISPATCH\.gemini\antigravity\scratch\ned-downloader\ned-logo.ico"
!define MUI_UNICON "C:\Users\DISPATCH\.gemini\antigravity\scratch\ned-downloader\ned-logo.ico"
!define MUI_ABORTWARNING

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN "$INSTDIR\NED Download Manager.exe"
!define MUI_FINISHPAGE_RUN_TEXT "Launch NED Download Manager"
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "English"

Section "NED Download Manager" SecMain
  SetOutPath "$INSTDIR"
  File /r "C:\Users\DISPATCH\.gemini\antigravity\scratch\ned-downloader\app\*.*"
  File "C:\Users\DISPATCH\.gemini\antigravity\scratch\ned-downloader\ned-logo.ico"

  WriteRegStr HKCU "Software\NED Download Manager" "Install_Dir" "$INSTDIR"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NED Download Manager" "DisplayName" "NED Download Manager"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NED Download Manager" "UninstallString" '"$INSTDIR\uninstall.exe"'
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NED Download Manager" "DisplayIcon" "$INSTDIR\ned-logo.ico"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NED Download Manager" "Publisher" "Zia Ul Mursaleen - Department of Metallurgical Engineering, NED University of Engineering & Technology"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NED Download Manager" "DisplayVersion" "0.1.2"
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NED Download Manager" "NoModify" 1
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NED Download Manager" "NoRepair" 1

  WriteUninstaller "$INSTDIR\uninstall.exe"

  CreateDirectory "$SMPROGRAMS\NED Download Manager"
  CreateShortcut "$SMPROGRAMS\NED Download Manager\NED Download Manager.lnk" "$INSTDIR\NED Download Manager.exe" "" "$INSTDIR\ned-logo.ico" 0
  CreateShortcut "$SMPROGRAMS\NED Download Manager\Uninstall NED Download Manager.lnk" "$INSTDIR\uninstall.exe" "" "$INSTDIR\ned-logo.ico" 0
  CreateShortcut "$DESKTOP\NED Download Manager.lnk" "$INSTDIR\NED Download Manager.exe" "" "$INSTDIR\ned-logo.ico" 0

  ; Auto-register Chrome & Edge extension via external extension update URL
  WriteRegStr HKCU "Software\Google\Chrome\Extensions\dnolinbkicmedadaigcedkmndcpahmml" "update_url" "https://clients2.google.com/service/update2/crx"
  WriteRegStr HKCU "Software\Microsoft\Edge\Extensions\dnolinbkicmedadaigcedkmndcpahmml" "update_url" "https://clients2.google.com/service/update2/crx"
SectionEnd

Section "Uninstall"
  Delete "$DESKTOP\NED Download Manager.lnk"
  RMDir /r "$SMPROGRAMS\NED Download Manager"
  RMDir /r "$INSTDIR"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NED Download Manager"
  DeleteRegKey HKCU "Software\NED Download Manager"
  DeleteRegKey HKCU "Software\Google\Chrome\Extensions\dnolinbkicmedadaigcedkmndcpahmml"
  DeleteRegKey HKCU "Software\Microsoft\Edge\Extensions\dnolinbkicmedadaigcedkmndcpahmml"
SectionEnd
