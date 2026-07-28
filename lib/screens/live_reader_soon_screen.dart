import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/coffee_background.dart';
import '../widgets/primary_cta.dart';

/// Canlı yorumcu — operasyon hazır olana kadar bekleme ekranı.
class LiveReaderSoonScreen extends StatelessWidget {
  const LiveReaderSoonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Canlı yorumcu')),
      body: CoffeeBackground(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Yakında',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppColors.foam,
                    ),
              ),
              const SizedBox(height: 12),
              Text(
                'Gerçek yorumcularla sohbet ve sesli fal için altyapı hazırlanıyor. '
                'Şimdilik AI falın sıcak ve samimi kalsın canım.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.foam,
                      height: 1.5,
                    ),
              ),
              const Spacer(),
              PrimaryCta(
                label: 'Anladım',
                icon: Icons.favorite_outline,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
