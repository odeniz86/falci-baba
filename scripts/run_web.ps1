# FALCI BABA — Chrome'da mock AI ile çalıştır
$ErrorActionPreference = "Stop"
$env:ANDROID_HOME = "C:\Android\Sdk"
$env:Path = "C:\src\flutter\bin;C:\Android\Sdk\platform-tools;" + $env:Path
Set-Location (Split-Path $PSScriptRoot -Parent)

Write-Host "Chrome'da baslatiliyor (USE_MOCK=true)..."
flutter run -d chrome --dart-define=USE_MOCK=true
