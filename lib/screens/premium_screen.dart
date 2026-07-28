import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_config.dart';
import '../config/subscription_plans.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/coffee_background.dart';
import '../widgets/primary_cta.dart';
import 'special_session_screen.dart';

/// Premium abonelik satış ekranı + Play Billing.
class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  String _selectedId = 'monthly';

  SubscriptionPlan get _selected =>
      SubscriptionCatalog.plans.firstWhere((p) => p.id == _selectedId);

  Future<void> _subscribe() async {
    final state = context.read<AppState>();
    final err = await state.purchasePremium(_selected);
    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      return;
    }
    if (state.isPremium) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hoş geldin Premium’a — falın açık.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Ödeme penceresi açıldı. Tamamlanınca Premium otomatik aktif olur.',
          ),
        ),
      );
    }
  }

  Future<void> _restore() async {
    final state = context.read<AppState>();
    final err = await state.restorePremium();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          err ??
              (state.isPremium
                  ? 'Aboneliğin geri yüklendi.'
                  : 'Aktif abonelik yok.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final name = state.displayName;
    final billing = state.billing;

    if (state.isPremium) {
      return Scaffold(
        appBar: AppBar(title: const Text('Falcı Baba Premium')),
        body: CoffeeBackground(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.workspace_premium_rounded,
                    color: AppColors.gold, size: 48),
                const SizedBox(height: 16),
                Text(
                  name == null
                      ? 'Premium aktifsın'
                      : '$name, Premium aktifsın',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppColors.foam,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Sınırsız fal, reklamsız deneyim ve sana özel bakış açık.\n'
                  'İptal için: Google Play → Abonelikler.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.45,
                      ),
                ),
                const Spacer(),
                  PrimaryCta(
                  label: 'Özel Seans’a git',
                  icon: Icons.auto_awesome,
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => const SpecialSessionScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: state.billingBusy ? null : _restore,
                  child: const Text('Satın alımları yenile'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Falcı Baba Premium')),
      body: CoffeeBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Text(
              name == null
                  ? 'Senin için özel bir yer ayırdım'
                  : '$name, senin için özel bir yer ayırdım',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.foam,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
            ),
            const SizedBox(height: 10),
            Text(
              'Falcı Baba Premium ile falın her zaman açık, reklam yok, '
              'bakış daha kişisel. İstediğin zaman iptal edebilirsin.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.foam.withValues(alpha: 0.9),
                    height: 1.45,
                  ),
            ),
            const SizedBox(height: 20),
            ...SubscriptionCatalog.benefits.map(
              (b) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_circle, color: AppColors.gold, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        b,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.foam,
                              height: 1.35,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Planını seç',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            ...SubscriptionCatalog.plans.map((plan) {
              final selected = plan.id == _selectedId;
              final price = billing.displayPrice(plan);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: selected
                      ? AppColors.caramel.withValues(alpha: 0.35)
                      : AppColors.roast.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => setState(() => _selectedId = plan.id),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected
                              ? AppColors.gold
                              : AppColors.bean.withValues(alpha: 0.7),
                          width: selected ? 1.8 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            selected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            color: selected ? AppColors.gold : AppColors.kraft,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      plan.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: AppColors.foam,
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    if (plan.badge != null) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.gold
                                              .withValues(alpha: 0.2),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          plan.badge!,
                                          style: TextStyle(
                                            color: AppColors.gold,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  plan.periodLabel,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: AppColors.foam
                                            .withValues(alpha: 0.7),
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                price,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      color: AppColors.foam,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                              Text(
                                plan.perMonthLabel,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: AppColors.foam
                                          .withValues(alpha: 0.65),
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),
            PrimaryCta(
              label: state.billingBusy
                  ? 'İşleniyor…'
                  : 'Premium’a geç · ${billing.displayPrice(_selected)}',
              icon: Icons.workspace_premium_rounded,
              busy: state.billingBusy,
              onPressed: state.billingBusy ? null : _subscribe,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: state.billingBusy ? null : _restore,
              child: const Text('Satın alımları geri yükle'),
            ),
            const SizedBox(height: 8),
            Text(
              'Ödeme Google Play üzerinden alınır. Otomatik yenilenir; '
              'Play → Abonelikler’den iptal edebilirsin. '
              'Fiyatlar rakip fal uygulamalarının yaklaşık yarısıdır.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.foam.withValues(alpha: 0.65),
                    height: 1.4,
                  ),
            ),
            if (AppConfig.useMock) ...[
              const SizedBox(height: 10),
              Text(
                'Geliştirme (mock): Mağaza yoksa abonelik yerel olarak açılır — test içindir.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.gold.withValues(alpha: 0.85),
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
