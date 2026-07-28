import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'brand_assets.dart';

/// Tam ekran Falcı Baba görseli + arka plandaki ışıkların nefes alan opacity animasyonu.
class MagicalWelcomeLayer extends StatefulWidget {
  const MagicalWelcomeLayer({
    super.key,
    this.fit = BoxFit.cover,
    this.showVignette = true,
  });

  final BoxFit fit;
  final bool showVignette;

  @override
  State<MagicalWelcomeLayer> createState() => _MagicalWelcomeLayerState();
}

class _MagicalWelcomeLayerState extends State<MagicalWelcomeLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_pulse.value);
        final glowA = 0.18 + (t * 0.42);
        final starA = 0.12 + ((1 - t) * 0.38);

        return Stack(
          fit: StackFit.expand,
          children: [
            // cover + hafif yukarı hizalama; görseldeki tek marka satırı kalsın,
            // üzerine kodla ikinci bir başlık basılmasın.
            Image.asset(
              BrandAssets.welcome,
              fit: widget.fit,
              alignment: const Alignment(0, -0.08),
              filterQuality: FilterQuality.medium,
            ),
            // Sihirli dalga / hale parıltısı
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.05, -0.25),
                    radius: 0.85,
                    colors: [
                      AppColors.glow.withValues(alpha: glowA * 0.55),
                      AppColors.blush.withValues(alpha: glowA * 0.22),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.35, 1.0],
                  ),
                ),
              ),
            ),
            // Yıldız / kenar ışığı
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-0.6, -0.7),
                    radius: 0.7,
                    colors: [
                      AppColors.kraft.withValues(alpha: starA * 0.35),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.7, -0.55),
                    radius: 0.55,
                    colors: [
                      AppColors.blushSoft.withValues(alpha: starA * 0.28),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            if (widget.showVignette)
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.night.withValues(alpha: 0.15),
                        Colors.transparent,
                        AppColors.night.withValues(alpha: 0.55),
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
