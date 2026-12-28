Unicode true
!include "MUI2.nsh"
!include "FileFunc.nsh"
VIProductVersion "${NED_VERSION}.0"
VIAddVersionKey "ProductName" "NED Download Manager"
VIAddVersionKey "FileDescription" "NED Download Manager Setup"
VIAddVersionKey "FileVersion" "${NED_VERSION}"
VIAddVersionKey "LegalCopyright" "MIT • See resources\LICENSE"


Name "NED Download Manager"
OutFile "NED-Download-Manager-Setup.exe"
InstallDir "$LOCALAPPDATA\Programs\NED Download Manager"

RequestExecutionLevel user
SetCompressor /SOLID zlib

!define MUI_ICON "ned-logo.ico"
!define MUI_UNICON "ned-logo.ico"
!define MUI_ABORTWARNING

!insertmacro MUI_PAGE_WELCOME

!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN "$INSTDIR\NED Download Manager.exe"
!define MUI_FINISHPAGE_RUN_TEXT "Launch NED Download Manager"
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "English"

Function .onInit
  ${GetParameters} $0
  ClearErrors
  ${GetOptions} $0 "--updated" $1
  IfErrors +2
    SetSilent silent
FunctionEnd
Section "NED Download Manager" SecMain
  SetOutPath "$INSTDIR"
  GetTempFileName $R9 "$INSTDIR"
  IfErrors failed
  Delete "$R9"
  CreateDirectory "$R9"
  IfErrors failed
  GetTempFileName $R8 "$INSTDIR"
  IfErrors failed
  Delete "$R8"
  CreateDirectory "$R8"
  IfErrors failed
  SetOutPath "$R9"
  ClearErrors
  File /r "app\*.*"
  IfErrors failed
  SetOutPath "$INSTDIR"
  !include "stage.nsh"
  !include "retired.nsh"
  RMDir "$R8"
  RMDir "$R9"
  Goto installed
rollback:
  !include "restore.nsh"
failed:
  MessageBox MB_OK|MB_ICONSTOP "Setup could not replace the application. Close NED Download Manager from the tray and run setup again." /SD IDOK
  SetErrorLevel 1
  Abort
installed:
  ClearErrors
  File "ned-logo.ico"

  WriteRegStr HKCU "Software\NED Download Manager" "Install_Dir" "$INSTDIR"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NED Download Manager" "DisplayName" "NED Download Manager"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NED Download Manager" "UninstallString" '"$INSTDIR\uninstall.exe"'
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NED Download Manager" "DisplayIcon" "$INSTDIR\ned-logo.ico"
  WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NED Download Manager" "DisplayVersion" "${NED_VERSION}"
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NED Download Manager" "NoModify" 1
  WriteRegDWORD HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NED Download Manager" "NoRepair" 1

  WriteUninstaller "$INSTDIR\uninstall.exe"

  CreateDirectory "$SMPROGRAMS\NED Download Manager"
  CreateShortcut "$SMPROGRAMS\NED Download Manager\NED Download Manager.lnk" "$INSTDIR\NED Download Manager.exe" "" "$INSTDIR\ned-logo.ico" 0
  CreateShortcut "$SMPROGRAMS\NED Download Manager\Uninstall NED Download Manager.lnk" "$INSTDIR\uninstall.exe" "" "$INSTDIR\ned-logo.ico" 0
  CreateShortcut "$DESKTOP\NED Download Manager.lnk" "$INSTDIR\NED Download Manager.exe" "" "$INSTDIR\ned-logo.ico" 0

  IfSilent 0 +2
    Call RunUpdated
SectionEnd

Function RunUpdated
  ${GetParameters} $0
  ClearErrors
  ${GetOptions} $0 "--force-run" $1
  IfErrors +2
    Exec '"$INSTDIR\NED Download Manager.exe"'
FunctionEnd

Section "Uninstall"
  Delete "$DESKTOP\NED Download Manager.lnk"
  Delete "$SMPROGRAMS\NED Download Manager\NED Download Manager.lnk"
  Delete "$SMPROGRAMS\NED Download Manager\Uninstall NED Download Manager.lnk"
  RMDir "$SMPROGRAMS\NED Download Manager"
  Delete "$INSTDIR\ned-logo.ico"
  Delete "$INSTDIR\uninstall.exe"
  DeleteRegKey HKCU "Software\Google\Chrome\NativeMessagingHosts\com.ned.downloadmanager"
  DeleteRegKey HKCU "Software\Microsoft\Edge\NativeMessagingHosts\com.ned.downloadmanager"
  DeleteRegKey HKCU "Software\BraveSoftware\Brave-Browser\NativeMessagingHosts\com.ned.downloadmanager"
  DeleteRegKey HKCU "Software\Mozilla\NativeMessagingHosts\com.ned.downloadmanager"
  !include "uninstall-files.nsh"
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\NED Download Manager"
  DeleteRegKey HKCU "Software\NED Download Manager"
SectionEnd
