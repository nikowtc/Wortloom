import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:palabra/providers/app_provider.dart';
import 'package:palabra/theme/app_theme.dart';
import 'package:provider/provider.dart';

/// Compact day-stepper pill (height 38) matching the card surface & 1px border.
///
/// Left `<` steps back one day, center toggles today / clears, right `>`
/// steps forward one day (muted when no filter is active).
class QuickDayStepper extends StatelessWidget {
  const QuickDayStepper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final mode = provider.dateFilterMode;
        final primary = provider.primaryDate;
        final today = DateTime.now();
        final todayNorm = DateTime(today.year, today.month, today.day);

        String label;
        if (mode == DateFilterMode.none) {
          label = 'Tümü';
        } else if (primary != null && _isSameDay(primary, todayNorm)) {
          label = 'Bugün';
        } else if (primary != null && _isSameDay(primary, todayNorm.subtract(const Duration(days: 1)))) {
          label = 'Dün';
        } else if (primary != null) {
          label = DateFormat('d MMM', 'tr_TR').format(primary);
        } else {
          label = 'Tümü';
        }

        final active = mode != DateFilterMode.none;
        final surface = AppTheme.cardCollapsedColor(context);
        final border = AppTheme.cardBorderCollapsedColor(context);
        final text = AppTheme.primaryTextColor(context);
        final muted = AppTheme.mutedTextColor(context);

        return Container(
          height: 38,
          decoration: BoxDecoration(
            color: surface,
            border: Border.all(color: border, width: 1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StepIcon(
                icon: Icons.chevron_left,
                onTap: provider.stepDayPrevious,
                muted: !active,
                text: text,
                mutedColor: muted,
              ),
              const SizedBox(width: 2),
              GestureDetector(
                onTap: provider.toggleTodayFilter,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: active ? AppTheme.activeNavColor(context) : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: active ? AppTheme.activeNavTextColor(context) : text,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 2),
              _StepIcon(
                icon: Icons.chevron_right,
                onTap: active ? provider.stepDayNext : null,
                muted: !active,
                text: text,
                mutedColor: muted,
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

class _StepIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool muted;
  final Color text;
  final Color mutedColor;

  const _StepIcon({
    required this.icon,
    required this.onTap,
    required this.muted,
    required this.text,
    required this.mutedColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(7),
          child: Icon(
            icon,
            size: 16,
            color: muted ? mutedColor.withValues(alpha: 0.45) : text,
          ),
        ),
      ),
    );
  }
}
