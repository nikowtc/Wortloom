import 'package:flutter/material.dart';

/// Strict high-contrast modern color system for Palabra.
/// All text and icon colors are explicit Color values — never relying on
/// colorScheme.onPrimary — to avoid curved bracket / theme artifacts.
class AppTheme {
  AppTheme._();

  // ═══════════════════════════════════════════════════════════════════
  // AMOLED DARK MODE
  // ═══════════════════════════════════════════════════════════════════
  static const Color darkCanvas = Color(0xFF0A0A0C);
  static const Color darkSidebar = Color(0xFF111114);
  static const Color darkCardCollapsed = Color(0xFF151519);
  static const Color darkCardExpanded = Color(0xFF1C1C22);
  static const Color darkBorderCollapsed = Color(0xFF24242B);
  static const Color darkBorderExpanded = Color(0xFF363642);
  static const Color darkPrimaryText = Color(0xFFF4F4F6);
  static const Color darkSecondaryText = Color(0xFFA1A1AA);
  static const Color darkMutedText = Color(0xFF71717A);
  static const Color darkActiveNav = Color(0xFF202027);
  static const Color darkActiveNavText = Color(0xFFF4F4F6);
  static const Color darkNewBtnBg = Color(0xFFF4F4F6);
  static const Color darkNewBtnText = Color(0xFF0A0A0C);
  static const Color darkDivider = Color(0xFF1C1C22);

  // ═══════════════════════════════════════════════════════════════════
  // CLEAN LIGHT MODE
  // ═══════════════════════════════════════════════════════════════════
  static const Color lightCanvas = Color(0xFFF7F7F8);
  static const Color lightSidebar = Color(0xFFEFEFF2);
  static const Color lightCardCollapsed = Color(0xFFFFFFFF);
  static const Color lightCardExpanded = Color(0xFFF9F9FB);
  static const Color lightBorderCollapsed = Color(0xFFE4E4E7);
  static const Color lightBorderExpanded = Color(0xFFD4D4D8);
  static const Color lightPrimaryText = Color(0xFF111827);
  static const Color lightSecondaryText = Color(0xFF52525B);
  static const Color lightMutedText = Color(0xFF9CA3AF);
  static const Color lightActiveNav = Color(0xFFE2E2E7);
  static const Color lightActiveNavText = Color(0xFF111827);
  static const Color lightNewBtnBg = Color(0xFF18181B);
  static const Color lightNewBtnText = Color(0xFFFFFFFF);
  static const Color lightDivider = Color(0xFFE4E4E7);

  // ═══════════════════════════════════════════════════════════════════
  // ThemeData builders (Material defaults, not used for explicit colors)
  // ═══════════════════════════════════════════════════════════════════
  static ThemeData darkTheme() {
    return _build(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkCanvas,
      cardColor: darkCardCollapsed,
      dividerColor: darkDivider,
      primaryText: darkPrimaryText,
      secondaryText: darkSecondaryText,
      iconColor: darkPrimaryText,
      newBtnBg: darkNewBtnBg,
      newBtnText: darkNewBtnText,
    );
  }

  static ThemeData lightTheme() {
    return _build(
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightCanvas,
      cardColor: lightCardCollapsed,
      dividerColor: lightDivider,
      primaryText: lightPrimaryText,
      secondaryText: lightSecondaryText,
      iconColor: lightPrimaryText,
      newBtnBg: lightNewBtnBg,
      newBtnText: lightNewBtnText,
    );
  }

  static ThemeData _build({
    required Brightness brightness,
    required Color scaffoldBackgroundColor,
    required Color cardColor,
    required Color dividerColor,
    required Color primaryText,
    required Color secondaryText,
    required Color iconColor,
    required Color newBtnBg,
    required Color newBtnText,
  }) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      cardColor: cardColor,
      dividerTheme: DividerThemeData(color: dividerColor, thickness: 1),
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: primaryText,
        onPrimary: newBtnText,
        secondary: secondaryText,
        onSecondary: newBtnText,
        surface: cardColor,
        onSurface: primaryText,
        error: const Color(0xFFEF4444),
        onError: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        hintStyle: TextStyle(color: secondaryText, fontSize: 13),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: newBtnBg,
          foregroundColor: newBtnText,
          elevation: 0,
          disabledBackgroundColor: newBtnBg.withValues(alpha: 0.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryText,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontSize: 13),
        ),
      ),
      iconTheme: IconThemeData(color: iconColor, size: 20),
      textTheme: TextTheme(
        displayLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: primaryText,
          letterSpacing: -0.5,
        ),
        titleLarge: TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          color: primaryText,
        ),
        bodyLarge: TextStyle(fontSize: 15, color: primaryText, height: 1.5),
        bodyMedium: TextStyle(fontSize: 13.5, color: secondaryText, height: 1.5),
        labelMedium: TextStyle(fontSize: 11.5, color: secondaryText),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: newBtnBg,
        foregroundColor: newBtnText,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        modalBackgroundColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // Explicit color accessors (widgets should use these, not colorScheme)
  // ════════════════════════════════════════════════════════════════════
  static Color canvasColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkCanvas : lightCanvas;

  static Color sidebarColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkSidebar : lightSidebar;

  static Color cardCollapsedColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkCardCollapsed : lightCardCollapsed;

  static Color cardExpandedColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkCardExpanded : lightCardExpanded;

  static Color cardBorderCollapsedColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkBorderCollapsed : lightBorderCollapsed;

  static Color cardBorderExpandedColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkBorderExpanded : lightBorderExpanded;

  static Color primaryTextColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkPrimaryText : lightPrimaryText;

  static Color secondaryTextColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkSecondaryText : lightSecondaryText;

  static Color mutedTextColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkMutedText : lightMutedText;

  static Color activeNavColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkActiveNav : lightActiveNav;

  static Color activeNavBadgeColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkMutedText : lightMutedText;

  static Color activeNavTextColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkActiveNavText : lightActiveNavText;

  static Color primaryActionButtonBgColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkNewBtnBg : lightNewBtnBg;

  static Color primaryActionButtonTextColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkNewBtnText : lightNewBtnText;

  static Color dividerColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkDivider : lightDivider;

  static Color destructiveColor() => const Color(0xFFEF4444);
}
