import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/expert_reader.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../theme/brand_theme.dart';
import '../widgets/coffee_background.dart';
import '../widgets/primary_cta.dart';
import 'capture_screen.dart';
import 'premium_screen.dart';
import 'profile_form_screen.dart';
import 'tarot_screen.dart';

/// Özel Seans — uzman falcı seçimi (Premium).
class SpecialSessionScreen extends StatelessWidget {
  const SpecialSessionScreen({super.key});

  Future<void> _onSelect(
    BuildContext context,
    ExpertReader reader,
  ) async {
    final state = context.read<AppState>();
    if (!state.isPremium) {
      final go = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.roast,
          title: Text(
            'Premium özellik',
            style: TextStyle(color: AppColors.foam),
          ),
          content: Text(
            '${reader.name} ile özel seans Premium üyeliğe özeldir.\n\n'
            'Abonelikle uzman falcıları seçebilir, kahve ve kart falına baktırabilirsin.',
            style: TextStyle(color: AppColors.foam, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Premium’a bak'),
            ),
          ],
        ),
      );
      if (go == true && context.mounted) {
        await Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const PremiumScreen()),
        );
      }
      return;
    }

    if (!context.mounted) return;
    final kind = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.roast,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                reader.name,
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                      color: AppColors.foam,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'Hangi fala baksın?',
                style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                      color: AppColors.foam.withValues(alpha: 0.8),
                    ),
              ),
              const SizedBox(height: 16),
              if (reader.doesCoffee)
                ListTile(
                  leading: const Text('☕', style: TextStyle(fontSize: 28)),
                  title: Text('Kahve falı',
                      style: TextStyle(color: AppColors.foam)),
                  subtitle: Text(
                    'Fincan fotoğrafı ile',
                    style: TextStyle(
                      color: AppColors.foam.withValues(alpha: 0.65),
                    ),
                  ),
                  onTap: () => Navigator.pop(ctx, 'coffee'),
                ),
              if (reader.doesTarot)
                ListTile(
                  leading: const Text('🃏', style: TextStyle(fontSize: 28)),
                  title: Text('Kart falı',
                      style: TextStyle(color: AppColors.foam)),
                  subtitle: Text(
                    '3 kart seçimi ile',
                    style: TextStyle(
                      color: AppColors.foam.withValues(alpha: 0.65),
                    ),
                  ),
                  onTap: () => Navigator.pop(ctx, 'tarot'),
                ),
            ],
          ),
        ),
      ),
    );
    if (kind == null || !context.mounted) return;

    if (kind == 'coffee') {
      await state.setRitual(RitualKind.coffee);
      if (!context.mounted) return;
      final needsProfile = state.profile == null ||
          (state.displayName == null || state.displayName!.isEmpty);
      if (needsProfile) {
        final ok = await Navigator.of(context).push<bool>(
          MaterialPageRoute(builder: (_) => const ProfileFormScreen()),
        );
        if (ok != true || !context.mounted) return;
      }
      if (!context.mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => CaptureScreen(
            specialTier: true,
            expert: reader,
          ),
        ),
      );
    } else if (kind == 'tarot') {
      await state.setRitual(RitualKind.tarot);
      if (!context.mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TarotScreen(expert: reader),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final premium = context.watch<AppState>().isPremium;

    return Scaffold(
      appBar: AppBar(title: const Text('Özel Seans')),
      body: CoffeeBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Text(
              'Uzman falcı seç',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.foam,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              premium
                  ? 'Kahve veya kart falı için bir uzman seç; falına onun sesiyle bakılsın.'
                  : 'Uzman falcılar Premium’a özeldir. İstersen önce tanı, sonra abone ol.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.foam.withValues(alpha: 0.85),
                    height: 1.4,
                  ),
            ),
            if (!premium) ...[
              const SizedBox(height: 14),
              PrimaryCta(
                label: 'Premium’a geç',
                icon: Icons.workspace_premium_rounded,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PremiumScreen()),
                  );
                },
              ),
            ],
            const SizedBox(height: 18),
            ...ExpertCatalog.readers.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: AppColors.roast.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _onSelect(context, r),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.bean.withValues(alpha: 0.75),
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(r.emoji, style: const TextStyle(fontSize: 32)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        r.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              color: AppColors.foam,
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                    ),
                                    if (!premium)
                                      Icon(
                                        Icons.lock_outline_rounded,
                                        size: 18,
                                        color: AppColors.gold,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  r.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: AppColors.gold,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  r.blurb,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: AppColors.foam
                                            .withValues(alpha: 0.75),
                                        height: 1.35,
                                      ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Kahve · Kart falı',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: AppColors.foam
                                            .withValues(alpha: 0.55),
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.foam.withValues(alpha: 0.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
