import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../widgets/coffee_background.dart';
import '../onboarding_screen.dart';

class KvkkScreen extends StatelessWidget {
  const KvkkScreen({super.key});

  Future<void> _deleteFromHere(BuildContext context) async {
    final state = context.read<AppState>();
    if (!state.auth.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silme için önce giriş yapmalısın.')),
      );
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Verilerimi sil'),
        content: const Text(
          'Sunucudaki fal kayıtların, fincan görsellerin ve hesabın silinir. '
          'Geri alınamaz.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await state.deleteAccountAndData();
      if (!context.mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
        (_) => false,
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silme tamamlanamadı. Ayarlar’dan tekrar deneyebilirsin.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('KVKK Aydınlatma')),
      body: CoffeeBackground(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Kişisel Verilerin Korunması (KVKK)\n',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const Text(
              'Veri sorumlusu: FALCI BABA uygulaması işletmecisi.\n\n'
              '1) İşlenen veriler\n'
              '• Hesap: e-posta, Google hesap kimliği (giriş için)\n'
              '• Profil: ad/lakap, isteğe bağlı doğum yılı, ilişki durumu, fal odağı, kısa niyet\n'
              '• İçerik: fincan fotoğrafları, fal metinleri, tarot seçimleri\n'
              '• Teknik: cihaz/uygulama kimliği, kota kullanımı, hata günlükleri (güvenlik)\n'
              '• Reklam: AdMob reklam kimliği (ödüllü reklam için)\n\n'
              '2) Amaçlar ve hukuki sebep\n'
              '• Fal hizmetinin sunulması (sözleşmenin ifası)\n'
              '• Günlük hak / reklam ödülü yönetimi (hizmetin ifası)\n'
              '• Güvenlik, kötüye kullanımın önlenmesi (meşru menfaat)\n'
              '• Yasal yükümlülükler (saklama/silme talepleri)\n\n'
              '3) Aktarım\n'
              'Veriler Firebase (Google) altyapısında (Auth, Firestore, Storage, Cloud Functions) '
              've Gemini API üzerinden fal üretimi için işlenebilir. Reklam için Google AdMob kullanılır.\n\n'
              '4) Saklama\n'
              'Fal ve görseller hesap silinene veya silme talebi işlenene kadar tutulur. '
              'Hesap silindiğinde sunucudaki fal kayıtları ve cups/{uid}/ altındaki görseller silinir.\n\n'
              '5) Haklarınız (KVKK md. 11)\n'
              'Bilgi alma, erişim, düzeltme, silme, işlemenin kısıtlanması, itiraz. '
              'Uygulama içinden “Hesabı ve verileri sil” ile hesabınızı ve sunucu verilerinizi silebilirsiniz.\n\n'
              '6) Çocuklar\n'
              'Hizmet 13 yaş altı için tasarlanmamıştır.\n\n'
              '7) Önemli uyarı\n'
              'Fal sonuçları eğlence ve ilham amaçlıdır; tıbbi, hukuki veya finansal tavsiye değildir.\n\n'
              'İletişim: uygulama içi ayarlar / Play Store geliştirici iletişim bilgisi.\n\n'
              'Not: Yayına çıkmadan önce avukatınızla gözden geçirmeniz önerilir.',
              style: TextStyle(height: 1.5),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => _deleteFromHere(context),
              icon: const Icon(Icons.delete_forever_outlined),
              label: const Text('Hesabımı ve verilerimi sil'),
            ),
          ],
        ),
      ),
    );
  }
}
