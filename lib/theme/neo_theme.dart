import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// ============================================
/// NEO-BRUTALISM DESIGN TOKENS
/// ============================================

class NeoColors {
  // ── SEMANTIC CORE PALETTE (Neo-Brutalism, 5 warna kunci) ──────────
  // These are the primary semantic colors used throughout the app.
  // Redesigned for stronger contrast and authentic brutalist aesthetic.

  /// Primary action / high-visibility elements — "sticker" energy
  static const primary = Color(0xFFFFB400);     // Orange — replaced yellow

  /// Secondary actions / distinctive highlights
  static const secondary = Color(0xFFD1001C);   // Magenta — replaced pink

  /// Tertiary accents / digital-sticker feel
  static const tertiary = Color(0xFF00E5FF);    // Cyan — redesigned

  /// Success highlights / hand-drawn feel
  static const accent = Color(0xFF7FBA00);      // Lime — redesigned

  /// Errors / negative actions / highest contrast
  static const neutral = Color(0xFFFD4D4D);     // Red — redesigned

  // Legacy aliases (kept for backward compatibility during transition)
  @Deprecated('Use primary instead')
  static const yellow = Color(0xFFFFE566);
  @Deprecated('Use secondary instead')
  static const pink = Color(0xFFFF6B9D);
  @Deprecated('Use tertiary instead')
  static const cyan = Color(0xFF5CE1E6);
  @Deprecated('Use accent instead')
  static const lime = Color(0xFFC4F55C);
  @Deprecated('Use neutral instead')
  static const purple = Color(0xFFC8A2FF);
  @Deprecated('Use neutral instead')
  static const orange = Color(0xFFFFA45C);
  @Deprecated('Use neutral instead')
  static const red = Color(0xFFFF5757);
  @Deprecated('Use accent instead')
  static const green = Color(0xFF2BA84A);

  // ── LIGHT MODE ─────────────────────────────────────────────────────
  static const inkLight = Color(0xFF0A0A0A);    // Pure black for light mode
  static const paperLight = Color(0xFFFFFDF5);  // Off-white, not pure white
  static const canvasLight = Color(0xFFF0F0F0); // Light canvas (adjusted)

  // ── DARK MODE ──────────────────────────────────────────────────────
  static const inkDark = Color(0xFFFFFFFF);     // Pure white for dark mode
  static const paperDark = Color(0xFF1A1A1A);   // True black-ish dark
  static const canvasDark = Color(0xFF0F0F0F);  // Dark canvas (kept)
}

/// Helper yang theme-aware
class Neo {
  static Color ink(BuildContext c) => Theme.of(c).colorScheme.onSurface;
  static Color paper(BuildContext c) => Theme.of(c).colorScheme.surface;
  static Color canvas(BuildContext c) => Theme.of(c).scaffoldBackgroundColor;
  static bool isDark(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark;
}

class NeoRadius {
  static const sm = 8.0;
  static const reg = 12.0;
  static const lg = 16.0;
  static const pill = 999.0;
}

class NeoText {
  // ── DISPLAY (Titles, Headers) ─────────────────────────────────────
  static TextStyle display(double size, {Color? color}) =>
      GoogleFonts.archivoBlack(
        fontSize: size,
        color: color,
        letterSpacing: -0.25,
        height: 1.1,
      );

  // ── BODY (Labels, Captions) ───────────────────────────────────────
  static TextStyle body(
    double size, {
    FontWeight weight = FontWeight.w500,
    Color? color,
  }) =>
      GoogleFonts.spaceGrotesk(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: 1.35,
        letterSpacing: 0.15,
      );

  // ── LABEL (Chip, Tags, Small Text) ────────────────────────────────
  static TextStyle label(double size, {Color? color}) =>
      GoogleFonts.spaceGrotesk(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color,
        height: 1.25,
        letterSpacing: 0.8,
      );

