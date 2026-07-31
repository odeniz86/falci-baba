import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'config/app_config.dart';
import 'firebase_options.dart';
import 'app_navigator.dart';
import 'screens/reading_result_screen.dart';
import 'screens/splash_screen.dart';
import 'services/notification_service.dart';
import 'services/rewarded_ad_service.dart';
import 'services/sound_service.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: binding);

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFFF5F2EB),
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  try {
    await initializeDateFormatting('tr_TR');
  } catch (e) {
    debugPrint('locale init: $e');
  }

  final appState = AppState();

  // Ağır işleri (timezone DB, izin diyalogları, reklam) runApp ÖNCESİ yapma —
  // Android "yanıt vermiyor" (ANR) tetikleniyordu.
  try {
    await appState.bootstrap(light: true);
  } catch (e, st) {
    debugPrint('bootstrap hatası (devam): $e\n$st');
  } finally {
    FlutterNativeSplash.remove();
  }

  runApp(
    ChangeNotifierProvider.value(
      value: appState,
      child: const FalciBabaApp(),
    ),
  );

  unawaited(_deferredStartup(appState));
}

Future<void> _deferredStartup(AppState appState) async {
  // İlk kare çizilsin
  await Future<void>.delayed(const Duration(milliseconds: 400));

  if (!AppConfig.useMock) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (e, st) {
      debugPrint('Firebase init başarısız: $e\n$st');
    }
  }

  try {
    await NotificationService.instance.initLocal();
    NotificationService.instance.onNotificationTap = (payload) {
      if (payload == NotificationService.payloadFortuneReady) {
        unawaited(_openFortuneFromNotification(appState));
      }
    };
    await NotificationService.instance.deliverPendingFortuneReadyIfDue();
  } catch (e) {
    debugPrint('Yerel bildirim init atlandı: $e');
  }

  if (!AppConfig.useMock) {
    try {
      await NotificationService.instance.initFcm();
    } catch (e) {
      debugPrint('FCM init atlandı: $e');
    }
  }

  if (!AppConfig.useMock) {
    try {
      await RewardedAdService.initialize();
    } catch (e) {
      debugPrint('Ads init atlandı: $e');
    }
  }

  try {
    await SoundService.instance.init();
  } catch (e) {
    debugPrint('Ses init atlandı: $e');
  }

  try {
    await appState.bootstrap(light: false);
  } catch (e, st) {
    debugPrint('tam bootstrap: $e\n$st');
  }
}

Future<void> _openFortuneFromNotification(AppState appState) async {
  try {
    await appState.refreshPendingReveal();
    final reading = appState.readyUnseenReading ?? appState.lastReading;
    if (reading == null) return;
    final nav = appNavigatorKey.currentState;
    if (nav == null) return;
    // Zaten sonuç ekranındaysa tekrar açma
    await nav.push(
      MaterialPageRoute(
        builder: (_) => ReadingResultScreen(reading: reading),
      ),
    );
  } catch (e) {
    debugPrint('Bildirimden fal açma: $e');
  }
}

class FalciBabaApp extends StatelessWidget {
  const FalciBabaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        return MaterialApp(
          navigatorKey: appNavigatorKey,
          title: AppConfig.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.of(state.ritual),
          home: const SplashScreen(),
        );
      },
    );
  }
}
