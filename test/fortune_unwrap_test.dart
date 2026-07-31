import 'package:falci_baba/services/fal_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('kesik JSON: text çıkarır ve validCup=true', () {
    const raw =
        '{"validCup":true,"text":"Hoş geldin Eslem evladım, şöyle bir yakından baktım da fincanındaki';
    final u = FalService.unwrapFortuneText(raw);
    expect(u.validCup, isTrue);
    expect(u.text.startsWith('Hoş geldin Eslem'), isTrue);
    expect(u.text.contains('validCup'), isFalse);
    expect(u.text.trimLeft().startsWith('{'), isFalse);
  });

  test('geçerli iç içe JSON', () {
    const raw =
        '{"validCup":true,"text":"Fincanında yol var canım.","sections":{}}';
    final u = FalService.unwrapFortuneText(raw);
    expect(u.validCup, isTrue);
    expect(u.text, 'Fincanında yol var canım.');
  });

  test('validCup false → nazik mesaj, JSON yok', () {
    const raw = '{"validCup":false,"text":"Tekrar çek canım"}';
    final u = FalService.unwrapFortuneText(raw);
    expect(u.validCup, isFalse);
    expect(u.text, 'Tekrar çek canım');
  });
}
