import 'package:flutter/material.dart';
import 'package:palabra/theme/app_theme.dart';

/// Context-aware German character bar.
///
/// Shown only when the active language is 'de' (Almanca). Hidden completely
/// when the language is 'en' (İngilizce) so the editor stays ultra-clean.
///
/// Clicking a button inserts the character at the active cursor position
/// (TextEditingController.selection) of whichever field currently has focus,
/// keeping focus intact.
class GermanCharBar extends StatefulWidget {
  /// Called when a character should be inserted at the current cursor position.
  final void Function(String char) onInsert;

  /// Whether the bar is visible (true only when active language is 'de').
  final bool visible;

  const GermanCharBar({super.key, required this.onInsert, this.visible = false});

  @override
  State<GermanCharBar> createState() => _GermanCharBarState();
}

class _GermanCharBarState extends State<GermanCharBar> {
  bool _upper = false;

  static const List<String> _lowerChars = ['ä', 'ö', 'ü', 'ß'];
  static const List<String> _upperChars = ['Ä', 'Ö', 'Ü', 'ẞ'];

  void _toggle() => setState(() => _upper = !_upper);

  @override
  Widget build(BuildContext context) {
    if (!widget.visible) return const SizedBox.shrink();

    final chars = _upper ? _upperChars : _lowerChars;
    final primary = AppTheme.primaryTextColor(context);

    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        shrinkWrap: true,
        children: [
          const SizedBox(width: 10),
          _ShiftButton(upper: _upper, onPressed: _toggle),
          const SizedBox(width: 8),
          for (final ch in chars) ...[
            _CharButton(char: ch, onPressed: () => widget.onInsert(ch), primary: primary),
            const SizedBox(width: 8),
          ],
          const SizedBox(width: 10),
        ],
      ),
    );
  }
}

class _CharButton extends StatelessWidget {
  final String char;
  final VoidCallback onPressed;
  final Color primary;

  const _CharButton({required this.char, required this.onPressed, required this.primary});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onPressed,
        child: Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppTheme.cardCollapsedColor(context),
            border: Border.all(color: AppTheme.cardBorderCollapsedColor(context), width: 1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(char, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: primary)),
        ),
      ),
    );
  }
}

class _ShiftButton extends StatelessWidget {
  final bool upper;
  final VoidCallback onPressed;

  const _ShiftButton({required this.upper, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final primary = AppTheme.primaryTextColor(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onPressed,
        child: Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: upper
                ? AppTheme.primaryActionButtonBgColor(context)
                : AppTheme.cardCollapsedColor(context),
            border: Border.all(color: AppTheme.cardBorderCollapsedColor(context), width: 1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            '↑',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: upper
                  ? AppTheme.primaryActionButtonTextColor(context)
                  : primary,
            ),
          ),
        ),
      ),
    );
  }
}
