import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/sound_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/magical_welcome_layer.dart';
import 'auth_screen.dart';
import 'home_shell.dart';
import 'onboarding_screen.dart';

/// Marka açılış ekranı — yalnızca görsel (üstüne metin yok).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    Future<void>.microtask(() => SoundService.instance.playSplash());
    _goNext();
  }

  Future<void> _goNext() async {
    await Future<void>.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;
    final state = context.read<AppState>();
    // Hafif bootstrap bitsin
    var guard = 0;
    while (state.loading && guard < 40) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      guard++;
      if (!mounted) return;
    }
    final Widget next;
    if (!state.onboardingDone) {
      next = const OnboardingScreen();
    } else if (state.needsLogin) {
      next = const AuthScreen();
    } else {
      next = const HomeShell();
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) => next,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 550),
      ),
    );
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Üstte / altta ekstra "FALCI BABA" Text widget'ı YOK —
    // marka yazısı yalnızca assets görselinin içinde.
    return Scaffold(
      backgroundColor: AppColors.night,
      body: FadeTransition(
        opacity: CurvedAnimation(parent: _enter, curve: Curves.easeOut),
        child: const MagicalWelcomeLayer(),
      ),
    );
  }
}
