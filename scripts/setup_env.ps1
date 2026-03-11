$ErrorActionPreference = "Stop"
function EnsureWinget { if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { Write-Output "winget not found. Install 'App Installer' from Microsoft Store and retry."; Exit 1 } }
function InstallApp { param([string]$Id) winget install -e --id $Id --accept-package-agreements --accept-source-agreements }
EnsureWinget
try { Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force } catch {}
InstallApp "Git.Git"
InstallApp "Flutter.Flutter"
InstallApp "Google.AndroidStudio"
InstallApp "OpenJS.NodeJS.LTS"
$studio = "C:\Program Files\Android\Android Studio\jbr"
if (Test-Path $studio) { [Environment]::SetEnvironmentVariable("JAVA_HOME",$studio,"Machine") }
$androidSdk = "$env:LOCALAPPDATA\Android\Sdk"
if (Test-Path $androidSdk) { [Environment]::SetEnvironmentVariable("ANDROID_SDK_ROOT",$androidSdk,"User") }
$pathUser = [Environment]::GetEnvironmentVariable("Path","User")
$addPaths = @()
if (Test-Path "$androidSdk\platform-tools") { $addPaths += "$androidSdk\platform-tools" }
if (Test-Path "$androidSdk\cmdline-tools\latest\bin") { $addPaths += "$androidSdk\cmdline-tools\latest\bin" }
if (Test-Path "C:\Program Files\Flutter\bin") { $addPaths += "C:\Program Files\Flutter\bin" }
if (Test-Path "C:\src\flutter\bin") { $addPaths += "C:\src\flutter\bin" }
foreach ($p in $addPaths) { if (-not ($pathUser.Split(';') -contains $p)) { $pathUser = "$pathUser;$p" } }
[Environment]::SetEnvironmentVariable("Path",$pathUser,"User")
$npmDefault = "C:\Program Files\nodejs\npm.cmd"
if (Test-Path $npmDefault) { & "$npmDefault" install -g firebase-tools }
Write-Output "Setup complete. Close this window. Open a NEW PowerShell and run: flutter doctor"
