# FALCI BABA

AI destekli kahve falı uygulaması (Flutter). Önce Android, sonra aynı kod tabanıyla iOS.

## Özellikler (MVP)
- Onboarding + e-posta / Google giriş (kayıtta isim)
- Fal bağlamı (ad, doğum yılı, odak, niyet)
- Kamera / galeri ile fincan fotoğrafı
- Mock AI fal (varsayılan) veya Firebase + Gemini Cloud Function (flash-lite)
- Rüya tabiri: yerel sözlük + sembol arama + kısa reklam (AI maliyeti yok)
- Kart falı: yerel şablon (AI maliyeti yok)
- Özel fal: ritüel UX + derin AI yorum (kota veya ödüllü reklam)
- Fal geçmişi, paylaşım, KVKK / şartlar
- Günlük ücretsiz kota + reklam ile ek hak

## Çalıştırma

```bash
# PATH'te Flutter olmalı (ör. C:\src\flutter\bin)
flutter pub get
flutter run
```

Varsayılan **mock mod** açıktır (`USE_MOCK=true`). Firebase/Gemini olmadan tüm akış çalışır.

### Gerçek AI modu
1. Firebase projesi oluştur, `flutterfire configure`
2. `functions` altında `npm install && npm run build`
3. Secret: `firebase functions:secrets:set GEMINI_API_KEY`
4. Deploy: `firebase deploy`
5. Çalıştır:
   ```bash
   flutter run --dart-define=USE_MOCK=false
   ```

Maliyet notu: Gemini yalnızca kahve falı (ve özel seans) için çağrılır; model sırası `gemini-2.5-flash-lite` önce. Rüya ve tarot yereldir.
## Dokümanlar
- [Fal tonu kuralları](docs/fal_tonu.md)
- [Play abonelik / satış](docs/PLAY_BILLING.md)
- [Android release](docs/ANDROID_RELEASE.md)
- [iOS / TestFlight](docs/IOS_RELEASE.md)

## Proje yapısı
- `lib/` — Flutter uygulama
- `functions/` — Gemini Cloud Function
- `docs/` — ürün ve yayın notları
- `assets/prompts/` — sistem prompt
