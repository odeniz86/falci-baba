import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_config.dart';
import '../services/horoscope_service.dart';
import '../services/sound_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/coffee_background.dart';
import '../widgets/primary_cta.dart';

class HoroscopeScreen extends StatefulWidget {
  const HoroscopeScreen({super.key});

  @override
  State<HoroscopeScreen> createState() => _HoroscopeScreenState();
}

class _HoroscopeScreenState extends State<HoroscopeScreen> {
  final _service = HoroscopeService();
  HoroscopeReading? _reading;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<AppState>();
      state.rewardedAds.preload();
      state.refreshQuota();
    });
  }

  Future<void> _unlockReading(ZodiacSign sign) async {
    SoundService.instance.playTap();
    final state = context.read<AppState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.roast,
        title: Text(
          '${sign.emoji} ${sign.name}',
          style: TextStyle(color: AppColors.foam),
        ),
        content: Text(
          'Kısa bir reklam izle; burç yorumun açılsın ve +1 fal hakkı kazanasın.\n\n'
          'Kalan fal hakkın: ${state.isPremium ? 'sınırsız' : state.remainingQuota}',
          style: TextStyle(color: AppColors.foam, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reklamı izle · +1 hak'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _busy = true);
    // Ödüllü reklam + fal hakkı (grantBonus)
    final rewarded = await state.watchAdForFortune();
    if (!mounted) return;

    if (!rewarded) {
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            state.errorMessage ??
                'Reklam tamamlanmadı. Biraz sonra tekrar dene.',
          ),
        ),
      );
      return;
    }

    final reading = _service.readingFor(sign);
    setState(() {
      _reading = reading;
      _busy = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          state.isPremium
              ? 'Yorumun hazır.'
              : 'Yorum açıldı · Kalan hak: ${state.remainingQuota}',
        ),
      ),
    );
  }

  void _backToPick() {
    setState(() => _reading = null);
    context.read<AppState>().rewardedAds.preload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_reading == null ? 'Günlük burç' : _reading!.sign.name),
        leading: _reading != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: _backToPick,
              )
            : null,
      ),
      body: CoffeeBackground(
        child: SafeArea(
          child: _busy
              ? const Center(child: CircularProgressIndicator())
              : _reading != null
                  ? _ReadingView(reading: _reading!, onAgain: _backToPick)
                  : _SignPicker(onPick: _unlockReading),
        ),
      ),
    );
  }
}

class _SignPicker extends StatelessWidget {
  const _SignPicker({required this.onPick});

  final ValueChanged<ZodiacSign> onPick;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Text(
          'Burcunu seç',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.foam,
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'Reklam izle → yorum açılsın ve +1 fal hakkı kazanasın.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.foam.withValues(alpha: 0.9),
                height: 1.35,
              ),
        ),
        const SizedBox(height: 12),
        if (state.isPremium)
          _QuotaBanner(
            label: 'Premium · sınırsız fal hakkı',
            icon: Icons.workspace_premium_outlined,
          )
        else if (AppConfig.enforceDailyQuota)
          _QuotaBanner(
            label: state.remainingQuota > 0
                ? 'Kalan fal hakkı: ${state.remainingQuota}'
                : (state.quotaRenewAt != null
                    ? 'Hak yenilenme: ${_renewLabel(state.quotaRenewAt!)}'
                    : 'Hak doldu · reklam izle veya Premium'),
            icon: Icons.local_cafe_outlined,
          ),
        const SizedBox(height: 18),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: HoroscopeService.signs.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.92,
          ),
          itemBuilder: (context, i) {
            final sign = HoroscopeService.signs[i];
            return Material(
              color: AppColors.roast.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: () => onPick(sign),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.bean.withValues(alpha: 0.8),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(sign.emoji, style: const TextStyle(fontSize: 28)),
                      const SizedBox(height: 6),
                      Text(
                        sign.name,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.foam,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        sign.dates,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.foam.withValues(alpha: 0.7),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  static String _renewLabel(DateTime d) {
    final now = DateTime.now();
    final left = d.difference(now);
    if (left.isNegative) return 'yakında';
    final h = left.inHours;
    final m = left.inMinutes.remainder(60);
    if (h > 0) return '$h sa $m dk';
    return '$m dk';
  }
}

class _QuotaBanner extends StatelessWidget {
  const _QuotaBanner({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.roast.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.bean.withValues(alpha: 0.8)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.caramel, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.foam,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadingView extends StatelessWidget {
  const _ReadingView({required this.reading, required this.onAgain});

  final HoroscopeReading reading;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final s = reading.sign;
    final state = context.watch<AppState>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        if (!state.isPremium && AppConfig.enforceDailyQuota) ...[
          _QuotaBanner(
            label: 'Kalan fal hakkı: ${state.remainingQuota}',
            icon: Icons.local_cafe_outlined,
          ),
          const SizedBox(height: 14),
        ],
        Text(
          '${s.emoji} ${s.name} · ${reading.dateLabel}',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.foam,
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          '${s.element} elementi · Yönetici: ${s.ruler} · ${s.modality}',
          style: TextStyle(
            color: AppColors.foam.withValues(alpha: 0.8),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          reading.text,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.foam,
                height: 1.55,
              ),
        ),
        const SizedBox(height: 18),
        _Section(title: '♡ Aşk & bağlar', body: reading.love),
        _Section(title: '✦ İş & yol', body: reading.career),
        _Section(title: '☽ Enerji & beden', body: reading.energy),
        _Section(title: '✧ Günün tılsımı', body: reading.tip),
        const SizedBox(height: 8),
        Text(
          'Eğlence ve ilham amaçlıdır; kesin kehanet değildir.',
          style: TextStyle(
            color: AppColors.foam.withValues(alpha: 0.55),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 16),
        PrimaryCta(
          label: 'Başka burç seç',
          icon: Icons.auto_awesome,
          onPressed: onAgain,
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.roast.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.bean.withValues(alpha: 0.75)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: AppColors.mystic,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: TextStyle(
                color: AppColors.foam,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
