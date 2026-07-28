import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_config.dart';
import '../services/sound_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../theme/brand_theme.dart';
import '../widgets/brand_assets.dart';
import '../widgets/coffee_background.dart';
import 'capture_screen.dart';
import 'dream_screen.dart';
import 'horoscope_screen.dart';
import 'profile_form_screen.dart';
import 'reading_result_screen.dart';
import 'special_session_screen.dart';
import 'tarot_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static String _greeting(String? name) {
    final n = (name == null || name.trim().isEmpty) ? null : name.trim();
    final hour = DateTime.now().hour;
    final mood = hour < 12
        ? 'sabahın enerjisi içimde'
        : hour < 18
            ? 'bugün senin için içimden çok güzel şeyler geçiyor'
            : 'gece yıldızları senin için fısıldıyor';
    if (n == null) {
      return 'Hoş geldin… $mood.';
    }
    return '$mood.';
  }

  static String _headline(String? name) {
    final n = (name == null || name.trim().isEmpty) ? null : name.trim();
    if (n == null) return 'Hoş geldin';
    return 'Merhaba, $n';
  }

  Future<void> _startCoffee(
    BuildContext context,
    AppState state, {
    bool special = false,
  }) async {
    await state.setRitual(RitualKind.coffee);
    if (!context.mounted) return;
    final needsProfile = state.profile == null ||
        (state.displayName == null || state.displayName!.isEmpty);
    if (needsProfile) {
      final ok = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => const ProfileFormScreen(),
        ),
      );
      if (ok != true || !context.mounted) return;
    }
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CaptureScreen(specialTier: special),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final name = state.displayName;
    final last = state.history.isNotEmpty ? state.history.first : null;

    return CoffeeBackground(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.gold, width: 2.2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.gold.withValues(alpha: 0.35),
                        blurRadius: 14,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      BrandAssets.avatar,
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -0.35),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _headline(name),
                        style:
                            Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: AppColors.foam,
                                  fontWeight: FontWeight.w800,
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _greeting(name),
                        style:
                            Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.foam,
                                  height: 1.35,
                                ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (state.readyUnseenReading != null) ...[
              Material(
                color: AppColors.gold.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    SoundService.instance.playTap();
                    final reading = state.readyUnseenReading!;
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            ReadingResultScreen(reading: reading),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: Row(
                      children: [
                        Icon(Icons.auto_awesome, color: AppColors.gold),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Falın hazır — dokun ve oku',
                            style: TextStyle(
                              color: AppColors.foam,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        Icon(Icons.chevron_right, color: AppColors.foam),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (state.isPremium) ...[
              _InfoChip(
                label: 'Premium aktif · sınırsız fal',
                icon: Icons.workspace_premium_outlined,
              ),
              const SizedBox(height: 12),
            ] else if (AppConfig.enforceDailyQuota) ...[
              _InfoChip(
                label: state.remainingQuota > 0
                    ? 'Kalan hak: ${state.remainingQuota}'
                    : (state.quotaRenewAt != null
                        ? 'Hak yenilenme: ${_renewLabel(state.quotaRenewAt!)}'
                        : 'Hak doldu · reklam veya Premium'),
                icon: Icons.local_cafe_outlined,
              ),
              const SizedBox(height: 12),
            ],
            _InfoChip(
              label: state.profile == null
                  ? 'Kendini tanıt — falında adın geçsin'
                  : 'Odak: ${state.profile!.focus.label} · ${state.profile!.relationship.label}',
              icon: Icons.auto_awesome_outlined,
            ),
            if (last != null) ...[
              const SizedBox(height: 12),
              _InfoChip(
                label:
                    'Son falın: ${last.focusLabel} · ${_shortDate(last.createdAt)}',
                icon: Icons.history_rounded,
              ),
            ],
            const SizedBox(height: 22),
            _ServiceCard(
              emoji: '☕',
              title: 'Kahve falı',
              subtitle: 'Fincanın fotoğrafını çek, falını oku',
              primary: true,
              onTap: () => _startCoffee(context, state),
            ),
            const SizedBox(height: 12),
            _ServiceCard(
              emoji: '✨',
              title: 'Özel Seans',
              subtitle: 'Uzman falcıları seçerek falına baktır',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const SpecialSessionScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _ServiceCard(
              emoji: '🃏',
              title: 'Kart falı',
              subtitle: 'Kartlara dokun, 3 tane seç, yorumunu gör',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const TarotScreen()),
                );
              },
            ),
            const SizedBox(height: 12),
            _ServiceCard(
              emoji: '😴',
              title: 'Rüya tabiri',
              subtitle: 'Sembol ara veya anlat · kısa reklam sonrası tabir',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const DreamScreen()),
                );
              },
            ),
            const SizedBox(height: 12),
            _ServiceCard(
              emoji: '🌟',
              title: 'Günlük burç',
              subtitle: 'Burcunu seç, kısa reklam sonrası yorumunu oku',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const HoroscopeScreen()),
                );
              },
            ),
            const SizedBox(height: 16),
            if (!state.isPremium)
              TextButton.icon(
                onPressed: () async {
                  final ok = await state.watchAdForFortune();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ok
                            ? 'Aferin! +1 fal hakkı eklendi.'
                            : 'Reklam izlenemedi. Biraz sonra dene.',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.ondemand_video_outlined),
                label: const Text('Reklam izle → +1 fal hakkı'),
              ),
            TextButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ProfileFormScreen()),
                );
              },
              icon: const Icon(Icons.person_outline_rounded),
              label: Text(
                name == null
                    ? 'Profilini düzenle'
                    : 'Profilini düzenle ($name)',
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _shortDate(DateTime d) {
    return '${d.day}.${d.month}.${d.year}';
  }

  static String _renewLabel(DateTime d) {
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '${d.day}.${d.month} $h:$m';
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.primary = false,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final bg = primary ? AppColors.caramel : AppColors.roast;
    final titleColor = primary ? AppColors.onAccent : AppColors.foam;
    final subColor = primary
        ? AppColors.onAccent.withValues(alpha: 0.88)
        : AppColors.foam.withValues(alpha: 0.72);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () {
          SoundService.instance.playTap();
          onTap();
        },
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: primary
                ? null
                : Border.all(color: AppColors.bean.withValues(alpha: 0.85)),
          ),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 32)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: titleColor,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: subColor,
                            height: 1.25,
                          ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: titleColor.withValues(alpha: 0.7),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.roast.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.bean.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: icon == Icons.local_cafe_outlined ||
                    icon == Icons.workspace_premium_outlined
                ? AppColors.gold
                : AppColors.kraft,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.foam,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
