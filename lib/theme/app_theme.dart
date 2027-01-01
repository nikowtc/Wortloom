import 'package:flutter/material.dart';

/// Responsive layout breakpoints and editorial spacing tokens for Wortloom.
class AppBreakpoints {
  AppBreakpoints._();

  /// Width at or above which the desktop editorial layout activates.
  static const double desktop = 820.0;

  /// Width at or above which the desktop grid expands from 2 to 3 columns.
  static const double wideDesktop = 1140.0;

  /// Balanced maximum content width on large desktop/web monitors.
  static const double maxContentWidth = 1200.0;
}

/// Editorial & Timeless Minimalism color tokens (Warm Paper / Warm Charcoal)
/// accented strategically with Warm Amber (`#D4A373`).
///
/// Surface hierarchy (restful, low-contrast steps with subtle 1px borders):
/// - `canvas`: calm page backdrop
/// - `surface`: primary card / panel layer
/// - `surfaceElevated`: lifted/selected layer (active tabs, popovers, selected cards)
/// - `surfaceHover`: subtle hover/focus tint shift on desktop & web
/// - `surfaceSubtle`: recessed track, summary bar pill, quiet meta chip
@immutable
class WortloomColors extends ThemeExtension<WortloomColors> {
  final Color canvas;
  final Color surface;
  final Color surfaceElevated;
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
  final Color accentText;
  final Color accentSoft;
  final Color accentBorder;
  final Color accentOnSolid;
  final Color accentSolidBg;
  final Color destructive;
  final Color destructiveSoft;

  const WortloomColors({
    required this.canvas,
    required this.surface,
    required this.surfaceElevated,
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
    required this.accentText,
    required this.accentSoft,
    required this.accentBorder,
    required this.accentOnSolid,
    required this.accentSolidBg,
    required this.destructive,
    required this.destructiveSoft,
  });

  /// Light mode — "Warm Paper" with Warm Amber (`#D4A373`) strategic accent.
  static const WortloomColors light = WortloomColors(
    canvas: Color(0xFFF7F4EE),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFFFFDF9),
    surfaceHover: Color(0xFFFCF9F3),
    surfaceSubtle: Color(0xFFF0EBE1),
    inputFill: Color(0xFFF4EFE6),
    border: Color(0xFFE5DDD0),
    borderStrong: Color(0xFFD1C5B2),
    divider: Color(0xFFEAE3D7),
    textPrimary: Color(0xFF1C1B18),
    textSecondary: Color(0xFF555046),
    textMuted: Color(0xFF8A8377),
    accent: Color(0xFFD4A373),
    accentText: Color(0xFF966434),
    accentSoft: Color(0xFFF9F1E7),
    accentBorder: Color(0xFFE3C29F),
    accentOnSolid: Color(0xFF1C1B18),
    accentSolidBg: Color(0xFFD4A373),
    destructive: Color(0xFFC23D3A),
    destructiveSoft: Color(0xFFFBE9E8),
  );

  /// Dark mode — "Warm Charcoal" with Warm Amber (`#D4A373`) strategic accent.
  static const WortloomColors dark = WortloomColors(
    canvas: Color(0xFF141413),
    surface: Color(0xFF1C1B19),
    surfaceElevated: Color(0xFF23221F),
    surfaceHover: Color(0xFF252420),
    surfaceSubtle: Color(0xFF262521),
    inputFill: Color(0xFF181715),
    border: Color(0xFF2E2C27),
    borderStrong: Color(0xFF454139),
    divider: Color(0xFF262420),
    textPrimary: Color(0xFFF2EFE9),
    textSecondary: Color(0xFFB5AEA2),
    textMuted: Color(0xFF827C71),
    accent: Color(0xFFD4A373),
    accentText: Color(0xFFD4A373),
    accentSoft: Color(0xFF2B231B),
    accentBorder: Color(0xFF5C4732),
    accentOnSolid: Color(0xFF181613),
    accentSolidBg: Color(0xFFD4A373),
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
    Color? surfaceElevated,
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
    Color? accentText,
    Color? accentSoft,
    Color? accentBorder,
    Color? accentOnSolid,
    Color? accentSolidBg,
    Color? destructive,
    Color? destructiveSoft,
  }) {
    return WortloomColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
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
      accentText: accentText ?? this.accentText,
      accentSoft: accentSoft ?? this.accentSoft,
      accentBorder: accentBorder ?? this.accentBorder,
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
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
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
      accentText: Color.lerp(accentText, other.accentText, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      accentBorder: Color.lerp(accentBorder, other.accentBorder, t)!,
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
      focusColor: c.accent.withValues(alpha: 0.14),
      hoverColor: c.surfaceHover,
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
        hoverColor: c.surfaceHover,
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
          disabledBackgroundColor: c.accentSolidBg.withValues(alpha: 0.42),
          disabledForegroundColor: c.accentOnSolid.withValues(alpha: 0.72),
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
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(c.textPrimary),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused)) {
              return c.surfaceHover;
            }
            return c.surface;
          }),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.focused)) {
              return BorderSide(color: c.accent, width: 1.2);
            }
            if (states.contains(WidgetState.hovered)) {
              return BorderSide(color: c.borderStrong, width: 1);
            }
            return BorderSide(color: c.border, width: 1);
          }),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
            ),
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
            brightness == Brightness.dark ? const Color(0xFF2A2925) : const Color(0xFF1F1E1A),
        contentTextStyle: const TextStyle(
          color: Color(0xFFF6F4EE),
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: brightness == Brightness.dark
                ? const Color(0xFF3E3B34)
                : Colors.transparent,
            width: 1,
          ),
        ),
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
          return c.accentText;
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
        color: c.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        elevation: 4,
        shadowColor: Colors.black.withValues(alpha: brightness == Brightness.dark ? 0.35 : 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: c.border, width: 1),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 450),
        showDuration: const Duration(seconds: 3),
        verticalOffset: 10,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        textStyle: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.05,
          color: brightness == Brightness.dark
              ? const Color(0xFFF2EFE9)
              : const Color(0xFFF7F4EE),
        ),
        decoration: BoxDecoration(
          color: brightness == Brightness.dark
              ? const Color(0xFF282622)
              : const Color(0xFF23211D),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: brightness == Brightness.dark
                ? const Color(0xFF454139)
                : const Color(0xFF3A3731),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: brightness == Brightness.dark ? 0.35 : 0.14),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
      ),
    );
  }
}
