import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_config.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/coffee_background.dart';
import 'auth_screen.dart';
import 'legal/kvkk_screen.dart';
import 'legal/terms_screen.dart';
import 'live_reader_soon_screen.dart';
import 'onboarding_screen.dart';
import 'premium_screen.dart';
import '../services/notification_service.dart';
import '../services/sound_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  var _soundOn = SoundService.instance.enabled;
  var _deleting = false;

  Future<void> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hesabı ve verileri sil'),
        content: const Text(
          'Fincan fotoğrafların, fal kayıtların ve hesabın kalıcı olarak silinir. '
          'Bu işlem geri alınamaz.',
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
    if (ok != true || !mounted) return;

    setState(() => _deleting = true);
    try {
      await context.read<AppState>().deleteAccountAndData();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
        (_) => false,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Silme tamamlanamadı. Yakın zamanda giriş yaptıysan tekrar dene; '
            'Google hesabında yeniden doğrulama gerekebilir.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final loggedIn = state.auth.isLoggedIn;

    return CoffeeBackground(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'Ayarlar',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppColors.foam,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: SwitchListTile(
                secondary: const Icon(Icons.music_note_outlined),
                title: const Text('Mistik sesler'),
                subtitle: const Text('Açılış, tuş ve bekleme müzikleri'),
                value: _soundOn,
                onChanged: (v) async {
                  await SoundService.instance.setEnabled(v);
                  if (v) SoundService.instance.playTap();
                  setState(() => _soundOn = v);
                },
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.hearing_outlined),
                title: const Text('Sesleri test et'),
                subtitle: const Text('Tıng + açılış müziğini çalar'),
                onTap: () async {
                  final msg = await SoundService.instance.testAll();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(msg)),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.bean,
                  child: Icon(Icons.person, color: AppColors.gold),
                ),
                title: Text(
                  state.displayName ??
                      (loggedIn ? 'İsimsiz hesap' : 'Misafir'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  AppConfig.useMock
                      ? 'Mock mod · yerel profil'
                      : (loggedIn
                          ? (state.auth.currentUser?.email ?? 'Oturum açık')
                          : 'Fal için giriş gerekli'),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.workspace_premium_outlined),
                    title: Text(
                      state.isPremium
                          ? 'Premium aktif'
                          : 'Falcı Baba Premium',
                    ),
                    subtitle: Text(
                      state.isPremium
                          ? 'Sınırsız fal · reklamsız'
                          : 'Haftalık · aylık · 3 aylık · yıllık abonelik',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const PremiumScreen()),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.ondemand_video_outlined),
                    title: const Text('Reklam izle — +1 fal'),
                    subtitle: Text('Kalan hak: ${state.remainingQuota}'),
                    onTap: () async {
                      final ok = await state.watchAdForFortune();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? 'Hak eklendi canım.'
                                : (state.errorMessage ??
                                    'Reklam şu an yok; sonra dene.'),
                          ),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.login_rounded),
                    title: Text(loggedIn ? 'Hesap yönetimi' : 'Giriş yap'),
                    subtitle: Text(
                      loggedIn
                          ? 'Çıkış / hesap işlemleri'
                          : 'Fal için giriş gerekli',
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AuthScreen()),
                      );
                    },
                  ),
                  if (loggedIn && !AppConfig.useMock) ...[
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.logout),
                      title: const Text('Çıkış yap'),
                      onTap: () async {
                        await state.signOut();
                        if (!context.mounted) return;
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const AuthScreen()),
                          (_) => false,
                        );
                      },
                    ),
                    ListTile(
                      leading: Icon(
                        Icons.delete_forever_outlined,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      title: Text(
                        'Hesabı ve verileri sil',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      subtitle: const Text('KVKK silme hakkı'),
                      enabled: !_deleting,
                      onTap: _confirmDelete,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.notifications_outlined),
                    title: const Text('Bildirim dene'),
                    subtitle: const Text('“Fincanın soğudu, falın hazır!”'),
                    onTap: () async {
                      try {
                        await NotificationService.instance.showLocalDemo();
                      } catch (_) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Bildirim izni veya kurulum gerekli.'),
                          ),
                        );
                      }
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.support_agent_outlined),
                    title: const Text('Canlı yorumcu'),
                    subtitle: const Text('Yakında'),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const LiveReaderSoonScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: const Text('KVKK Aydınlatma'),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const KvkkScreen()),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: const Text('Kullanım şartları'),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const TermsScreen()),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              AppConfig.entertainmentNote,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.foam.withValues(alpha: 0.65),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
