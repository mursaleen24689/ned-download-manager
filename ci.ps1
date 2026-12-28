$ErrorActionPreference='Stop'
$PSNativeCommandUseErrorActionPreference=$true
$seven='C:\Program Files\7-Zip\7z.exe'
if(!(Test-Path 'C:\Program Files (x86)\NSIS\makensis.exe')){choco install nsis -y --no-progress}
npm.cmd ci --prefix tooling --no-audit --no-fund --ignore-scripts
$asar='.\tooling\node_modules\.bin\asar.cmd'
$check=New-Item -ItemType Directory .verify
$base="$check\baseline.exe"
Invoke-WebRequest 'https://github.com/mursaleen24689/ned-download-manager/releases/download/v0.3.0/NED-Download-Manager-Setup.exe' -OutFile $base
if((Get-FileHash $base).Hash -ne 'D3DAA4D33548F5D1006BD72EDD4BA4F6C74BACD68569F8B737452B5C6596E58F'){throw 'Unexpected runtime'}
& $seven x -y $base '-oapp'|Out-Null
if(Test-Path -LiteralPath 'app\$PLUGINSDIR'){Move-Item -LiteralPath 'app\$PLUGINSDIR' -Destination "$check\plugins"}
if(Test-Path app/uninstall.exe){Move-Item app/uninstall.exe "$check\old-uninstall.exe"}
& $asar extract app/resources/app.asar "$check\base"
Move-Item "$check\base\node_modules" app_src/node_modules
$version=(Get-Content channel.json -Raw|ConvertFrom-Json).version
node --test regression.test.cjs "app_src/tests/*.test.mjs" "app_src/extension/*.test.cjs" "app_src/integration/*.test.cjs"
./build.ps1
$setup=(Resolve-Path release/NED-Download-Manager-Setup.exe).Path
$dest="$env:LOCALAPPDATA\Programs\NED Download Manager"
function Install-NedPackage([string]$file,[string]$argsLine) {
  $p=Start-Process $file -WindowStyle Hidden -ArgumentList $argsLine -PassThru
  if(!$p.WaitForExit(120000) -or $p.ExitCode -ne 0){throw 'Installer failed'}
}
if(!$env:GITHUB_ACTIONS -or (Test-Path $dest)){throw 'Install test requires clean hosted VM'}
Install-NedPackage $base '/S'
$oldHash=(Get-FileHash "$dest\resources\app.asar").Hash
$lock=[IO.File]::OpenRead("$dest\NED Download Manager.exe")
try{
  $p=Start-Process $setup -WindowStyle Hidden -ArgumentList '/S' -PassThru
  if(!$p.WaitForExit(120000) -or $p.ExitCode -eq 0){throw 'Locked upgrade was not stopped'}
}finally{$lock.Dispose()}
if($oldHash -ne (Get-FileHash "$dest\resources\app.asar").Hash -or !(Test-Path "$dest\chrome_100_percent.pak")){throw 'Rollback failed'}
Install-NedPackage $setup '--updated'
foreach($item in Get-ChildItem app -File -Recurse) {
  $relative=[IO.Path]::GetRelativePath((Resolve-Path app).Path,$item.FullName)
  if((Get-FileHash $item.FullName).Hash -ne (Get-FileHash "$dest\$relative").Hash){throw "Mismatch in $relative"}
}
& $asar extract "$dest\resources\app.asar" "$check\packed"
node verify.cjs "$check\packed" "$dest"
$env:ELECTRON_RUN_AS_NODE='1'
& "$dest\NED Download Manager.exe" -p 'process.versions.electron' | Out-Host
Remove-Item Env:ELECTRON_RUN_AS_NODE
$process=Start-Process "$dest\NED Download Manager.exe" -PassThru
$limit=(Get-Date).AddSeconds(40)
do {
  Start-Sleep -Milliseconds 500
  $process.Refresh()
  if($process.HasExited){throw 'Startup failed'}
}until ($process.MainWindowTitle -eq 'NED Download Manager' -or (Get-Date) -gt $limit)
if($process.MainWindowTitle -ne 'NED Download Manager'){throw "Unexpected title $($process.MainWindowTitle)"}
Write-Host "Verified Windows upgrade to $version, rollback, payload and startup"

