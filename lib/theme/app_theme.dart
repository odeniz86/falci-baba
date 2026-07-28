import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'brand_theme.dart';

BrandTheme _activeBrand = BrandThemes.coffee;

BrandTheme get activeBrandTheme => _activeBrand;

void setActiveBrandTheme(BrandTheme theme) {
  _activeBrand = theme;
}

void setActiveRitual(RitualKind kind) {
  _activeBrand = BrandThemes.of(kind);
}

class AppColors {
  static BrandTheme get _b => _activeBrand;

  static Color get night => _b.night;
  static Color get indigo => _b.lilac;
  static Color get mist => _b.surface;
  static Color get periwinkle => _b.blushSoft;
  static Color get slate => _b.lilac;
  static Color get cup => _b.blush;
  static Color get glow => _b.glow;
  static Color get gold => _b.glow;
  static Color get cream => _b.kraft;
  static Color get coffee => _b.night;
  static Color get blush => _b.blush;
  static Color get blushSoft => _b.blushSoft;

  static Color get espresso => _b.foam;
  static Color get roast => _b.surface;
  static Color get bean => _b.lilac;
  static Color get caramel => _b.kraft;
  static Color get kraft => _b.kraft;
  static Color get foam => _b.foam;
  static Color get steam => _b.foam;
  static Color get amber => _b.glow;
  static Color get dangerSoft => _b.danger;
  static Color get onAccent => _b.onAccent;
  static Color get mystic => _b.mystic;
}

class AppTheme {
  static ThemeData of(RitualKind kind) => fromBrand(BrandThemes.of(kind));

  static ThemeData get dark => fromBrand(_activeBrand);

  static ThemeData fromBrand(BrandTheme brand) {
    setActiveBrandTheme(brand);

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        surface: brand.surface,
        primary: brand.kraft,
        secondary: brand.glow,
        tertiary: brand.mystic,
        onPrimary: brand.onAccent,
        onSecondary: brand.foam,
        onSurface: brand.foam,
        error: brand.danger,
      ),
      scaffoldBackgroundColor: brand.night,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: brand.foam,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: GoogleFonts.literata(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: brand.foam,
        ),
        iconTheme: IconThemeData(color: brand.foam),
      ),
    );

    return base.copyWith(
      textTheme: GoogleFonts.literataTextTheme(base.textTheme).apply(
        bodyColor: brand.foam,
        displayColor: brand.foam,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: brand.kraft,
          foregroundColor: brand.onAccent,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.literata(
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: brand.kraft,
          side: BorderSide(color: brand.kraft.withValues(alpha: 0.55)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: brand.kraft,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: brand.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: brand.lilac),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: brand.lilac),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: brand.kraft, width: 1.5),
        ),
        labelStyle: TextStyle(color: brand.foam.withValues(alpha: 0.7)),
        hintStyle: TextStyle(color: brand.foam.withValues(alpha: 0.4)),
      ),
      cardTheme: CardThemeData(
        color: brand.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: brand.lilac),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: brand.blushSoft.withValues(alpha: 0.55),
        labelStyle: TextStyle(color: brand.foam),
        side: BorderSide(color: brand.lilac),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: brand.mystic,
        unselectedLabelColor: brand.foam.withValues(alpha: 0.55),
        indicatorColor: brand.mystic,
        dividerColor: brand.lilac,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: brand.surface,
        titleTextStyle: GoogleFonts.literata(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: brand.foam,
        ),
        contentTextStyle: TextStyle(color: brand.foam, height: 1.4),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: brand.foam,
        contentTextStyle: TextStyle(color: brand.onAccent),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: brand.surface,
        indicatorColor: brand.glow.withValues(alpha: 0.35),
        labelTextStyle: WidgetStatePropertyAll(
          GoogleFonts.literata(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: brand.foam,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: brand.kraft);
          }
          return IconThemeData(color: brand.foam.withValues(alpha: 0.45));
        }),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: brand.kraft,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected)) return brand.kraft;
          return brand.lilac;
        }),
        trackColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.selected)) {
            return brand.kraft.withValues(alpha: 0.35);
          }
          return brand.lilac.withValues(alpha: 0.5);
        }),
      ),
    );
  }
}
