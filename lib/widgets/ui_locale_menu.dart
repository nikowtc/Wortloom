import 'package:flutter/material.dart';
import 'package:wortloom/l10n/app_strings.dart';
import 'package:wortloom/providers/app_provider.dart';
import 'package:wortloom/theme/app_motion.dart';
import 'package:wortloom/theme/app_theme.dart';

/// Compact dropdown menu (`AZ ▾`, `TR ▾`, `EN ▾`, ...) listing all 10 supported
/// interface languages with native names and active check indicator.
class UiLocaleMenuButton extends StatelessWidget {
  final bool showGlobeIcon;
  final double height;
  final bool filledSurface;

  const UiLocaleMenuButton({
    super.key,
    this.showGlobeIcon = false,
    this.height = 32,
    this.filledSurface = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);
    final provider = appProviderOf(context);

    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      tooltip: '',
      offset: Offset(0, height + 6),
      constraints: const BoxConstraints(minWidth: 196, maxHeight: 360),
      onSelected: provider.setUiLocale,
      itemBuilder: (_) => [
        for (final loc in AppLocale.values)
          PopupMenuItem<String>(
            value: loc.code,
            height: 38,
            child: Row(
              children: [
                SizedBox(
                  width: 26,
                  child: Text(
                    loc.shortCode,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                      color: s.locale == loc ? c.accentText : c.textMuted,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    loc.nativeName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight:
                          s.locale == loc ? FontWeight.w600 : FontWeight.w400,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 16,
                  child: s.locale == loc
                      ? Icon(Icons.check_rounded, size: 15, color: c.accentText)
                      : null,
                ),
              ],
            ),
          ),
      ],
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: HoverInteractive(
          focusable: false,
          builder: (context, hovered, _) => AnimatedContainer(
            duration: AppMotion.microOf(context),
            curve: AppMotion.curve,
            height: height,
            padding: EdgeInsets.symmetric(
              horizontal: showGlobeIcon ? 9 : 8,
            ),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: hovered
                  ? c.surfaceHover
                  : (filledSurface ? c.surface : Colors.transparent),
              borderRadius: BorderRadius.circular(8.5),
              border: Border.all(
                color: hovered ? c.accentBorder : c.border,
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showGlobeIcon) ...[
                  Icon(
                    Icons.translate_rounded,
                    size: 14,
                    color: hovered ? c.accentText : c.textMuted,
                  ),
                  const SizedBox(width: 5),
                ],
                Text(
                  s.shortCode,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                    color: hovered ? c.textPrimary : c.textSecondary,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 14,
                  color: hovered ? c.accentText : c.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Mobile-friendly modal sheet listing all 10 UI languages.
Future<void> showUiLocalePickerSheet(BuildContext context) {
  final c = WortloomColors.of(context);
  final s = AppStrings.read(context);
  final provider = appProviderOf(context);

  return showWortloomSheet<void>(
    context: context,
    builder: (sheetContext) => Material(
      color: Colors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(sheetContext).size.height * 0.78,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            border: Border.all(color: c.border, width: 1),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(top: 12),
                    decoration: BoxDecoration(
                      color: c.borderStrong,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                  child: Text(
                    s.switchUiLanguageTooltip,
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                Container(height: 1, color: c.divider),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    itemCount: AppLocale.values.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 4),
                    itemBuilder: (_, index) {
                      final loc = AppLocale.values[index];
                      final active = provider.uiLocale == loc.code;
                      return HoverInteractive(
                        onTap: () {
                          provider.setUiLocale(loc.code);
                          Navigator.of(sheetContext).pop();
                        },
                        builder: (context, hovered, _) => AnimatedContainer(
                          duration: AppMotion.microOf(context),
                          curve: AppMotion.curve,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: active
                                ? c.accentSoft
                                : (hovered
                                    ? c.surfaceHover
                                    : Colors.transparent),
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: active
                                  ? c.accentBorder
                                  : Colors.transparent,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 32,
                                child: Text(
                                  loc.shortCode,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: active ? c.accentText : c.textMuted,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  loc.nativeName,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: active
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                              if (active)
                                Icon(
                                  Icons.check_rounded,
                                  size: 17,
                                  color: c.accentText,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
