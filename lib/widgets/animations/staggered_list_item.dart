import 'package:flutter/material.dart';

/// Smooth entrance animation (fade + slight upward slide) combined with a
/// tactile press scale (0.985 on tap down) for word/grammar/sentence cards.
class StaggeredListItem extends StatefulWidget {
  final Widget child;
  final int index;
  final VoidCallback? onTap;
  final Duration entranceDelay;

  const StaggeredListItem({
    super.key,
    required this.child,
    required this.index,
    this.onTap,
    this.entranceDelay = const Duration(milliseconds: 60),
  });

  @override
  State<StaggeredListItem> createState() => _StaggeredListItemState();
}

class _StaggeredListItemState extends State<StaggeredListItem> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.985 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOutCubic,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 16 * (1 - value)),
                child: child,
              ),
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}
