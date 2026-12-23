param([string]$Asar="asar.cmd")
$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$exe=Get-Item 'app\NED Download Manager.exe'
if($exe.VersionInfo.FileVersion -notlike '0.3.0*'){throw 'Prepare the 0.3.0 NED runtime first.'}
Copy-Item app-update.yml,app_src/LICENSE,app_src/THIRD-PARTY.md app/resources/ -Force
Copy-Item app_src/integration/native-host.cjs app/resources/browser/integration/ -Force
Get-ChildItem app_src/extension -Exclude '*.test.cjs'|Copy-Item -Destination app/resources/browser/extension -Recurse -Force
& $Asar pack app_src app/resources/app.asar --unpack '**/node_modules/ffmpeg-static/**'
if($LASTEXITCODE){throw 'ASAR packaging failed'}
$root=(Resolve-Path app).Path
$lines=foreach($item in (Get-ChildItem app -Recurse -Force|Sort-Object FullName -Descending)){
  $cmd=if($item.PSIsContainer){'RMDir'}else{'Delete'}
  $cmd+' "$INSTDIR'+$item.FullName.Substring($root.Length).Replace('$','$$')+'"'
}
$lines|Set-Content uninstall-files.nsh -Encoding utf8BOM
& 'C:\Program Files (x86)\NSIS\makensis.exe' /V2 installer.nsi
if($LASTEXITCODE){throw 'NSIS build failed'}
$setup=Get-Item 'NED-Download-Manager-Setup.exe'
$sha=[Convert]::ToBase64String([System.Security.Cryptography.SHA512]::HashData([IO.File]::ReadAllBytes($setup.FullName)))
@("version: 0.3.0","files:","  - url: $($setup.Name)","    sha512: $sha","    size: $($setup.Length)","path: $($setup.Name)","sha512: $sha","releaseDate: '$([DateTime]::UtcNow.ToString('o'))'")|Set-Content latest.yml -Encoding utf8
Get-FileHash $setup
