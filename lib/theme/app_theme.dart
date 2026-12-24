import 'package:flutter/material.dart';

/// Responsive layout breakpoints and editorial spacing tokens for Wortloom.
class AppBreakpoints {
  AppBreakpoints._();

  /// Width at or above which the desktop editorial layout activates.
  static const double desktop = 820.0;

  /// Width at or above which the desktop masonry grid expands from 2 to 3 columns.
  static const double wideDesktop = 1140.0;

  /// Maximum reading/canvas width on large desktop monitors.
  static const double maxContentWidth = 1220.0;
}

/// Editorial & Timeless Minimalism color tokens (Warm Paper / Warm Charcoal).
///
/// Inspired by Things 3, Bear, Craft, and Apple Notes:
/// - Light mode: archival warm paper (#FAF9F6) + ink black + terracotta accent.
/// - Dark mode: layered warm charcoal (#141413 / #1D1D1B) + warm ivory + lifted terracotta.
/// - Zero neon gradients, zero pure #000000 backgrounds, zero heavy drop shadows.
@immutable
class WortloomColors extends ThemeExtension<WortloomColors> {
  final Color canvas;
  final Color surface;
  final Color surfaceHover;
  final Color surfaceSubtle;
  final Color inputFill;
  final Color border;
  final Color borderStrong;
  final Color divider;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color accentSoft;
  final Color accentOnSolid;
  final Color accentSolidBg;
  final Color destructive;
  final Color destructiveSoft;

  const WortloomColors({
    required this.canvas,
    required this.surface,
    required this.surfaceHover,
    required this.surfaceSubtle,
    required this.inputFill,
    required this.border,
    required this.borderStrong,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentSoft,
    required this.accentOnSolid,
    required this.accentSolidBg,
    required this.destructive,
    required this.destructiveSoft,
  });

  /// Light mode — "Warm Paper"
  static const WortloomColors light = WortloomColors(
    canvas: Color(0xFFFAF9F6),
    surface: Color(0xFFFFFFFF),
    surfaceHover: Color(0xFFF6F3EC),
    surfaceSubtle: Color(0xFFF1EDE4),
    inputFill: Color(0xFFF3EFE6),
    border: Color(0xFFE7E1D6),
    borderStrong: Color(0xFFD4CBB9),
    divider: Color(0xFFECE6DA),
    textPrimary: Color(0xFF1C1B18),
    textSecondary: Color(0xFF565249),
    textMuted: Color(0xFF8C867B),
    accent: Color(0xFFB54D35),
    accentSoft: Color(0xFFF6E8E3),
    accentOnSolid: Color(0xFFFAF9F6),
    accentSolidBg: Color(0xFFB54D35),
    destructive: Color(0xFFC23D3A),
    destructiveSoft: Color(0xFFFBE9E8),
  );

  /// Dark mode — "Warm Charcoal"
  static const WortloomColors dark = WortloomColors(
    canvas: Color(0xFF141413),
    surface: Color(0xFF1D1D1B),
    surfaceHover: Color(0xFF242320),
    surfaceSubtle: Color(0xFF282723),
    inputFill: Color(0xFF191917),
    border: Color(0xFF2E2C28),
    borderStrong: Color(0xFF434039),
    divider: Color(0xFF272622),
    textPrimary: Color(0xFFF1EEE8),
    textSecondary: Color(0xFFB2ACA0),
    textMuted: Color(0xFF7D786E),
    accent: Color(0xFFD9775F),
    accentSoft: Color(0xFF2E201C),
    accentOnSolid: Color(0xFFFAF9F6),
    accentSolidBg: Color(0xFFC2573E),
    destructive: Color(0xFFE06560),
    destructiveSoft: Color(0xFF2F1D1C),
  );

  static WortloomColors of(BuildContext context) {
    final ext = Theme.of(context).extension<WortloomColors>();
    if (ext != null) return ext;
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }

