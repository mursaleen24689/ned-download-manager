$ErrorActionPreference='Stop'
$names=@('NED-Download-Manager-Setup.exe','NED-Browser-Extension.zip','latest.yml')
$lines=foreach($name in $names){
  $file=Get-Item -LiteralPath (Join-Path $PSScriptRoot "release/$name")
  if(!$file.Length){throw "Empty file $name"}
  (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant()+'  '+$name
}
if($lines.Count -ne 3){throw 'Missing release digest'}
$lines | Set-Content -LiteralPath "$PSScriptRoot/release/SHA256SUMS.txt" -Encoding ascii
