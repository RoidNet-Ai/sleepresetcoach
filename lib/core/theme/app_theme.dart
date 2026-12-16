import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// The app's own palette. Night first, because the app is opened in a dark
/// room: a plum-black ground, plum surfaces, and one warm lamp accent that
/// stands for the small light a person actually has at 3 a.m. The light theme
/// is a cool lilac-white, not paper, so the two themes are the same family.
///
/// Every tone is declared once here. Screens and drawings read them from the
/// theme extension, so nothing hardcodes a colour.
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.brightness,
    required this.bg,
    required this.surface,
    required this.raised,
    required this.line,
    required this.ink,
    required this.muted,
    required this.lamp,
    required this.lampDeep,
    required this.dawn,
    required this.mint,
    required this.primary,
    required this.onPrimary,
    required this.artSky,
    required this.artGround,
    required this.artShape,
    required this.artAccent,
    required this.artInk,
  });

  final Brightness brightness;
  final Color bg;
  final Color surface;
  final Color raised;
  final Color line;
  final Color ink;
  final Color muted;
  final Color lamp;
  final Color lampDeep;
  final Color dawn;
  final Color mint;
  final Color primary;
  final Color onPrimary;

  // The five tones every drawing is made from, so the whole app draws in one
  // palette: a sky, a ground, a shape, an accent, and a light ink.
  final Color artSky;
  final Color artGround;
  final Color artShape;
  final Color artAccent;
  final Color artInk;

  bool get dark => brightness == Brightness.dark;

  static const Palette night = Palette(
    brightness: Brightness.dark,
    bg: Color(0xFF0F0917),
    surface: Color(0xFF1D1527),
    raised: Color(0xFF292035),
    line: Color(0xFF393344),
    ink: Color(0xFFF5F2F9),
    muted: Color(0xFFB5AEBC),
    lamp: Color(0xFFEFA96A),
    lampDeep: Color(0xFFDB7C3D),
    dawn: Color(0xFFEB959F),
    mint: Color(0xFF95D8BA),
    primary: Color(0xFFEFA96A),
    onPrimary: Color(0xFF20142A),
    artSky: Color(0xFF1A1226),
    artGround: Color(0xFF2E2140),
    artShape: Color(0xFF4B3866),
    artAccent: Color(0xFFEFA96A),
    artInk: Color(0xFFF3E9F6),
  );

  static const Palette day = Palette(
    brightness: Brightness.light,
    bg: Color(0xFFF7F5FA),
    surface: Color(0xFFFEFDFF),
    raised: Color(0xFFF1ECF7),
    line: Color(0xFFDFDCE5),
    ink: Color(0xFF1D1726),
    muted: Color(0xFF615A6C),
    lamp: Color(0xFFC9762F),
    lampDeep: Color(0xFF9C5417),
    dawn: Color(0xFFC75F72),
    mint: Color(0xFF2F7D62),
    primary: Color(0xFF593C7E),
    onPrimary: Color(0xFFFFFFFF),
    artSky: Color(0xFFDDD4EE),
    artGround: Color(0xFFA997C9),
    artShape: Color(0xFF6B5A8C),
    artAccent: Color(0xFFC9762F),
    artInk: Color(0xFF33294A),
  );

  /// The palette in force. Falls back to night so a drawing can never be built
  /// without tones.
  static Palette of(BuildContext context) =>
      Theme.of(context).extension<Palette>() ?? night;

  @override
  Palette copyWith({
    Brightness? brightness,
    Color? bg,
    Color? surface,
    Color? raised,
    Color? line,
    Color? ink,
    Color? muted,
    Color? lamp,
    Color? lampDeep,
    Color? dawn,
    Color? mint,
    Color? primary,
    Color? onPrimary,
    Color? artSky,
    Color? artGround,
    Color? artShape,
    Color? artAccent,
    Color? artInk,
  }) =>
      Palette(
        brightness: brightness ?? this.brightness,
        bg: bg ?? this.bg,
        surface: surface ?? this.surface,
        raised: raised ?? this.raised,
        line: line ?? this.line,
        ink: ink ?? this.ink,
        muted: muted ?? this.muted,
        lamp: lamp ?? this.lamp,
        lampDeep: lampDeep ?? this.lampDeep,
        dawn: dawn ?? this.dawn,
        mint: mint ?? this.mint,
        primary: primary ?? this.primary,
        onPrimary: onPrimary ?? this.onPrimary,
        artSky: artSky ?? this.artSky,
        artGround: artGround ?? this.artGround,
        artShape: artShape ?? this.artShape,
        artAccent: artAccent ?? this.artAccent,
        artInk: artInk ?? this.artInk,
      );

  @override
  Palette lerp(Palette? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return Palette(
      brightness: t < 0.5 ? brightness : other.brightness,
      bg: c(bg, other.bg),
      surface: c(surface, other.surface),
      raised: c(raised, other.raised),
      line: c(line, other.line),
      ink: c(ink, other.ink),
      muted: c(muted, other.muted),
      lamp: c(lamp, other.lamp),
      lampDeep: c(lampDeep, other.lampDeep),
      dawn: c(dawn, other.dawn),
      mint: c(mint, other.mint),
      primary: c(primary, other.primary),
      onPrimary: c(onPrimary, other.onPrimary),
      artSky: c(artSky, other.artSky),
      artGround: c(artGround, other.artGround),
      artShape: c(artShape, other.artShape),
      artAccent: c(artAccent, other.artAccent),
      artInk: c(artInk, other.artInk),
    );
  }
}

