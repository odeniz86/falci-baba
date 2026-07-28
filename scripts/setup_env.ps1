# FALCI BABA — ortam değişkenleri (kalıcı)
$sdk = "C:\Android\Sdk"
$flutter = "C:\src\flutter\bin"

[Environment]::SetEnvironmentVariable("ANDROID_HOME", $sdk, "User")
[Environment]::SetEnvironmentVariable("ANDROID_SDK_ROOT", $sdk, "User")

$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
@(
  $flutter,
  "$sdk\platform-tools",
  "$sdk\emulator",
  "$sdk\cmdline-tools\latest\bin"
) | ForEach-Object {
  if ($userPath -notlike "*$_*") {
    $userPath = "$userPath;$_"
  }
}
[Environment]::SetEnvironmentVariable("Path", $userPath, "User")

& "$flutter\flutter.bat" config --android-sdk $sdk
Write-Host "Ortam ayarlandi. Yeni terminal acip 'flutter doctor' calistir."
