import 'package:falci_baba/config/app_config.dart';
import 'package:falci_baba/screens/onboarding_screen.dart';
import 'package:falci_baba/state/app_state.dart';
import 'package:falci_baba/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Onboarding FALCI BABA markasını gösterir', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.bootstrap();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const OnboardingScreen(),
        ),
      ),
    );

    expect(find.text(AppConfig.appName), findsOneWidget);
    expect(find.textContaining('eğlence'), findsWidgets);
  });
}
