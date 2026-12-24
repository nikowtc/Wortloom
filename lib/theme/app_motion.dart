import 'package:flutter/material.dart';

/// Centralized motion tokens and transition helpers for Wortloom.
///
/// Strictly follows a crisp, utilitarian editorial motion grammar:
/// - All transitions live within 150–240ms.
/// - Zero overshoot/bounce curves; strictly [Curves.easeOutCubic] and [Curves.easeOutQuart].
class AppMotion {
  AppMotion._();

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration emphasized = Duration(milliseconds: 230);

  static const Curve curve = Curves.easeOutCubic;
  static const Curve decelerate = Curves.easeOutQuart;
  static const Curve exitCurve = Curves.easeInCubic;

  /// Stagger offset per item in lists/grids, capped to keep long lists instantaneous.
  static Duration staggerDelay(int index) {
    final clamped = index.clamp(0, 7);
    return Duration(milliseconds: clamped * 22);
  }
}

/// Crisp, non-bouncing fade + scale dialog presentation (200ms).
Future<T?> showWortloomDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.44),
    transitionDuration: AppMotion.normal,
    pageBuilder: (dialogContext, _, _) => builder(dialogContext),
    transitionBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.decelerate,
        reverseCurve: AppMotion.exitCurve,
      );
      final scale = Tween<double>(begin: 0.955, end: 1.0).animate(curved);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: scale,
          child: child,
        ),
      );
    },
  );
}

/// Smooth editorial modal bottom sheet presentation (220ms) with subtle scale + fade.
Future<T?> showWortloomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.44),
    transitionDuration: AppMotion.emphasized,
    pageBuilder: (sheetContext, _, _) => Align(
      alignment: Alignment.bottomCenter,
      child: builder(sheetContext),
    ),
    transitionBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.decelerate,
        reverseCurve: AppMotion.exitCurve,
      );
      final slide = Tween<Offset>(
        begin: const Offset(0, 0.14),
        end: Offset.zero,
      ).animate(curved);
      final scale = Tween<double>(begin: 0.985, end: 1.0).animate(curved);

      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: slide,
          child: ScaleTransition(
            scale: scale,
            alignment: Alignment.bottomCenter,
            child: child,
          ),
        ),
      );
    },
  );
}

/// Snappy staggered entrance (fade + micro 8px upward slide) for entry cards.
///
/// Plays once when mounted under a fresh filter/category/language context.
class StaggeredEntrance extends StatefulWidget {
  final int index;
  final Widget child;

  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
  });

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.normal,
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.decelerate,
    );
    _opacity = curved;
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.035),
      end: Offset.zero,
    ).animate(curved);

    final delay = AppMotion.staggerDelay(widget.index);
    if (delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}

/// Crisp top-aligned [AnimatedSwitcher] for smooth language, category, and day transitions.
class WortloomContentSwitcher extends StatelessWidget {
  final Object switchKey;
  final Widget child;
  final Duration duration;

  const WortloomContentSwitcher({
    super.key,
    required this.switchKey,
    required this.child,
    this.duration = AppMotion.normal,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      reverseDuration: AppMotion.fast,
      switchInCurve: AppMotion.curve,
      switchOutCurve: AppMotion.exitCurve,
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          alignment: Alignment.topCenter,
          children: [
            ...previousChildren,
            ?currentChild,
          ],
        );
      },
      transitionBuilder: (child, animation) {
        final slide = Tween<Offset>(
          begin: const Offset(0, 0.012),
          end: Offset.zero,
        ).animate(animation);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: slide,
            child: child,
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey<Object>(switchKey),
        child: child,
      ),
    );
  }
}

/// Interactive desktop hover wrapper providing subtle surface/border emphasis
/// and a micro vertical lift without heavy shadows.
class HoverInteractive extends StatefulWidget {
  final Widget Function(BuildContext context, bool hovered, bool pressed) builder;
  final VoidCallback? onTap;
  final bool enabled;
  final double hoverLift;

  const HoverInteractive({
    super.key,
    required this.builder,
    this.onTap,
    this.enabled = true,
    this.hoverLift = 0.0,
  });

  @override
  State<HoverInteractive> createState() => _HoverInteractiveState();
}

class _HoverInteractiveState extends State<HoverInteractive> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final dy = (widget.enabled && _hovered && !_pressed) ? -widget.hoverLift : 0.0;
    return MouseRegion(
      cursor: widget.enabled && widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: widget.enabled ? (_) => setState(() => _hovered = true) : null,
      onExit: widget.enabled
          ? (_) => setState(() {
                _hovered = false;
                _pressed = false;
              })
          : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.enabled ? widget.onTap : null,
        onTapDown: widget.enabled && widget.onTap != null
            ? (_) => setState(() => _pressed = true)
            : null,
        onTapUp: widget.enabled && widget.onTap != null
            ? (_) => setState(() => _pressed = false)
            : null,
        onTapCancel: widget.enabled && widget.onTap != null
            ? () => setState(() => _pressed = false)
            : null,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.curve,
          transform: Matrix4.translationValues(0, dy, 0),
          child: widget.builder(context, _hovered, _pressed),
        ),
      ),
    );
  }
}