  // ── SMALLER / LARGER VARIANTS ─────────────────────────────────────
  static TextStyle smaller(double size, {Color? color}) =>
      GoogleFonts.spaceGrotesk(
        fontSize: size,
        fontWeight: FontWeight.w500,
        color: color,
        height: 1.2,
        letterSpacing: 0.2,
      );

  static TextStyle larger(double size, {Color? color}) =>
      GoogleFonts.archivoBlack(
        fontSize: size,
        color: color,
        letterSpacing: -0.15,
        height: 1.05,
      );
}

class NeoBorders {
  static Border thin(Color ink) => Border.all(color: ink, width: 2);
  static Border reg(Color ink) => Border.all(color: ink, width: 3);
  static Border thick(Color ink) => Border.all(color: ink, width: 4);
  static Border xl(Color ink) => Border.all(color: ink, width: 6);

  static Border primary(Color ink) => Border.all(color: NeoColors.primary, width: 3);
  static Border secondary(Color ink) => Border.all(color: NeoColors.secondary, width: 3);
  static Border tertiary(Color ink) => Border.all(color: NeoColors.tertiary, width: 3);
  static Border accent(Color ink) => Border.all(color: NeoColors.accent, width: 3);
  static Border neutral(Color ink) => Border.all(color: NeoColors.neutral, width: 3);
}

class NeoShadows {
  static List<BoxShadow> ne() => const [];
  static List<BoxShadow> sm(Color ink) =>
      [BoxShadow(color: ink, offset: const Offset(5, 5), blurRadius: 0)];
  static List<BoxShadow> md(Color ink) =>
      [BoxShadow(color: ink, offset: const Offset(7, 7), blurRadius: 0)];
  static List<BoxShadow> lg(Color ink) =>
      [BoxShadow(color: ink, offset: const Offset(8, 8), blurRadius: 0)];
  static List<BoxShadow> xl(Color ink) =>
      [BoxShadow(color: ink, offset: const Offset(0, 10), blurRadius: 20)];

  static List<BoxShadow> primary(Color ink) =>
      [BoxShadow(color: NeoColors.primary, offset: const Offset(5, 5), blurRadius: 0)];
  static List<BoxShadow> secondary(Color ink) =>
      [BoxShadow(color: NeoColors.secondary, offset: const Offset(5, 5), blurRadius: 0)];
  static List<BoxShadow> tertiary(Color ink) =>
      [BoxShadow(color: NeoColors.tertiary, offset: const Offset(5, 5), blurRadius: 0)];
  static List<BoxShadow> accent(Color ink) =>
      [BoxShadow(color: NeoColors.accent, offset: const Offset(5, 5), blurRadius: 0)];
  static List<BoxShadow> neutral(Color ink) =>
      [BoxShadow(color: NeoColors.neutral, offset: const Offset(5, 5), blurRadius: 0)];
}

/// ============================================
/// THEME BUILDER
/// ============================================

ThemeData buildNeoTheme({required Brightness brightness}) {
  final isDark = brightness == Brightness.dark;
  final ink = isDark ? NeoColors.inkDark : NeoColors.inkLight;
  final paper = isDark ? NeoColors.paperDark : NeoColors.paperLight;
  final canvas = isDark ? NeoColors.canvasDark : NeoColors.canvasLight;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: canvas,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: NeoColors.primary,
      onPrimary: NeoColors.inkLight,
      secondary: NeoColors.secondary,
      onSecondary: Colors.white,
      tertiary: NeoColors.tertiary,
      onTertiary: NeoColors.inkLight,
      error: NeoColors.neutral,
      onError: Colors.white,
      surface: paper,
      onSurface: ink,
    ),

