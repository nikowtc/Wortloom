import 'package:flutter/material.dart';

/// Centralized motion tokens and transition helpers for Wortloom.
///
/// Strictly follows a calm, editorial motion grammar using built-in Flutter
/// animation primitives only:
/// - Micro-interactions (hover, press, toggle, icon swap): 180ms
/// - Card expansion, tab/content switching, filter updates: 220ms
/// - Screen/page transitions, modal/sheet presentation: 260ms
/// - Entry/general curve: [Curves.easeOutCubic]
/// - Exit/closing curve: [Curves.easeInCubic]
///
/// All helpers automatically honor [MediaQuery.disableAnimationsOf] so when
/// OS animations are disabled, durations resolve to [Duration.zero].
class AppMotion {
  AppMotion._();

  /// Micro-interactions: hover, press, toggle, icon swap (180ms).
  static const Duration micro = Duration(milliseconds: 180);

  /// Card expansion, tab/content switching, filter changes (220ms).
  static const Duration standard = Duration(milliseconds: 220);

  /// Screen/page transitions, dialogs, bottom sheets (260ms).
  static const Duration page = Duration(milliseconds: 260);

  // Backwards-compatible aliases aligned with the centralized token scale.
  static const Duration fast = micro;
  static const Duration normal = standard;
  static const Duration emphasized = page;

  /// Entry and general motion curve.
  static const Curve curve = Curves.easeOutCubic;

  /// Exit and closing motion curve.
  static const Curve exitCurve = Curves.easeInCubic;

  /// Standard subtle pressed scale for micro-interactions.
  static const double pressedScale = 0.97;

  /// Standard subtle vertical slide offset for screen/tab switches.
  static const Offset subtleSlideOffset = Offset(0, 0.025);

