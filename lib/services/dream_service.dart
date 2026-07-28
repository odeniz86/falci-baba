import '../models/fal_context.dart';
import 'dream_dictionary.dart';

/// Rüya tabiri — yerel sözlük (AI maliyeti yok).
class DreamService {
  Future<DreamReading> interpret({
    required String dreamText,
    required FalContext context,
    String feeling = '',
    List<String> extraSymbols = const [],
  }) async {
    final cleaned = dreamText.trim();
    if (cleaned.length < 8 && extraSymbols.isEmpty) {
      throw Exception('Rüyanı biraz daha ayrıntılı yaz veya sembol seç.');
    }

    await Future<void>.delayed(const Duration(milliseconds: 700));
    final name = context.name.trim().isEmpty ? 'Canım' : context.name.trim();
    return DreamReading.local(
      dream: cleaned.isEmpty ? extraSymbols.join(', ') : cleaned,
      name: name,
      feeling: feeling,
      extraSymbols: extraSymbols,
    );
  }
}
