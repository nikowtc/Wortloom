import 'package:flutter/material.dart';
import 'package:wortloom/l10n/app_strings.dart';
import 'package:wortloom/providers/app_provider.dart';
import 'package:wortloom/theme/app_motion.dart';
import 'package:wortloom/theme/app_theme.dart';
import 'package:provider/provider.dart';

/// Compact editorial day stepper (`< All days >`, `< Today >`, `< Yesterday >`).
///
/// Stepping left activates today or moves back one day; tapping the center
/// label toggles today / clears the date filter; stepping right advances one
/// day up to clearing the filter.
class QuickDayStepper extends StatelessWidget {
  final bool compact;
  final double? height;

  const QuickDayStepper({
    super.key,
    this.compact = false,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);

    return Selector<AppProvider, ({DateFilterMode mode, DateTime? primary})>(
      selector: (_, p) => (mode: p.dateFilterMode, primary: p.primaryDate),
      builder: (context, state, _) {
        final provider = appProviderOf(context);
        final mode = state.mode;
        final primary = state.primary;
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);

        String label;
        if (mode == DateFilterMode.none) {
          label = s.allDays;
        } else if (primary != null && _isSameDay(primary, today)) {
          label = s.today;
        } else if (primary != null &&
            _isSameDay(primary, today.subtract(const Duration(days: 1)))) {
          label = s.yesterday;
        } else if (primary != null) {
          label = s.formatShortDate(primary);
        } else {
          label = s.allDays;
        }

        final active = mode != DateFilterMode.none;
        final effectiveHeight = height ?? (compact ? 36.0 : 32.0);
        final btnSize = effectiveHeight - 4.0;
        final micro = AppMotion.microOf(context);

        return AnimatedContainer(
          duration: micro,
          curve: AppMotion.curve,
          height: effectiveHeight,
          padding: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: active ? c.accentSoft : c.surface,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: active ? c.accentBorder : c.border,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _StepButton(
                icon: Icons.chevron_left_rounded,
                tooltip: s.previousDay,
                onTap: provider.stepDayPrevious,
                disabled: false,
                size: btnSize,
                activeColor: active ? c.accentText : c.textSecondary,
                disabledColor: c.textMuted.withValues(alpha: 0.35),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: provider.toggleTodayFilter,
                  borderRadius: BorderRadius.circular(7),
                  child: SizedBox(
                    width: compact ? 78 : 88,
                    height: btnSize,
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: micro,
                        switchInCurve: AppMotion.curve,
                        switchOutCurve: AppMotion.exitCurve,
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: child,
                        ),
                        child: Text(
                          label,
                          key: ValueKey<String>(label),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: compact ? 12 : 12.5,
                            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                            letterSpacing: -0.1,
                            color: active ? c.accentText : c.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _StepButton(
                icon: Icons.chevron_right_rounded,
                tooltip: s.nextDay,
                onTap: active ? provider.stepDayNext : null,
                disabled: !active,
                size: btnSize,
                activeColor: active ? c.accentText : c.textSecondary,
                disabledColor: c.textMuted.withValues(alpha: 0.3),
              ),
            ],
          ),
        );
      },
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final bool disabled;
  final double size;
  final Color activeColor;
  final Color disabledColor;

  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    required this.disabled,
    required this.size,
    required this.activeColor,
    required this.disabledColor,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(7),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(
              icon,
              size: 16,
              color: disabled ? disabledColor : activeColor,
            ),
          ),
        ),
      ),
    );
  }
}
