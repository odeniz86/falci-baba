import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../theme/app_theme.dart';
import '../widgets/coffee_background.dart';
import '../widgets/primary_cta.dart';
import 'auth_screen.dart';
import 'legal/kvkk_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CoffeeBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Image.asset(
                          'assets/img/falcibabaikon.jpeg',
                          height: 148,
                          width: 148,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      AppConfig.appName,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: AppColors.cream,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Fincanın dilini dinle.',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: AppColors.glow,
                          ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Fotoğrafını çek, sıcak ve dengeli bir yorum al. '
                      'Devam etmek için giriş yapman gerekir.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppColors.steam.withValues(alpha: 0.9),
                            height: 1.45,
                          ),
                    ),
                    const Spacer(),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.mist.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.indigo.withValues(alpha: 0.7),
                        ),
                      ),
                      child: Text(
                        AppConfig.entertainmentNote,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.cream.withValues(alpha: 0.8),
                              height: 1.4,
                            ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    PrimaryCta(
                      label: 'Giriş yap / Kayıt ol',
                      icon: Icons.login_rounded,
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const AuthScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const KvkkScreen(),
                          ),
                        );
                      },
                      child: const Text('KVKK aydınlatma metni'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
