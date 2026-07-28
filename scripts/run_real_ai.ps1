# Gerçek AI modunda çalıştır (Firebase + Gemini hazır olduktan sonra)
$ErrorActionPreference = "Stop"
$env:ANDROID_HOME = "C:\Android\Sdk"
$env:Path = "C:\src\flutter\bin;C:\Android\Sdk\platform-tools;$env:APPDATA\npm;$env:LOCALAPPDATA\Pub\Cache\bin;" + $env:Path
Set-Location (Split-Path $PSScriptRoot -Parent)

if (-not (Test-Path "android\app\google-services.json")) {
  Write-Host "google-services.json yok. Once: .\scripts\setup_firebase.ps1"
  exit 1
}

Write-Host "USE_MOCK=false ile baslatiliyor..."
flutter run --dart-define=USE_MOCK=false
