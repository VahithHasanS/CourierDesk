# CourierDesk Windows packaging (D5.4): portable zip + Inno Setup installer.
#
# Usage (on a Windows machine or the CI windows runner):
#   ./tool/build_windows_packages.ps1            # build release + package
#   ./tool/build_windows_packages.ps1 -SkipBuild # package an existing build
#
# Outputs (build/windows-packages/):
#   CourierDesk-<version>-portable.zip
#   CourierDesk-Setup-<version>.exe            (when Inno Setup is present)
#
# The installer script itself lives at tool/windows/courierdesk.iss.
param([switch]$SkipBuild)
$ErrorActionPreference = 'Stop'

$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root

$pubspec = Get-Content pubspec.yaml -Raw
if ($pubspec -notmatch '(?m)^version:\s+(\d+\.\d+\.\d+)') {
  throw 'could not parse version from pubspec.yaml'
}
$Version = $Matches[1]
$Out = Join-Path $Root 'build\windows-packages'
New-Item -ItemType Directory -Force -Path $Out | Out-Null

if (-not $SkipBuild) {
  Write-Host '== flutter build windows --release =='
  flutter build windows --release
  if ($LASTEXITCODE -ne 0) { throw "flutter build failed ($LASTEXITCODE)" }
}

$Release = Join-Path $Root 'build\windows\x64\runner\Release'
if (-not (Test-Path (Join-Path $Release 'courierdesk.exe'))) {
  throw "release bundle missing at $Release (run without -SkipBuild first)"
}

Write-Host '== portable zip =='
$Zip = Join-Path $Out "CourierDesk-$Version-portable.zip"
if (Test-Path $Zip) { Remove-Item $Zip }
Compress-Archive -Path (Join-Path $Release '*') -DestinationPath $Zip
Write-Host "built $Zip"

Write-Host '== installer (Inno Setup) =='
$iscc = $null
foreach ($candidate in @(
    (Get-Command ISCC.exe -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -First 1),
    "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
    "${env:ProgramFiles}\Inno Setup 6\ISCC.exe"
)) {
  if ($candidate -and (Test-Path $candidate)) { $iscc = $candidate; break }
}
if ($iscc) {
  & $iscc (Join-Path $Root 'tool\windows\courierdesk.iss')
  if ($LASTEXITCODE -ne 0) { throw "ISCC failed ($LASTEXITCODE)" }
  Write-Host "built $Out\CourierDesk-Setup-$Version.exe"
} else {
  Write-Warning 'ISCC.exe not found — installer skipped (install Inno Setup 6 and re-run)'
}

Write-Host '== done =='
Get-ChildItem $Out | Select-Object Name, Length
