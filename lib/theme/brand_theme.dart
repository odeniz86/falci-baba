import 'package:flutter/material.dart';

/// Uygulamadaki ritüel türü — kahve falı şimdi, tarot sonra.
enum RitualKind {
  coffee,
  tarot,
}

/// Ritüele özel renk token’ları. Ekranlar mümkünse bunları kullanır;
/// eski `AppColors` isimleri de buraya map edilir.
class BrandTheme {
  const BrandTheme({
    required this.kind,
    required this.night,
    required this.surface,
    required this.lilac,
    required this.blush,
    required this.blushSoft,
    required this.kraft,
    required this.foam,
    required this.glow,
    required this.danger,
    required this.gradientTop,
    required this.gradientBottom,
    required this.onAccent,
    required this.mystic,
  });

  final RitualKind kind;
  /// Zemin (kemik beyazı).
  final Color night;
  final Color surface;
  /// Kenarlık / yumuşak vurgu.
  final Color lilac;
  final Color blush;
  final Color blushSoft;
  /// Ana buton: tarçın bakırı.
  final Color kraft;
  /// Ana metin: espresso kahverengi.
  final Color foam;
  /// Neon altın vurgu (hak / premium).
  final Color glow;
  final Color danger;
  final Color gradientTop;
  final Color gradientBottom;
  final Color onAccent;
  /// Fal sonucu / AI mistik alan.
  final Color mystic;

  Color get roast => surface;
  Color get mist => surface;
  Color get bean => lilac;
  Color get indigo => lilac;
  Color get caramel => kraft;
  Color get cream => kraft;
  Color get steam => foam;
  Color get amber => glow;
  Color get cup => blush;
  Color get periwinkle => blushSoft;
  Color get slate => lilac;
  Color get espresso => foam;
  Color get coffee => night;
  Color get dangerSoft => danger;
  Color get gold => glow;
}

class BrandThemes {
  BrandThemes._();

  /// Ferah fincan altlığı: kemik beyazı + espresso + tarçın + altın + mistik mor.
  static const coffee = BrandTheme(
    kind: RitualKind.coffee,
    night: Color(0xFFF5F2EB),
    surface: Color(0xFFFFFCF8),
    lilac: Color(0xFFDDD4C8),
    blush: Color(0xFFE8A090),
    blushSoft: Color(0xFFF5D6C8),
    kraft: Color(0xFFC86446),
    foam: Color(0xFF2C1D11),
    glow: Color(0xFFFACC15),
    danger: Color(0xFFC86446),
    gradientTop: Color(0xFFFAF7F1),
    gradientBottom: Color(0xFFEFE8DC),
    onAccent: Color(0xFFFFFCF8),
    mystic: Color(0xFFA855F7),
  );

  /// Kart falı — aynı ferah taban, biraz daha yumuşak mor kenar.
  static const tarot = BrandTheme(
    kind: RitualKind.tarot,
    night: Color(0xFFF5F2EB),
    surface: Color(0xFFFFFCF8),
    lilac: Color(0xFFD8D0E0),
    blush: Color(0xFFD4A8E8),
    blushSoft: Color(0xFFEEDCF8),
    kraft: Color(0xFFC86446),
    foam: Color(0xFF2C1D11),
    glow: Color(0xFFFACC15),
    danger: Color(0xFFC86446),
    gradientTop: Color(0xFFFAF7F1),
    gradientBottom: Color(0xFFEDE6F2),
    onAccent: Color(0xFFFFFCF8),
    mystic: Color(0xFFA855F7),
  );

  static BrandTheme of(RitualKind kind) {
    switch (kind) {
      case RitualKind.coffee:
        return coffee;
      case RitualKind.tarot:
        return tarot;
    }
  }
}
