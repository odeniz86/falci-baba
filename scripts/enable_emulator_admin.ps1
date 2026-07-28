#Requires -RunAsAdministrator
$ErrorActionPreference = "Continue"
$aehd = "C:\Android\Sdk\extras\google\Android_Emulator_Hypervisor_Driver\silent_install.bat"
Write-Host "AEHD kuruluyor..."
if (Test-Path $aehd) { & cmd /c "`"$aehd`"" } else { Write-Host "AEHD installer yok" }
sc.exe start aehd
sc.exe query aehd
$virt = (Get-CimInstance Win32_Processor).VirtualizationFirmwareEnabled
Write-Host "VirtualizationFirmwareEnabled=$virt"
if (-not $virt) {
  Write-Host "BIOS'ta VT-x hala KAPALI. Emulator calismaz."
  pause
  exit 1
}
Set-Location "C:\xampp\htdocs\FALCI BABA"
& ".\scripts\run_android.ps1"