  @override
  WortloomColors copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceHover,
    Color? surfaceSubtle,
    Color? inputFill,
    Color? border,
    Color? borderStrong,
    Color? divider,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? accentSoft,
    Color? accentOnSolid,
    Color? accentSolidBg,
    Color? destructive,
    Color? destructiveSoft,
  }) {
    return WortloomColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceHover: surfaceHover ?? this.surfaceHover,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      inputFill: inputFill ?? this.inputFill,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      divider: divider ?? this.divider,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      accentOnSolid: accentOnSolid ?? this.accentOnSolid,
      accentSolidBg: accentSolidBg ?? this.accentSolidBg,
      destructive: destructive ?? this.destructive,
      destructiveSoft: destructiveSoft ?? this.destructiveSoft,
    );
  }

  @override
  WortloomColors lerp(ThemeExtension<WortloomColors>? other, double t) {
    if (other is! WortloomColors) return this;
    return WortloomColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceHover: Color.lerp(surfaceHover, other.surfaceHover, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      inputFill: Color.lerp(inputFill, other.inputFill, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      accentOnSolid: Color.lerp(accentOnSolid, other.accentOnSolid, t)!,
      accentSolidBg: Color.lerp(accentSolidBg, other.accentSolidBg, t)!,
      destructive: Color.lerp(destructive, other.destructive, t)!,
      destructiveSoft: Color.lerp(destructiveSoft, other.destructiveSoft, t)!,
    );
  }
}

/// Builds the complete Material 3 ThemeData around [WortloomColors].
class AppTheme {
  AppTheme._();

  static ThemeData lightTheme() => _build(Brightness.light, WortloomColors.light);
  static ThemeData darkTheme() => _build(Brightness.dark, WortloomColors.dark);

  static ThemeData _build(Brightness brightness, WortloomColors c) {
    final defaultBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: c.border, width: 1),
    );
    final focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: c.accent, width: 1.5),
    );
    final errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: c.destructive, width: 1.2),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      extensions: [c],
      scaffoldBackgroundColor: c.canvas,
      canvasColor: c.canvas,
      cardColor: c.surface,
      dividerColor: c.divider,
      splashFactory: InkSparkle.splashFactory,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: c.accentSolidBg,
        onPrimary: c.accentOnSolid,
        secondary: c.textSecondary,
        onSecondary: c.surface,
        surface: c.surface,
        onSurface: c.textPrimary,
        error: c.destructive,
        onError: Colors.white,
        outline: c.border,
      ),
      dividerTheme: DividerThemeData(color: c.divider, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: c.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: c.textPrimary, size: 20),
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: c.textPrimary,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: c.border, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: c.border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.inputFill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        hintStyle: TextStyle(
          color: c.textMuted,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        labelStyle: TextStyle(
          color: c.textSecondary,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        border: defaultBorder,
        enabledBorder: defaultBorder,
        focusedBorder: focusedBorder,
        errorBorder: errorBorder,
        focusedErrorBorder: errorBorder,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.accentSolidBg,
          foregroundColor: c.accentOnSolid,
          disabledBackgroundColor: c.accentSolidBg.withValues(alpha: 0.45),
          disabledForegroundColor: c.accentOnSolid.withValues(alpha: 0.8),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          textStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.textPrimary,
          side: BorderSide(color: c.border, width: 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          textStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.textSecondary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          textStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor:
            brightness == Brightness.dark ? const Color(0xFF2C2B27) : const Color(0xFF1F1E1A),
        contentTextStyle: const TextStyle(
          color: Color(0xFFF6F4EE),
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
      ),
      iconTheme: IconThemeData(color: c.textSecondary, size: 19),
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: c.textPrimary,
          letterSpacing: -0.6,
          height: 1.2,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: c.textPrimary,
          letterSpacing: -0.35,
          height: 1.3,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: c.textPrimary,
          letterSpacing: -0.25,
          height: 1.35,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          color: c.textPrimary,
          height: 1.55,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: c.textSecondary,
          height: 1.55,
        ),
        bodySmall: TextStyle(
          fontSize: 12.5,
          color: c.textMuted,
          height: 1.4,
        ),
        labelMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: c.textSecondary,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        modalBackgroundColor: Colors.transparent,
        elevation: 0,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: c.surfaceSubtle,
        headerForegroundColor: c.textPrimary,
        todayBorder: BorderSide(color: c.accent, width: 1.2),
        todayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return c.accentOnSolid;
          return c.accent;
        }),
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return c.accentOnSolid;
          if (states.contains(WidgetState.disabled)) return c.textMuted.withValues(alpha: 0.45);
          return c.textPrimary;
        }),
        dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return c.accentSolidBg;
          return Colors.transparent;
        }),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 4,
        shadowColor: Colors.black.withValues(alpha: brightness == Brightness.dark ? 0.35 : 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: c.border, width: 1),
        ),
      ),
    );
  }
}
