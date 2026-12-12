import 'package:flutter/material.dart';

/// A zero-bug segmented pill switcher.
///
/// Active tab: dark elevated background `Color(0xFF2B2B33)` with a 1px
/// `Color(0xFF4F46E5)` border and crisp white text. Inactive tabs: muted grey
/// text `Color(0xFF9CA3AF)`. The pill background slides with `AnimatedAlign`
/// (240ms, Curves.easeOutCubic).
class AnimatedPillTabs extends StatefulWidget {
  final List<String> labels;
  final List<String> values;
  final String activeValue;
  final ValueChanged<String> onValueChanged;

  const AnimatedPillTabs({
    super.key,
    required this.labels,
    required this.values,
    required this.activeValue,
    required this.onValueChanged,
  });

  @override
  State<AnimatedPillTabs> createState() => _AnimatedPillTabsState();
}

class _AnimatedPillTabsState extends State<AnimatedPillTabs> {
  late Alignment _alignment;

  @override
  void initState() {
    super.initState();
    _alignment = _alignmentFor(widget.activeValue);
  }

  @override
  void didUpdateWidget(AnimatedPillTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeValue != widget.activeValue) {
      setState(() {
        _alignment = _alignmentFor(widget.activeValue);
      });
    }
  }

  Alignment _alignmentFor(String value) {
    final index = widget.values.indexOf(value);
    final count = widget.values.length;
    if (index <= 0) return Alignment.centerLeft;
    if (index >= count - 1) return Alignment.centerRight;
    // Evenly distribute intermediate tabs across the pill width.
    return Alignment((index / (count - 1) * 2 - 1), 0);
  }

  static const _activeBg = Color(0xFF2B2B33);
  static const _activeBorder = Color(0xFF4F46E5);
  static const _activeText = Colors.white;
  static const _inactiveText = Color(0xFF9CA3AF);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10), width: 0.5),
      ),
      child: AnimatedAlign(
        alignment: _alignment,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(widget.labels.length, (i) {
              final isActive = widget.activeValue == widget.values[i];
              return GestureDetector(
                onTap: () => widget.onValueChanged(widget.values[i]),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isActive ? _activeBg : Colors.transparent,
                    border: isActive
                        ? Border.all(color: _activeBorder, width: 1)
                        : null,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.labels[i],
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isActive ? _activeText : _inactiveText,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
