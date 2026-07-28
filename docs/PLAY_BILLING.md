# Google Play Abonelik Satışı — FALCI BABA

## Önerilen fiyatlar (~rakiplerin %50’si)

Referans bandı (FalaBak vb.): haftalık ~30₺ · aylık ~50₺ · 3 aylık ~150₺ · yıllık ~300₺

| Plan | Fiyat | Aylık karşılık | Play ürün ID |
|------|-------|----------------|--------------|
| Haftalık | **₺14,99** | — | `falci_baba_premium_weekly` |
| Aylık | **₺24,99** | ₺24,99 | `falci_baba_premium_monthly` |
| 3 Aylık | **₺59,99** | ~₺20 | `falci_baba_premium_3month` |
| Yıllık | **₺149,99** | ~₺12,50 | `falci_baba_premium_yearly` |

Uygulama içi tanım: [`lib/config/subscription_plans.dart`](../lib/config/subscription_plans.dart)

## Satışı nasıl yapacağız? (adımlar)

### 1) Google Play Console
1. [Play Console](https://play.google.com/console) → uygulama → **Para kazanma** → **Abonelikler**
2. Aşağıdaki 4 ürünü oluştur (abonelik + base plan):
   - `falci_baba_premium_weekly`
   - `falci_baba_premium_monthly`
   - `falci_baba_premium_3month`
   - `falci_baba_premium_yearly`
3. Her ürün için **TR (TRY)** fiyatı gir (tablodaki değerler)
4. İsteğe bağlı: aylık için **3 gün ücretsiz deneme**

### 2) Uygulama (hazır)
- Paket: `in_app_purchase`
- Servis: [`lib/services/billing_service.dart`](../lib/services/billing_service.dart)
- Ekran: [`lib/screens/premium_screen.dart`](../lib/screens/premium_screen.dart)
- Premium olunca: sınırsız kota, reklam yok, özel fal açık

### 3) Test
1. Play Console → lisans test hesapları (Gmail)
2. Internal testing AAB yükle
3. Test hesabıyla abonelik satın al (ücret tahsil edilmez / sandbox)
4. Mock modda (`USE_MOCK=true`): mağaza yoksa abonelik **yerel test** olarak açılır

### 4) Yasal
- Otomatik yenileme + iptal yolu (Play → Abonelikler) metinde yer almalı
- KVKK / şartlarda abonelik maddesi

### 5) Yayın
Internal testing → Production

## Ürün vaadi (satış dili — AI deme)
- “Senin için özel bakış”
- “Sınırsız fal, reklamsız”
- “İstediğin zaman iptal”
- Teknik detay / “ritüel AI” anlatma; kullanıcı özel hissetsin

## Not
Ödeme Google’dan geçer; Play komisyonu (~%15–30) fiyata gömülü düşünülür. Net gelir ≈ liste fiyatının büyük kısmı eksi komisyon.