/// Colours kept as plain constants for the places that need one before a
/// context exists (the splash, the store art).
class AppColors {
  static const Color night = Color(0xFF0F0917);
  static const Color nightSurface = Color(0xFF1D1527);
  static const Color lamp = Color(0xFFEFA96A);
  static const Color ink = Color(0xFFF5F2F9);
}

class AppTheme {
  /// Fraunces for Latin headings, Almarai for Arabic headings, Noto Sans and
  /// Almarai for body text. All three are bundled, each under SIL OFL 1.1.
  static const String latinDisplay = 'Fraunces';
  static const String latinBody = 'Noto Sans';
  static const String arabicBody = 'Almarai';

  /// A Fraunces heading. The face is variable, so the weight and optical size
  /// are set as variations instead of asking for a file that does not exist.
  static TextStyle display(
    double size, {
    double weight = 600,
    double opticalSize = 32,
    double height = 1.12,
    Color? color,
    bool arabic = false,
    double letterSpacing = -0.4,
  }) {
    if (arabic) {
      return TextStyle(
        fontFamily: arabicBody,
        fontSize: size * 0.94,
        fontWeight: FontWeight.w800,
        height: height + 0.06,
        color: color,
        letterSpacing: 0,
      );
    }
    return TextStyle(
      fontFamily: latinDisplay,
      fontFamilyFallback: const [latinBody, arabicBody],
      fontSize: size,
      height: height,
      color: color,
      letterSpacing: letterSpacing,
      fontVariations: [
        FontVariation('wght', weight),
        FontVariation('opsz', opticalSize),
        FontVariation('SOFT', 40),
      ],
    );
  }

  static ThemeData build(Brightness brightness, {bool arabic = false}) {
    final p = brightness == Brightness.dark ? Palette.night : Palette.day;
    final body = arabic ? arabicBody : latinBody;
    final fallback = arabic ? const [latinBody] : const [arabicBody];

    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.primary,
      onPrimary: p.onPrimary,
      secondary: p.dawn,
      onSecondary: p.dark ? p.bg : Colors.white,
      error: p.dawn,
      onError: p.dark ? p.bg : Colors.white,
      surface: p.surface,
      onSurface: p.ink,
      surfaceContainerHighest: p.raised,
      onSurfaceVariant: p.muted,
      outline: p.line,
      outlineVariant: p.line,
      tertiary: p.mint,
      onTertiary: p.dark ? p.bg : Colors.white,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: p.ink,
      onInverseSurface: p.bg,
      inversePrimary: p.lampDeep,
    );