    // ── TYPOGRAPHY ──────────────────────────────────────
    textTheme: TextTheme(
      displayLarge: NeoText.larger(32, color: ink),
      displayMedium: NeoText.display(26, color: ink),
      displaySmall: NeoText.display(22, color: ink),
      headlineMedium: NeoText.display(18, color: ink),
      titleLarge: NeoText.display(16, color: ink),
      titleMedium: NeoText.body(15, weight: FontWeight.w700, color: ink),
      bodyLarge: NeoText.body(15, color: ink),
      bodyMedium: NeoText.body(13, color: ink),
      bodySmall: NeoText.smaller(11, color: ink),
      labelLarge: NeoText.label(12, color: ink),
      labelMedium: NeoText.label(10, color: ink),
      labelSmall: NeoText.label(9, color: ink),
    ),

    // ── APP BAR ─────────────────────────────────────────
    appBarTheme: AppBarTheme(
      backgroundColor: paper,
      foregroundColor: ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarContrastEnforced: false,
      ),
      shape: Border(bottom: BorderSide(color: ink, width: 4)),
      titleTextStyle: NeoText.display(20, color: ink),
      iconTheme: IconThemeData(color: ink),
    ),

    // ── DIVIDER ─────────────────────────────────────────
    dividerTheme: DividerThemeData(color: ink, thickness: 2, space: 2),

    // ── RIPPLE (disable) ────────────────────────────────
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,

    // ── SNACKBAR ────────────────────────────────────────
    snackBarTheme: SnackBarThemeData(
      backgroundColor: ink,
      contentTextStyle:
          NeoText.body(13, weight: FontWeight.w600, color: paper),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NeoRadius.reg),
        side: BorderSide(color: paper, width: 2),
      ),
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      actionTextColor: NeoColors.accent,
      insetPadding: const EdgeInsets.all(16),
    ),

    // ── POPUP MENU (dropdown appearance/language) ───────
    popupMenuTheme: PopupMenuThemeData(
      color: paper,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NeoRadius.reg),
        side: BorderSide(color: ink, width: 3),
      ),
      textStyle: NeoText.body(13, weight: FontWeight.w600, color: ink),
      labelTextStyle: WidgetStatePropertyAll(
        NeoText.body(13, weight: FontWeight.w600, color: ink),
      ),
    ),

    // ── DIALOG (fallback showDialog default) ────────────
    dialogTheme: DialogThemeData(
      backgroundColor: paper,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NeoRadius.lg),
        side: BorderSide(color: ink, width: 4),
      ),
      titleTextStyle: NeoText.display(16, color: ink),
      contentTextStyle: NeoText.body(13, color: ink),
    ),

    // ── DATE PICKER ─────────────────────────────────────
    datePickerTheme: DatePickerThemeData(
      backgroundColor: paper,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NeoRadius.lg),
        side: BorderSide(color: ink, width: 4),
      ),
      headerBackgroundColor: NeoColors.primary,
      headerForegroundColor: NeoColors.inkLight,
      headerHeadlineStyle: NeoText.display(22, color: NeoColors.inkLight),
      headerHelpStyle: NeoText.label(11, color: NeoColors.inkLight),
      dividerColor: ink,
    ),

    // ── TOOLTIP ─────────────────────────────────────────
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: ink,
        borderRadius: BorderRadius.circular(NeoRadius.sm),
        border: Border.all(color: paper, width: 1.5),
      ),
      textStyle: NeoText.body(11, weight: FontWeight.w600, color: paper),
      padding:
          const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    ),

    // ── INPUT (NeoInput custom tetap override) ──────────
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: paper,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(NeoRadius.reg),
        borderSide: BorderSide(color: ink, width: 3),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(NeoRadius.reg),
        borderSide: BorderSide(color: NeoColors.primary, width: 4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(NeoRadius.reg),
        borderSide: BorderSide(color: NeoColors.neutral, width: 3),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(NeoRadius.reg),
        borderSide: BorderSide(color: NeoColors.neutral, width: 4),
      ),
    ),

    // ── TEXT SELECTION ──────────────────────────────────
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: ink,
      selectionColor: NeoColors.primary.withValues(alpha: 0.5),
      selectionHandleColor: ink,
    ),
  );
}