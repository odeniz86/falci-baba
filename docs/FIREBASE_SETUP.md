# Firebase + Gemini Kurulum (FALCI BABA)

Gerçek fal için Cloud Functions + Gemini kullanılır. API anahtarı uygulamada değil, sunucuda saklanır.

## Önkoşullar

- Google hesabı
- [Firebase Console](https://console.firebase.google.com/) erişimi
- [Gemini API key](https://aistudio.google.com/apikey) (Google AI Studio)
- Node.js 20+ (bu makinede kurulu)
- Flutter (`C:\src\flutter\bin`)

## Hızlı kurulum (önerilen)

```powershell
cd "C:\xampp\htdocs\FALCI BABA"
.\scripts\setup_firebase.ps1
```

Script sırayla: `firebase login` → `flutterfire configure` → functions build → `GEMINI_API_KEY` secret → deploy.

## Manuel adımlar

### 1) Firebase projesi

1. Firebase Console → **Add project** → örn. `falci-baba`
2. Google Analytics isteğe bağlı
3. **Authentication** → Sign-in method:
   - Email/Password → Enable (**zorunlu**)
   - Google → Enable (önerilir; SHA gerekir)
   - Anonymous → **Kapalı** (misafir modu kaldırıldı; fal için giriş şart)
4. Android uygulama ayarlarına SHA ekle (Google girişi için):
   - Debug SHA-1: `4B:F5:72:2A:1F:63:38:B1:6B:F6:DD:1A:DC:C2:87:F0:B7:E1:E2:F7`
   - Release SHA-1: `C5:45:F6:C5:68:EE:20:4B:5F:6F:A9:31:E7:A2:14:A3:A1:B6:CA:45`
   - SHA eklendikten sonra `google-services.json` yenile
5. **Firestore** → Create database (production veya test)
6. **Storage** → Get started

### 2) FlutterFire

```powershell
npm install -g firebase-tools
dart pub global activate flutterfire_cli
cd "C:\xampp\htdocs\FALCI BABA"
firebase login
flutterfire configure
```

Bu işlem şunları üretir/günceller:

- `lib/firebase_options.dart`
- `android/app/google-services.json`
- (iOS) `GoogleService-Info.plist`

Android paket adı: `com.falcibaba.falci_baba`

### 3) Cloud Function + Gemini

```powershell
cd functions
npm install
npm run build
cd ..
firebase functions:secrets:set GEMINI_API_KEY
firebase deploy --only firestore:rules,storage,functions
```

Function adı: `readCoffeeFortune`

### 4) Uygulamayı gerçek modda çalıştır

```powershell
cd "C:\xampp\htdocs\FALCI BABA"
flutter run --dart-define=USE_MOCK=false
```

veya APK:

```powershell
flutter build apk --debug --dart-define=USE_MOCK=false
adb install -r build\app\outputs\flutter-apk\app-debug.apk
```

## Akış (gerçek AI)

1. Misafir devam → **Anonymous Auth**
2. Fincan fotoğrafı → **Firebase Storage** `cups/...`
3. Callable → **readCoffeeFortune** → Gemini vision
4. Sonuç Firestore `readings` + uygulama ekranı

## Sık hatalar

| Belirti | Çözüm |
|---|---|
| `REPLACE_ANDROID_API_KEY` | `flutterfire configure` çalıştırılmamış |
| Storage permission denied | Anonymous Auth kapalı veya kurallar deploy edilmemiş |
| `GEMINI_API_KEY tanımlı değil` | `firebase functions:secrets:set GEMINI_API_KEY` |
| Fal mock gibi duruyor | `--dart-define=USE_MOCK=false` unutulmuş (varsayılan mock) |
| Google Sign-In fail | Firebase'e debug SHA-1 ekle |

## SHA-1 (Google giriş için)

```powershell
cd android
.\gradlew signingReport
```

Firebase Console → Project settings → Your apps → Android → Add fingerprint
