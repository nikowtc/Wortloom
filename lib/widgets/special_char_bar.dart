import 'package:flutter/material.dart';
import 'package:wortloom/l10n/app_strings.dart';
import 'package:wortloom/models/language_model.dart';
import 'package:wortloom/theme/app_motion.dart';
import 'package:wortloom/theme/app_theme.dart';

/// Tactile special-character strip / expandable mini-keyboard driven dynamically
/// by a [StudyLanguage]'s configured [specialChars].
///
/// - Empty list: renders nothing.
/// - Compact set (<= 12 keys, e.g. German/Spanish/Turkish): single-row strip.
/// - Full alphabet (> 12 keys, e.g. Russian Cyrillic / Greek): clean collapsible
///   multi-row mini-keyboard so every letter is immediately reachable.
class SpecialCharBar extends StatefulWidget {
  final String shortCode;
  final List<String> chars;
  final void Function(String char) onInsert;

  const SpecialCharBar({
    super.key,
    required this.shortCode,
    required this.chars,
    required this.onInsert,
  });

  @override
  State<SpecialCharBar> createState() => _SpecialCharBarState();
}

class _SpecialCharBarState extends State<SpecialCharBar> {
  bool _upper = false;
  bool _expanded = true;

  bool get _isMiniKeyboard => widget.chars.length > 12;

  String _displayChar(String raw) =>
      _upper ? StudyLanguage.uppercaseChar(raw) : raw;

  @override
  Widget build(BuildContext context) {
    if (widget.chars.isEmpty) {
      return const SizedBox.shrink();
    }

    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);

    if (!_isMiniKeyboard) {
      final keyWidth = widget.chars.length > 6 ? 30.0 : 34.0;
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
                  for (final ch in widget.chars) ...[
                    _KeyCap(
                      label: _displayChar(ch),
                      tooltip: s.insertCharTooltip(_displayChar(ch)),
                      active: false,
                      width: keyWidth,
                      onTap: () => widget.onInsert(_displayChar(ch)),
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
            s.specialCharsLabel(widget.shortCode),
            style: TextStyle(
              fontSize: 11,
              color: c.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
    }

    // Full alphabet mini-keyboard (e.g. Russian Cyrillic, Greek, French)
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: c.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _KeyCap(
                label: '↑',
                tooltip: _upper ? s.lowercaseTooltip : s.uppercaseTooltip,
                active: _upper,
                width: 30,
                height: 26,
                onTap: () => setState(() => _upper = !_upper),
                colors: c,
              ),
              const SizedBox(width: 8),
              Text(
                '${widget.shortCode.toUpperCase()} · ${s.keyboardToggleLabel}',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: c.textSecondary,
                ),
              ),
              const Spacer(),
              HoverInteractive(
                onTap: () => setState(() => _expanded = !_expanded),
                builder: (context, hovered, _) => AnimatedContainer(
                  duration: AppMotion.microOf(context),
                  curve: AppMotion.curve,
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: hovered ? c.surfaceHover : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _expanded ? s.hideKeyboard : s.showKeyboard,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: c.accentText,
                        ),
                      ),
                      const SizedBox(width: 2),
                      AnimatedRotation(
                        turns: _expanded ? 0.5 : 0.0,
                        duration: AppMotion.microOf(context),
                        curve: AppMotion.curve,
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 15,
                          color: c.accentText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          WortloomAnimatedSize(
            duration: AppMotion.standard,
            alignment: Alignment.topLeft,
            child: _expanded
                ? Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Wrap(
                      spacing: 5,
                      runSpacing: 5,
                      children: [
                        for (final ch in widget.chars)
                          _KeyCap(
                            label: _displayChar(ch),
                            tooltip: null,
                            active: false,
                            width: 31,
                            height: 29,
                            onTap: () => widget.onInsert(_displayChar(ch)),
                            colors: c,
                          ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _KeyCap extends StatelessWidget {
  final String label;
  final String? tooltip;
  final bool active;
  final double width;
  final double height;
  final VoidCallback onTap;
  final WortloomColors colors;

  const _KeyCap({
    required this.label,
    required this.tooltip,
    required this.active,
    required this.width,
    this.height = 28,
    required this.onTap,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final cap = HoverInteractive(
      onTap: onTap,
      focusable: false,
      builder: (context, hovered, pressed) => AnimatedContainer(
        duration: AppMotion.microOf(context),
        curve: AppMotion.curve,
        width: width,
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active
              ? colors.accentSolidBg
              : (hovered ? colors.surfaceHover : colors.surfaceSubtle),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: active
                ? colors.accentSolidBg
                : (hovered ? colors.accentBorder : colors.border),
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
    );

    if (tooltip == null || tooltip!.isEmpty) return cap;
    return Tooltip(message: tooltip!, child: cap);
  }
}