  /// Returns true when the OS or user accessibility settings disable animations.
  static bool reduceMotion(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// Resolves [base] to [Duration.zero] when reduced motion is active.
  static Duration resolve(BuildContext context, Duration base) =>
      reduceMotion(context) ? Duration.zero : base;

  static Duration microOf(BuildContext context) => resolve(context, micro);
  static Duration standardOf(BuildContext context) => resolve(context, standard);
  static Duration pageOf(BuildContext context) => resolve(context, page);

  /// Stagger offset per item in lists/grids, capped to keep long lists snappy.
  static Duration staggerDelay(int index) {
    final clamped = index.clamp(0, 6);
    return Duration(milliseconds: clamped * 20);
  }

  /// Accessibility-aware stagger delay.
  static Duration staggerOf(BuildContext context, int index) =>
      reduceMotion(context) ? Duration.zero : staggerDelay(index);
}

/// Crisp, non-bouncing fade + scale dialog presentation (260ms, or 0ms if reduced).
Future<T?> showWortloomDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final reduced = AppMotion.reduceMotion(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.44),
    transitionDuration: reduced ? Duration.zero : AppMotion.page,
    pageBuilder: (dialogContext, _, _) => builder(dialogContext),
    transitionBuilder: (_, animation, _, child) {
      if (reduced) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.curve,
        reverseCurve: AppMotion.exitCurve,
      );
      final scale = Tween<double>(begin: 0.96, end: 1.0).animate(curved);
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

/// Smooth editorial modal bottom sheet presentation (260ms, or 0ms if reduced).
Future<T?> showWortloomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) {
  final reduced = AppMotion.reduceMotion(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.44),
    transitionDuration: reduced ? Duration.zero : AppMotion.page,
    pageBuilder: (sheetContext, _, _) => Align(
      alignment: Alignment.bottomCenter,
      child: builder(sheetContext),
    ),
    transitionBuilder: (_, animation, _, child) {
      if (reduced) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.curve,
        reverseCurve: AppMotion.exitCurve,
      );
      final slide = Tween<Offset>(
        begin: const Offset(0, 0.12),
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

/// Snappy staggered entrance (fade + subtle upward slide) for entry cards.
///
/// Plays once for the initial visible viewport batch ([index] < [maxAnimatedIndex]).
/// Skips allocating an [AnimationController] for scrolled-in items or when OS
/// animations are disabled so large lists scroll at full speed.
class StaggeredEntrance extends StatefulWidget {
  static const int maxAnimatedIndex = 12;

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
  AnimationController? _controller;
  Animation<double>? _opacity;
  Animation<Offset>? _slide;
  bool _started = false;

  bool get _shouldAnimate => widget.index < StaggeredEntrance.maxAnimatedIndex;

  @override
  void initState() {
    super.initState();
    if (_shouldAnimate) {
      final controller = AnimationController(
        vsync: this,
        duration: AppMotion.standard,
      );
      final curved = CurvedAnimation(
        parent: controller,
        curve: AppMotion.curve,
      );
      _controller = controller;
      _opacity = curved;
      _slide = Tween<Offset>(
        begin: AppMotion.subtleSlideOffset,
        end: Offset.zero,
      ).animate(curved);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || _controller == null) return;
    _started = true;

    if (AppMotion.reduceMotion(context)) {
      _controller!.value = 1.0;
      return;
    }

    final delay = AppMotion.staggerDelay(widget.index);
    if (delay == Duration.zero) {
      _controller!.forward();
    } else {
      Future<void>.delayed(delay, () {
        if (mounted) _controller?.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller == null || AppMotion.reduceMotion(context)) {
      return widget.child;
    }
    return FadeTransition(
      opacity: _opacity!,
      child: SlideTransition(
        position: _slide!,
        child: widget.child,
      ),
    );
  }
}

/// Crisp top-aligned [AnimatedSwitcher] with [FadeTransition] + subtle
/// [SlideTransition] (`Offset(0, 0.025)` -> `Offset.zero`) for smooth
/// language, category, filter, and empty-state transitions.
class WortloomContentSwitcher extends StatelessWidget {
  final Object switchKey;
  final Widget child;
  final Duration duration;
  final Offset slideOffset;

  const WortloomContentSwitcher({
    super.key,
    required this.switchKey,
    required this.child,
    this.duration = AppMotion.standard,
    this.slideOffset = AppMotion.subtleSlideOffset,
  });

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reduceMotion(context);
    return AnimatedSwitcher(
      duration: reduced ? Duration.zero : duration,
      reverseDuration: reduced ? Duration.zero : AppMotion.micro,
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
        if (reduced) return child;
        final slide = Tween<Offset>(
          begin: slideOffset,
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

/// Smoothly expands or collapses child content without layout jumps by
/// combining [ClipRect] and [AnimatedSize], honoring reduced motion.
class WortloomAnimatedSize extends StatelessWidget {
  final Widget child;
  final Duration duration;
  final AlignmentGeometry alignment;

  const WortloomAnimatedSize({
    super.key,
    required this.child,
    this.duration = AppMotion.standard,
    this.alignment = Alignment.topCenter,
  });

  @override
  Widget build(BuildContext context) {
    final resolved = AppMotion.resolve(context, duration);
    if (resolved == Duration.zero) {
      return child;
    }
    return ClipRect(
      child: AnimatedSize(
        duration: resolved,
        reverseDuration: AppMotion.microOf(context),
        curve: AppMotion.curve,
        alignment: alignment,
        child: child,
      ),
    );
  }
}

/// Interactive desktop/web/mobile wrapper providing:
/// - Mouse hover and keyboard focus states (unified as visual highlight)
/// - Tactile micro-scale on press ([pressScale], defaults to 0.97 -> 1.0)
/// - Optional subtle vertical hover lift without heavy shadows
/// - Automatic reduced-motion compliance via [MediaQuery.disableAnimationsOf]
class HoverInteractive extends StatefulWidget {
  final Widget Function(BuildContext context, bool hovered, bool pressed) builder;
  final VoidCallback? onTap;
  final bool enabled;
  final double hoverLift;
  final double pressScale;
  final bool focusable;

  const HoverInteractive({
    super.key,
    required this.builder,
    this.onTap,
    this.enabled = true,
    this.hoverLift = 0.0,
    this.pressScale = AppMotion.pressedScale,
    this.focusable = true,
  });

  @override
  State<HoverInteractive> createState() => _HoverInteractiveState();
}

class _HoverInteractiveState extends State<HoverInteractive> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reduceMotion(context);
    final duration = reduced ? Duration.zero : AppMotion.micro;
    final active = widget.enabled && (_hovered || _focused);
    final canTap = widget.enabled && widget.onTap != null;
    final dy = (!reduced && active && !_pressed) ? -widget.hoverLift : 0.0;
    final scale = (!reduced && canTap && _pressed) ? widget.pressScale : 1.0;

    Widget content = AnimatedScale(
      scale: scale,
      duration: duration,
      curve: AppMotion.curve,
      child: AnimatedContainer(
        duration: duration,
        curve: AppMotion.curve,
        transform: Matrix4.translationValues(0, dy, 0),
        child: widget.builder(context, active, _pressed),
      ),
    );

    content = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: canTap ? widget.onTap : null,
      onTapDown: canTap ? (_) => setState(() => _pressed = true) : null,
      onTapUp: canTap ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: canTap ? () => setState(() => _pressed = false) : null,
      child: content,
    );

    if (canTap && widget.focusable) {
      return FocusableActionDetector(
        enabled: widget.enabled,
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (value) {
          if (_hovered != value) {
            setState(() {
              _hovered = value;
              if (!value) _pressed = false;
            });
          }
        },
        onShowFocusHighlight: (value) {
          if (_focused != value) {
            setState(() => _focused = value);
          }
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: content,
      );
    }

    return MouseRegion(
      cursor: canTap ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: widget.enabled ? (_) => setState(() => _hovered = true) : null,
      onExit: widget.enabled
          ? (_) => setState(() {
                _hovered = false;
                _pressed = false;
              })
          : null,
      child: content,
    );
  }
}
