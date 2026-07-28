# FALCI BABA — Google Play yayın planı

Paket: `com.falcibaba.falci_baba` · Sürüm: `pubspec.yaml` → `1.0.0+1`

## Neden deneme APK’sı farklıydı?
`USE_MOCK=true` ile derlenmişti: kayıt/premium ödeme olmadan test içindi.  
Play AAB: **`USE_MOCK=false`** (varsayılan da artık false).

---

## A) Kod / build (biz)

| # | İş | Durum |
|---|-----|--------|
| 1 | Mock kapalıyken ücretsiz Premium kapatıldı | Yapıldı |
| 2 | `useMock` varsayılanı `false` | Yapıldı |
| 3 | Abonelik şartları (Play iptal yolu) | Yapıldı |
| 4 | AdMob prod ID’leri dart-define ile bağlanır | Kod hazır — **ID senden** |
| 5 | `USE_EXACT_ALARM` kaldırıldı (Play riski) | Yapıldı |
| 6 | Release **AAB** (`USE_MOCK=false`) | Bu planda üretilir |

### AAB komutu
```bat
cd "C:\xampp\htdocs\FALCI BABA"
flutter build appbundle --release --dart-define=USE_MOCK=false
```

AdMob gerçek ID’lerinle:
```bat
set ADMOB_APP_ID=ca-app-pub-XXXX~YYYY
flutter build appbundle --release --dart-define=USE_MOCK=false --dart-define=ADMOB_APP_ID=%ADMOB_APP_ID% --dart-define=ADMOB_REWARDED_ID=ca-app-pub-XXXX/ZZZZ --dart-define=ADMOB_INTERSTITIAL_ID=ca-app-pub-XXXX/WWWW -PadmobAppId=%ADMOB_APP_ID%
```

Çıktı: `build\app\outputs\bundle\release\app-release.aab` → `dist\FALCI-BABA-play.aab`

---

## B) Senin yapman gerekenler (Play + Firebase + AdMob)

### 1) AdMob (bağlandı)
- App ID: `ca-app-pub-4788084392546336~7016775966`
- Rewarded: `ca-app-pub-4788084392546336/6442060890`
- Interstitial: `ca-app-pub-4788084392546336/8418441833`
- Kod: `lib/config/ad_config.dart` + Manifest placeholder  
- Mock/debug’da Google test ID’leri kullanılır

### 2) Play Console
1. Uygulama oluştur → paket adı birebir: `com.falcibaba.falci_baba`
2. **Monetization → Abonelikler** — şu ID’ler (`docs/PLAY_BILLING.md`):
   - `falci_baba_premium_weekly`
   - `falci_baba_premium_monthly`
   - `falci_baba_premium_3month`
   - `falci_baba_premium_yearly`
3. Mağaza girişi: kısa/uzun açıklama, ikon, özellik grafiği, en az 2 telefon ekran görüntüsü
4. **Gizlilik politikası URL** (zorunlu) — örn. `https://falcibaba.app/privacy`
5. Data Safety formu, içerik derecelendirme, hedef kitle
6. **Internal testing** → AAB yükle → lisans test hesabı ekle → abonelik dene

### 3) Firebase (`falci-baba-225ad`)
1. Authentication: E-posta + Google açık
2. Release keystore **SHA-1 / SHA-256** ekle (Google Sign-In için)
3. Cloud Functions deploy + `GEMINI_API_KEY` secret
4. Rules deploy (Firestore / Storage)

```bat
firebase deploy --only functions,firestore:rules,storage
```

### 4) Yasal
- Hosted privacy policy sayfası canlı olsun
- Play’de abonelik açıklaması ile uygulama içi fiyatlar uyumlu olsun

---

## C) Sıra (önerilen)

1. Sen: AdMob ID’leri + privacy URL + Play’de abonelik ürünleri  
2. Biz: ID’lerle AAB derle → `dist\FALCI-BABA-play.aab`  
3. Sen: Internal testing’e yükle, gerçek cihazda: kayıt, fal, reklam, premium ödeme  
4. Closed / Production’a geç

---

## Hızlı kontrol listesi (upload öncesi)

- [ ] AAB `USE_MOCK=false`
- [ ] AdMob gerçek App + unit ID
- [ ] Play’de 4 abonelik ürünü Active
- [ ] Privacy policy URL
- [ ] Firebase Auth + Functions canlı
- [ ] Release SHA-1 Firebase’te
- [ ] Internal test’te gerçek ödeme (test kartı / lisans testi)
