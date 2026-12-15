import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Night identity: deep indigo, warm lamp-amber, paper for the day screens.
/// Calm and low glare: the app is opened in a dark room, at night.
class AppColors {
  static const Color indigo = Color(0xFF232A6B);
  static const Color indigoDeep = Color(0xFF161B45);
  static const Color indigoSoft = Color(0xFF46519E);
  static const Color amber = Color(0xFFE9A03C);
  static const Color amberSoft = Color(0xFFF6C77E);
  static const Color paper = Color(0xFFFBF7F1);
  static const Color sand = Color(0xFFEDE6DB);
  static const Color ink = Color(0xFF171B33);
  static const Color moon = Color(0xFFCFD6F7);
}

class AppTheme {
  /// Both faces are bundled with the app, each under SIL OFL 1.1: Almarai in
  /// assets/fonts/almarai for Arabic, Noto Sans in assets/fonts/noto for
  /// English. The theme picks the face for the language on screen and keeps the
  /// other as the fallback, so a stray word in the other script still draws.
  static ThemeData build(Brightness brightness, {bool arabic = false}) {
    final dark = brightness == Brightness.dark;
    final family = arabic ? 'Almarai' : 'Noto Sans';
    final fallback = arabic ? const ['Noto Sans'] : const ['Almarai'];
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.indigo,
      brightness: brightness,
    ).copyWith(
      surface: dark ? AppColors.indigoDeep : AppColors.paper,
      primary: dark ? AppColors.amber : AppColors.indigo,
      secondary: AppColors.indigoSoft,
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: family,
      scaffoldBackgroundColor: dark ? AppColors.indigoDeep : AppColors.paper,
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: dark
            ? const Color(0xFF232A63)
            : AppColors.sand.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: Colors.transparent,
        foregroundColor: dark ? AppColors.moon : AppColors.ink,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
          statusBarBrightness: dark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness:
              dark ? Brightness.light : Brightness.dark,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(64),
          backgroundColor: dark ? AppColors.amber : AppColors.indigo,
          foregroundColor: dark ? AppColors.indigoDeep : Colors.white,
          textStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            fontFamily: family,
            fontFamilyFallback: fallback,
          ),
          shape: const StadiumBorder(),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 66,
        backgroundColor: dark ? const Color(0xFF1C2352) : AppColors.sand,
        indicatorColor: AppColors.amber.withValues(alpha: 0.32),
        labelTextStyle: WidgetStatePropertyAll(TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          fontFamily: family,
          fontFamilyFallback: fallback,
        )),
      ),
    );
    // Large, bold, easy to read: one step per page (owner rule 2026-12-15).
    final bigText = base.textTheme.copyWith(
      headlineMedium: base.textTheme.headlineMedium
          ?.copyWith(fontSize: 32, fontWeight: FontWeight.w800, height: 1.25),
      headlineSmall: base.textTheme.headlineSmall
          ?.copyWith(fontSize: 27, fontWeight: FontWeight.w800, height: 1.3),
      titleLarge: base.textTheme.titleLarge
          ?.copyWith(fontSize: 23, fontWeight: FontWeight.w800, height: 1.35),
      titleMedium: base.textTheme.titleMedium
          ?.copyWith(fontSize: 19, fontWeight: FontWeight.w700, height: 1.4),
      bodyLarge: base.textTheme.bodyLarge
          ?.copyWith(fontSize: 18, height: 1.55),
      bodyMedium: base.textTheme.bodyMedium
          ?.copyWith(fontSize: 16, height: 1.5),
      labelLarge: base.textTheme.labelLarge
          ?.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
    );
    return base.copyWith(
      textTheme: bigText.apply(fontFamilyFallback: fallback),
      primaryTextTheme:
          base.primaryTextTheme.apply(fontFamilyFallback: fallback),
    );
  }
}
