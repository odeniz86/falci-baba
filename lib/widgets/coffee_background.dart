import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/brand_theme.dart';

class CoffeeBackground extends StatelessWidget {
  const CoffeeBackground({super.key, required this.child, this.brand});

  final Widget child;
  final BrandTheme? brand;

  @override
  Widget build(BuildContext context) {
    final b = brand ?? activeBrandTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            b.gradientTop,
            b.night,
            b.gradientBottom,
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -80,
            right: -40,
            child: _Blob(
              size: 220,
              color: b.blushSoft.withValues(alpha: 0.55),
            ),
          ),
          Positioned(
            bottom: 50,
            left: -60,
            child: _Blob(
              size: 240,
              color: b.glow.withValues(alpha: 0.12),
            ),
          ),
          Positioned(
            top: 220,
            left: 50,
            child: _Blob(
              size: 100,
              color: b.mystic.withValues(alpha: 0.06),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}
