import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/cup_symbols.dart';
import '../screens/premium_screen.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'primary_cta.dart';

/// Kahve falı sonuç ekranında seçilen sembol yorumu.
/// Ücretsiz: reklamla açılır. Premium: anında açık.
class CupSymbolRevealCard extends StatefulWidget {
  const CupSymbolRevealCard({super.key, required this.symbolId});

  final String symbolId;

  @override
  State<CupSymbolRevealCard> createState() => _CupSymbolRevealCardState();
}

class _CupSymbolRevealCardState extends State<CupSymbolRevealCard> {
  var _unlocked = false;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = context.read<AppState>();
      if (state.isPremium) {
        setState(() => _unlocked = true);
      } else {
        state.rewardedAds.preload();
      }
    });
  }

  Future<void> _unlockWithAd() async {
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.roast,
        title: Text(
          'Sembol yorumu',
          style: TextStyle(color: AppColors.foam),
        ),
        content: Text(
          'Fincanda beliren sembolün ekstra derin yorumunu açmak için kısa bir reklam izle.\n\n'
          'Falının geri kalanı zaten açık — bu isteğe bağlı.\n'
          'Premium’da sembol yorumları da anında açılır.',
          style: TextStyle(color: AppColors.foam, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'premium'),
            child: const Text('Premium'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, 'ad'),
            child: const Text('Reklamı izle'),
          ),
        ],
      ),
    );
    if (!mounted || choice == null) return;

    if (choice == 'premium') {
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const PremiumScreen()),
      );
      if (!mounted) return;
      if (context.read<AppState>().isPremium) {
        setState(() => _unlocked = true);
      }
      return;
    }

    setState(() => _busy = true);
    final rewarded = await context.read<AppState>().rewardedAds.showForReward();
    if (!mounted) return;
    setState(() => _busy = false);

    if (!rewarded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reklam tamamlanmadı. Biraz sonra tekrar dene.'),
        ),
      );
      return;
    }
    setState(() => _unlocked = true);
  }

  @override
  Widget build(BuildContext context) {
    final symbol = CupSymbolCatalog.byId(widget.symbolId);
    if (symbol == null) return const SizedBox.shrink();

    final premium = context.watch<AppState>().isPremium;
    final open = _unlocked || premium;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.roast.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.kraft.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(symbol.emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Telve sembolü · ${symbol.name}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.foam,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              if (!open)
                Icon(
                  Icons.lock_rounded,
                  color: AppColors.kraft.withValues(alpha: 0.9),
                  size: 20,
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (open)
            Text(
              symbol.reading,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.foam,
                    height: 1.5,
                  ),
            )
          else ...[
            Text(
              'Ekstra: ${symbol.name} sembolünün derin yorumu kilitli. '
              'Falının tamamını yukarıda okudun; istersen kısa reklamla bunu da aç.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.foam.withValues(alpha: 0.8),
                    height: 1.4,
                  ),
            ),
            const SizedBox(height: 14),
            if (_busy)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                ),
              )
            else
              PrimaryCta(
                label: 'Reklam izle · yorumu aç',
                icon: Icons.play_circle_outline_rounded,
                onPressed: _unlockWithAd,
              ),
          ],
        ],
      ),
    );
  }
}
