@echo off
title FALCI BABA Emulator
set "EMULATOR=C:\Android\Sdk\emulator\emulator.exe"
set "AVD=FalciBaba_API34"

if not exist "%EMULATOR%" (
  echo Emulator bulunamadi: %EMULATOR%
  pause
  exit /b 1
)

echo FalciBaba emulatori aciliyor...
start "" "%EMULATOR%" -avd %AVD% -netdelay none -netspeed full
exit /b 0
