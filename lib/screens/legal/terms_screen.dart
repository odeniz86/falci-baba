import 'package:flutter/material.dart';

import '../../widgets/coffee_background.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kullanım şartları')),
      body: CoffeeBackground(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: const [
            Text(
              'Kullanım Şartları\n',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            Text(
              '1. Hizmet tanımı\n'
              'FALCI BABA, kullanıcıların fincan fotoğraflarına dayalı eğlence amaçlı '
              'kahve falı, tarot, burç ve benzeri yorumlar sunar.\n\n'
              '2. Yaş ve uygun kullanım\n'
              'Uygulamayı yasal ehliyete sahip kullanıcılar kullanmalıdır. '
              'Hizmeti kötüye kullanmak, saldırgan içerik yüklemek yasaktır.\n\n'
              '3. İçerik ve sorumluluk\n'
              'Fal ve burç metinleri yapay zeka destekli üretilebilir. Sonuçlar kesin gelecek bilgisi, '
              'tıbbi, hukuki veya finansal tavsiye değildir. Kararlarınızdan siz sorumlusunuz.\n\n'
              '4. Kota ve ücretli özellikler\n'
              'Ücretsiz kullanım günlük fal hakkıyla sınırlı olabilir; reklam izleyerek ek hak '
              'kazanılabilir. Premium abonelik ile reklamlar kaldırılabilir ve ek özellikler açılabilir.\n\n'
              '5. Abonelikler (Google Play)\n'
              'Premium abonelikler Google Play üzerinden satılır ve otomatik yenilenir. '
              'Ücret, seçtiğiniz plana göre Play hesabınızdan tahsil edilir. '
              'İptal için: Google Play → Ödemeler ve abonelikler → Abonelikler → FALCI BABA → İptal. '
              'İptal, mevcut dönemin sonuna kadar erişimi sürdürür; iade politikası Google Play kurallarına tabidir.\n\n'
              '6. Hesap ve veri\n'
              'Hesabınızı ve verilerinizi uygulama içindeki KVKK / hesap silme seçenekleriyle silebilirsiniz.\n\n'
              '7. Değişiklikler\n'
              'Şartlar güncellenebilir. Önemli değişiklikler uygulama içinde duyurulur.\n\n'
              'Bu metin yayın için hazırlanmıştır; kurumsal hukuki danışmanlıkla gözden geçirilmesi önerilir.',
              style: TextStyle(height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
