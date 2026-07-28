# FALCI BABA — stabil Android emülatör + uygulama
$ErrorActionPreference = "Stop"
$env:ANDROID_HOME = "C:\Android\Sdk"
$env:ANDROID_SDK_ROOT = "C:\Android\Sdk"
$env:Path = "C:\src\flutter\bin;C:\Android\Sdk\platform-tools;C:\Android\Sdk\emulator;C:\Android\Sdk\cmdline-tools\latest\bin;" + $env:Path

Set-Location (Split-Path $PSScriptRoot -Parent)

# Prefer lighter API34 if available, else API36
$avdName = if ((emulator -list-avds) -match "FalciBaba_API34") { "FalciBaba_API34" } else { "FalciBaba_API36" }
$emulator = "$env:ANDROID_HOME\emulator\emulator.exe"
$avdManager = "$env:ANDROID_HOME\cmdline-tools\latest\bin\avdmanager.bat"

$virt = (Get-CimInstance Win32_Processor).VirtualizationFirmwareEnabled
if (-not $virt) {
  Write-Host "HATA: BIOS'ta VT-x kapali. Emulator calismaz."
  exit 1
}

$aehd = sc.exe query aehd 2>$null
if ($aehd -notmatch "RUNNING") {
  Write-Host "AEHD calismiyor. Yonetici PowerShell:"
  Write-Host "  C:\Android\Sdk\extras\google\Android_Emulator_Hypervisor_Driver\silent_install.bat"
  Write-Host "  sc start aehd"
}

$existing = & adb devices | Select-String "emulator-.*device"
if (-not $existing) {
  if ((emulator -list-avds) -notmatch $avdName) {
    Write-Host "AVD olusturuluyor: $avdName"
    $img = if ($avdName -eq "FalciBaba_API34") {
      "system-images;android-34;google_apis;x86_64"
    } else {
      "system-images;android-36;google_apis;x86_64"
    }
    echo no | & $avdManager create avd -n $avdName -k $img -d "pixel_4" --force
  }

  Write-Host "Emulator baslatiliyor ($avdName, software GPU, cold boot)..."
  Start-Process -FilePath $emulator -ArgumentList @(
    "-avd", $avdName,
    "-gpu", "swiftshader_indirect",
    "-no-snapshot-load",
    "-no-snapshot-save",
    "-no-boot-anim",
    "-memory", "1536",
    "-cores", "2"
  )

  adb wait-for-device
  $deadline = (Get-Date).AddMinutes(6)
  do {
    Start-Sleep 5
    $boot = (adb shell getprop sys.boot_completed 2>$null).Trim()
    Write-Host "boot_completed=$boot"
  } while (($boot -ne "1") -and ((Get-Date) -lt $deadline))

  if ($boot -ne "1") {
    Write-Host "Emulator zaman asimi. Siyah ekransa AVD wipe deneyin:"
    Write-Host "  emulator -avd $avdName -wipe-data -gpu swiftshader_indirect"
    exit 1
  }
}

Write-Host "Uygulama calistiriliyor (mock AI)..."
flutter run -d emulator --dart-define=USE_MOCK=true
