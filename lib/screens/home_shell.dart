import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/sound_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'reading_result_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _index = 0;
  var _openingPending = false;

  final _pages = const [
    HomeScreen(),
    HistoryScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _openReadyFalIfAny();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      SoundService.instance.stopAll();
    } else if (state == AppLifecycleState.resumed) {
      context.read<AppState>().refreshPendingReveal().then((_) {
        if (mounted) _openReadyFalIfAny();
      });
    }
  }

  Future<void> _openReadyFalIfAny() async {
    if (_openingPending || !mounted) return;
    final state = context.read<AppState>();
    await state.refreshPendingReveal();
    final reading = state.readyUnseenReading;
    if (reading == null || !mounted) return;
    _openingPending = true;
    try {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ReadingResultScreen(reading: reading),
        ),
      );
    } finally {
      _openingPending = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        backgroundColor: AppColors.roast,
        indicatorColor: AppColors.gold.withValues(alpha: 0.40),
        onDestinationSelected: (i) {
          SoundService.instance.playTap();
          setState(() => _index = i);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.coffee_outlined),
            selectedIcon: Icon(Icons.coffee_rounded),
            label: 'Fal',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'Geçmiş',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Ayarlar',
          ),
        ],
      ),
    );
  }
}
