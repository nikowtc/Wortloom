import 'package:flutter/material.dart';
import 'package:wortloom/l10n/app_strings.dart';
import 'package:wortloom/theme/app_motion.dart';
import 'package:wortloom/theme/app_theme.dart';

/// Compact tactile keycap strip for German (`ä ö ü ß`) and Spanish
/// (`á é í ó ú ñ ü ¿ ¡`) special characters.
///
/// Shown when editing German ('de') or Spanish ('es') entries. Inserts the chosen
/// character at the active text cursor without disrupting focus.
class SpecialCharBar extends StatefulWidget {
  final String language; // 'de' | 'es' | 'en'
  final void Function(String char) onInsert;

  const SpecialCharBar({
    super.key,
    required this.language,
    required this.onInsert,
  });

  static bool supportsLanguage(String lang) => lang == 'de' || lang == 'es';

  @override
  State<SpecialCharBar> createState() => _SpecialCharBarState();
}

class _SpecialCharBarState extends State<SpecialCharBar> {
  bool _upper = false;

  static const List<String> _deLower = ['ä', 'ö', 'ü', 'ß'];
  static const List<String> _deUpper = ['Ä', 'Ö', 'Ü', 'ẞ'];

  static const List<String> _esLower = ['á', 'é', 'í', 'ó', 'ú', 'ñ', 'ü', '¿', '¡'];
  static const List<String> _esUpper = ['Á', 'É', 'Í', 'Ó', 'Ú', 'Ñ', 'Ü', '¿', '¡'];

  List<String> _charsFor(String lang) {
    if (lang == 'de') return _upper ? _deUpper : _deLower;
    if (lang == 'es') return _upper ? _esUpper : _esLower;
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    if (!SpecialCharBar.supportsLanguage(widget.language)) {
      return const SizedBox.shrink();
    }

    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);
    final chars = _charsFor(widget.language);
    final isSpanish = widget.language == 'es';
    final keyWidth = isSpanish ? 30.0 : 34.0;

    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _KeyCap(
                  label: '↑',
                  tooltip: _upper ? s.lowercaseTooltip : s.uppercaseTooltip,
                  active: _upper,
                  width: keyWidth,
                  onTap: () => setState(() => _upper = !_upper),
                  colors: c,
                ),
                const SizedBox(width: 5),
                for (final ch in chars) ...[
                  _KeyCap(
                    label: ch,
                    tooltip: s.insertCharTooltip(ch),
                    active: false,
                    width: keyWidth,
                    onTap: () => widget.onInsert(ch),
                    colors: c,
                  ),
                  const SizedBox(width: 5),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          s.specialCharsLabel(widget.language),
          style: TextStyle(
            fontSize: 11,
            color: c.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _KeyCap extends StatelessWidget {
  final String label;
  final String tooltip;
  final bool active;
  final double width;
  final VoidCallback onTap;
  final WortloomColors colors;

  const _KeyCap({
    required this.label,
    required this.tooltip,
    required this.active,
    required this.width,
    required this.onTap,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: HoverInteractive(
        onTap: onTap,
        builder: (context, hovered, pressed) => AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.curve,
          width: width,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active
                ? colors.accentSolidBg
                : (hovered ? colors.surfaceHover : colors.surfaceSubtle),
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: active
                  ? colors.accentSolidBg
                  : (hovered ? colors.borderStrong : colors.border),
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: active ? colors.accentOnSolid : colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
