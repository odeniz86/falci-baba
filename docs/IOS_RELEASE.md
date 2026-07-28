# iOS / TestFlight Hazırlığı

## Önkoşullar
- macOS + Xcode
- Apple Developer Program üyeliği
- Bundle ID: `com.falcibaba.falciBaba` (veya senin seçtiğin)

## İzinler (Info.plist)
- `NSCameraUsageDescription`
- `NSPhotoLibraryUsageDescription`
- `NSPhotoLibraryAddUsageDescription`

## Adımlar
1. `cd ios && pod install`
2. Xcode’da Signing & Capabilities → Team seç
3. Build:
   ```bash
   flutter build ipa --dart-define=USE_MOCK=false
   ```
4. Transporter veya Xcode ile App Store Connect’e yükle
5. TestFlight’a ekle

## Not
Windows’ta iOS derlemesi yapılamaz; iOS adımı Mac gerektirir. Kod tabanı aynı Flutter projesidir.