    TextStyle t(
      double size, {
      FontWeight weight = FontWeight.w400,
      double height = 1.5,
      Color? color,
      double spacing = 0,
    }) =>
        TextStyle(
          fontFamily: body,
          fontFamilyFallback: fallback,
          fontSize: size,
          fontWeight: weight,
          height: height,
          color: color,
          letterSpacing: spacing,
        );

    final text = TextTheme(
      displayLarge: display(44, arabic: arabic, color: p.ink),
      displayMedium: display(38, arabic: arabic, color: p.ink),
      displaySmall: display(33, arabic: arabic, color: p.ink),
      headlineLarge: display(30, arabic: arabic, color: p.ink),
      headlineMedium: display(26, arabic: arabic, color: p.ink),
      headlineSmall: display(23, arabic: arabic, color: p.ink),
      titleLarge: t(20, weight: FontWeight.w700, height: 1.32, color: p.ink),
      titleMedium: t(17.5, weight: FontWeight.w700, height: 1.4, color: p.ink),
      titleSmall: t(15.5, weight: FontWeight.w700, height: 1.35, color: p.ink),
      bodyLarge: t(17.5, height: 1.58, color: p.ink),
      bodyMedium: t(15.5, height: 1.5, color: p.ink),
      bodySmall: t(13.5, height: 1.45, color: p.muted),
      labelLarge: t(15, weight: FontWeight.w700, height: 1.2, color: p.ink),
      labelMedium: t(13, weight: FontWeight.w600, height: 1.2, color: p.muted),
      labelSmall: t(12, weight: FontWeight.w600, height: 1.2, color: p.muted),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      extensions: [p],
      fontFamily: body,
      scaffoldBackgroundColor: p.bg,
      canvasColor: p.bg,
      splashFactory: InkSparkle.splashFactory,
      dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: p.bg,
        surfaceTintColor: Colors.transparent,
        foregroundColor: p.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: display(21, arabic: arabic, color: p.ink),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: p.dark ? Brightness.light : Brightness.dark,
          statusBarBrightness: p.dark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: p.bg,
          systemNavigationBarIconBrightness:
              p.dark ? Brightness.light : Brightness.dark,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: p.line),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(58),
          backgroundColor: p.primary,
          foregroundColor: p.onPrimary,
          disabledBackgroundColor: p.raised,
          disabledForegroundColor: p.muted,
          textStyle: t(17, weight: FontWeight.w700, height: 1.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.dark ? p.lamp : p.primary,
          textStyle: t(15.5, weight: FontWeight.w700, height: 1.1),
          minimumSize: const Size(48, 48),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.ink,
          side: BorderSide(color: p.line),
          minimumSize: const Size.fromHeight(52),
          textStyle: t(16, weight: FontWeight.w700, height: 1.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.raised,
        hintStyle: t(16, color: p.muted),
        labelStyle: t(15, color: p.muted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.lamp, width: 1.6),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: p.lamp,
        inactiveTrackColor: p.line,
        thumbColor: p.lamp,
        overlayColor: p.lamp.withValues(alpha: 0.16),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? p.onPrimary : p.muted),
        trackColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? p.lamp : p.raised),
        trackOutlineColor: WidgetStatePropertyAll(p.line),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.raised,
        selectedColor: p.lamp.withValues(alpha: 0.22),
        side: BorderSide(color: p.line),
        labelStyle: t(14, weight: FontWeight.w600, color: p.ink),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 70,
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: p.lamp.withValues(alpha: 0.18),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStatePropertyAll(
          t(12.5, weight: FontWeight.w700, height: 1.2, color: p.ink),
        ),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
              size: 24,
              color: s.contains(WidgetState.selected) ? p.lamp : p.muted,
            )),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: p.muted,
        textColor: p.ink,
        titleTextStyle: t(16.5, weight: FontWeight.w600, color: p.ink),
        subtitleTextStyle: t(14, color: p.muted),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.line),
        ),
        titleTextStyle: display(21, arabic: arabic, color: p.ink),
        contentTextStyle: t(16, height: 1.55, color: p.ink),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.raised,
        contentTextStyle: t(15, color: p.ink),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      textTheme: text,
      primaryTextTheme: text,
    );
  }
}
