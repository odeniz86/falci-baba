# Android Release / Play

## Deneme (mock) APK
```bat
flutter build apk --release --dart-define=USE_MOCK=true
```
Kayıt/premium ödeme olmadan test içindir.

## Play AAB (tam sürüm)
```bat
flutter build appbundle --release --dart-define=USE_MOCK=false
```

AdMob prod ID ile: `docs\PLAY_LAUNCH.md` içindeki komuta bak.

Çıktı: `build\app\outputs\bundle\release\app-release.aab`

## Keystore
`android/key.properties` + `android/upload-keystore.jks` (gitignore).

## Tam checklist
`docs\PLAY_LAUNCH.md`
