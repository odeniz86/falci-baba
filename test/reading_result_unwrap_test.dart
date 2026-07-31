import 'package:falci_baba/models/fal_context.dart';
import 'package:falci_baba/models/fal_focus.dart';
import 'package:falci_baba/models/fal_reading.dart';
import 'package:falci_baba/screens/reading_result_screen.dart';
import 'package:falci_baba/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('kesik JSON ekranda düzgün fal metni gösterir', (tester) async {
    const broken =
        '{"validCup":true,"text":"Hoş geldin Eslem evladım, şöyle bir yakından baktım da fincanındaki';

    final reading = FalReading(
      id: 'test-1',
      text: broken,
      createdAt: DateTime.now(),
      context: const FalContext(name: 'Eslem', focus: FalFocus.genel),
      needsRetake: true, // sunucu yanlışlıkla retake demiş olsa bile
    );

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: MaterialApp(
          home: ReadingResultScreen(reading: reading),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('validCup'), findsNothing);
    expect(find.textContaining('Hoş geldin Eslem'), findsOneWidget);
    expect(find.text('Yeniden çekim'), findsNothing);
    expect(find.text('Falın'), findsOneWidget);
  });
}
