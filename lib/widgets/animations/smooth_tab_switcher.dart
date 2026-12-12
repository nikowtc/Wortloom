import 'package:flutter/material.dart';

/// Switches tab content with a subtle vertical slide + fade transition.
///
/// Duration: 260ms, curve: Curves.easeOutCubic.
class SmoothTabSwitcher extends StatelessWidget {
  final Widget child;

  const SmoothTabSwitcher({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeOutCubic,
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.08),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
