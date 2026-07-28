# FALCI BABA — Firebase + Gemini kurulum yardımcısı
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root

$env:Path = "$env:APPDATA\npm;C:\Program Files\nodejs;" + $env:Path

Write-Host "== 1) Araçlar =="
if (-not (Get-Command firebase -ErrorAction SilentlyContinue)) {
  Write-Host "firebase-tools kuruluyor..."
  npm install -g firebase-tools
}
if (-not (Get-Command flutterfire -ErrorAction SilentlyContinue)) {
  Write-Host "flutterfire_cli kuruluyor..."
  dart pub global activate flutterfire_cli
  $env:Path = "$env:LOCALAPPDATA\Pub\Cache\bin;" + $env:Path
}

Write-Host "`n== 2) Firebase giris =="
firebase login

Write-Host "`n== 3) FlutterFire configure =="
Write-Host "Android paket: com.falcibaba.falci_baba"
flutterfire configure --project=falci-baba --platforms=android,ios --android-package-name=com.falcibaba.falci_baba --ios-bundle-id=com.falcibaba.falciBaba --yes
if ($LASTEXITCODE -ne 0) {
  Write-Host "Proje adi farkliysa: flutterfire configure"
  flutterfire configure
}

Write-Host "`n== 4) Functions bagimliliklari =="
Set-Location "$root\functions"
npm install
npm run build
Set-Location $root

Write-Host "`n== 5) Gemini secret =="
Write-Host "Gemini API key isteyecek (https://aistudio.google.com/apikey)"
firebase functions:secrets:set GEMINI_API_KEY

Write-Host "`n== 6) Deploy =="
firebase deploy --only firestore:rules,storage,functions

Write-Host "`n== 7) Uygulamayi gercek AI ile calistir =="
Write-Host 'flutter run --dart-define=USE_MOCK=false'
Write-Host "`nTamam. Firebase Console'da Anonymous Auth acik olmali:"
Write-Host "Authentication → Sign-in method → Anonymous → Enable"
