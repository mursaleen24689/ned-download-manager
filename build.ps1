param([string]$Tools="$PSScriptRoot\tooling\node_modules",[string]$Compiler="C:\Program Files (x86)\NSIS\makensis.exe")
$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$Asar=Join-Path $Tools '.bin\asar.cmd'
$version=(Get-Content app_src/package.json -Raw|ConvertFrom-Json).version
if($version -notmatch '^\d+\.\d+\.\d+$'){throw 'Invalid version'}
$exe='app\NED Download Manager.exe'
& "$Tools\rcedit\bin\rcedit-x64.exe" $exe --set-file-version "$version.0" --set-product-version "$version.0" --set-icon ned-logo.ico
if($LASTEXITCODE -or (Get-Item $exe).VersionInfo.FileVersion -ne "$version.0"){throw 'Executable metadata failed'}
Copy-Item app-update.yml,app_src/LICENSE,app_src/THIRD-PARTY.md app/resources/ -Force
Copy-Item LICENSE app/resources/LICENSE-NED.txt -Force
Copy-Item app_src/integration/native-host.cjs,app_src/integration/NativeHostLauncher.cs,app_src/integration/profile.json app/resources/browser/integration/ -Force
& "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:exe /out:app\resources\browser\integration\native-host.exe app_src\integration\NativeHostLauncher.cs
if($LASTEXITCODE){throw 'Native launcher compilation failed'}
Get-ChildItem app_src/extension -Exclude '*.test.cjs'|Copy-Item -Destination app/resources/browser/extension -Recurse -Force
& $Asar pack app_src app/resources/app.asar --unpack '**/node_modules/ffmpeg-static/**'
if($LASTEXITCODE){throw 'ASAR packaging failed'}
$root=(Resolve-Path app).Path
$items=Get-ChildItem app -Recurse -Force|Sort-Object FullName -Descending
$commands=foreach($item in $items){
  $cmd=if($item.PSIsContainer){'RMDir'}else{'Delete'}
  $cmd+' "$INSTDIR'+$item.FullName.Substring($root.Length).Replace('$','$$')+'"'
}
$commands|Set-Content uninstall-files.nsh -Encoding utf8BOM
# Move the prior payload aside only after staging succeeds. Roll back in reverse order.
$top=Get-ChildItem app -Force |Sort-Object Name
$stage=@()
$restore=@()
$i=0
foreach($item in $top){
  $i++
  $name=$item.Name
  if($name -notmatch '^[A-Za-z0-9._ -]+$'){throw 'Unknown payload path'}
  $match=if($item.PSIsContainer){$name+'\*.*'}else{$name}
  $stage+=@(
    ('IfFileExists "$INSTDIR\'+$match+'" 0 new'+$i),
    'ClearErrors',
    ('Rename "$INSTDIR\'+$name+'" "$R8\'+$name+'"'),
    'IfErrors rollback',
    ('new'+$i+':'),
    'ClearErrors',
    ('Rename "$R9\'+$name+'" "$INSTDIR\'+$name+'"'),
    'IfErrors rollback'
  )
  $restore=@(
    ('IfFileExists "$R9\'+$match+'" +2 0'),
    ('Rename "$INSTDIR\'+$name+'" "$R9\'+$name+'"'),
    ('IfFileExists "$R8\'+$match+'" 0 +2'),
    ('Rename "$R8\'+$name+'" "$INSTDIR\'+$name+'"')
  )+$restore
}
$commands.Replace('$INSTDIR','$R8')|Set-Content retired.nsh
$stage|Set-Content stage.nsh
$restore|Set-Content restore.nsh
& $Compiler /V2 "/DNED_VERSION=$version" installer.nsi
if($LASTEXITCODE){throw 'NSIS build failed'}
$setup=Get-Item 'NED-Download-Manager-Setup.exe'
$sha=[Convert]::ToBase64String([System.Security.Cryptography.SHA512]::HashData([IO.File]::ReadAllBytes($setup.FullName)))
@("version: $version","files:","  - url: $($setup.Name)","    sha512: $sha","    size: $($setup.Length)","path: $($setup.Name)","sha512: $sha","releaseDate: '$([DateTime]::UtcNow.ToString('o'))'")|Set-Content latest.yml -Encoding utf8
New-Item release -ItemType Directory -Force|Out-Null
Copy-Item $setup.FullName,latest.yml release/
[IO.Compression.ZipFile]::CreateFromDirectory((Resolve-Path app/resources/browser/extension).Path,"$PSScriptRoot\release\NED-Browser-Extension.zip")
Get-ChildItem release -File -Exclude SHA256SUMS.txt|ForEach-Object { (Get-FileHash $_.FullName).Hash.ToLower()+'  '+$_.Name }|Set-Content release/SHA256SUMS.txt
Get-FileHash $setup

