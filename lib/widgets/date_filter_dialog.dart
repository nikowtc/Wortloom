import 'package:flutter/material.dart';
import 'package:wortloom/l10n/app_strings.dart';
import 'package:wortloom/providers/app_provider.dart';
import 'package:wortloom/theme/app_motion.dart';
import 'package:wortloom/theme/app_theme.dart';

/// Editorial date filter dialog supporting single-day, before/after, and range filters.
class DateFilterDialog extends StatefulWidget {
  const DateFilterDialog({super.key});

  @override
  State<DateFilterDialog> createState() => _DateFilterDialogState();
}

class _DateFilterDialogState extends State<DateFilterDialog> {
  late bool _range;
  DateTime? _singleDate;
  DateFilterMode _singleMode = DateFilterMode.onDay;
  DateTime? _rangeStart;
  DateTime? _rangeEnd;

  @override
  void initState() {
    super.initState();
    final provider = appProviderOf(context);
    final mode = provider.dateFilterMode;
    _range = mode == DateFilterMode.range;
    if (_range) {
      _rangeStart = provider.primaryDate;
      _rangeEnd = provider.secondaryDate;
    } else if (mode != DateFilterMode.none) {
      _singleDate = provider.primaryDate;
      _singleMode = mode;
    } else {
      final now = DateTime.now();
      _singleDate = DateTime(now.year, now.month, now.day);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);
    final provider = appProviderOf(context);
    final hasActiveFilter = provider.dateFilterMode != DateFilterMode.none;

    final canApply = _range
        ? (_rangeStart != null || _rangeEnd != null)
        : (_singleDate != null);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 420,
          maxHeight: MediaQuery.of(context).size.height * 0.86,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: c.border, width: 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 16, 14, 12),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 17, color: c.accentText),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        s.dateFilterTitle,
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close_rounded, size: 19, color: c.textMuted),
                      tooltip: s.close,
                    ),
                  ],
                ),
              ),
              Container(height: 1, color: c.divider),

              // Body
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Filter type selector
                      Row(
                        children: [
                          _ChoiceChip(
                            label: s.singleDate,
                            selected: !_range,
                            onTap: () => setState(() => _range = false),
                          ),
                          const SizedBox(width: 8),
                          _ChoiceChip(
                            label: s.dateRange,
                            selected: _range,
                            onTap: () => setState(() => _range = true),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      WortloomAnimatedSize(
                        duration: AppMotion.standard,
                        alignment: Alignment.topCenter,
                        child: AnimatedSwitcher(
                          duration: AppMotion.standardOf(context),
                          reverseDuration: AppMotion.microOf(context),
                          switchInCurve: AppMotion.curve,
                          switchOutCurve: AppMotion.exitCurve,
                          child: !_range
                              ? KeyedSubtree(
                                  key: const ValueKey('single'),
                                  child: _buildSingleDateSection(c, s),
                                )
                              : KeyedSubtree(
                                  key: const ValueKey('range'),
                                  child: _buildRangeSection(c, s),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Container(height: 1, color: c.divider),

              // Footer actions
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
                child: Row(
                  children: [
                    if (hasActiveFilter)
                      TextButton(
                        onPressed: () {
                          provider.clearDateFilter();
                          Navigator.of(context).pop();
                        },
                        style: TextButton.styleFrom(foregroundColor: c.destructive),
                        child: Text(s.clearDateFilter),
                      ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(s.cancel),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: canApply ? () => _apply(provider) : null,
                      child: Text(_range ? s.applyRange : s.apply),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSingleDateSection(WortloomColors c, AppStrings s) {
    final now = DateTime.now();
    final safeInitial = (_singleDate != null && !_singleDate!.isAfter(now))
        ? _singleDate!
        : now;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: c.canvas,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.border, width: 1),
          ),
          child: CalendarDatePicker(
            initialDate: safeInitial,
            firstDate: DateTime(2024),
            lastDate: now,
            onDateChanged: (d) => setState(() => _singleDate = d),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          s.comparison,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: c.textMuted,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            _ChoiceChip(
              label: s.onlyThisDay,
              selected: _singleMode == DateFilterMode.onDay,
              onTap: () => setState(() => _singleMode = DateFilterMode.onDay),
            ),
            _ChoiceChip(
              label: s.thisDayAndBefore,
              selected: _singleMode == DateFilterMode.before,
              onTap: () => setState(() => _singleMode = DateFilterMode.before),
            ),
            _ChoiceChip(
              label: s.thisDayAndAfter,
              selected: _singleMode == DateFilterMode.after,
              onTap: () => setState(() => _singleMode = DateFilterMode.after),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRangeSection(WortloomColors c, AppStrings s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.rangeDescription,
          style: TextStyle(fontSize: 13, color: c.textSecondary),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _RangeField(
                label: s.startDate,
                date: _rangeStart,
                onTap: () => _pickRangeDate(context, true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _RangeField(
                label: s.endDate,
                date: _rangeEnd,
                onTap: () => _pickRangeDate(context, false),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _pickRangeDate(BuildContext context, bool isStart) async {
    final provider = appProviderOf(context);
    final now = DateTime.now();
    final initial = (isStart ? _rangeStart : _rangeEnd) ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(2024),
      lastDate: now,
      locale: provider.materialLocale,
    );
    if (picked != null && mounted) {
      setState(() {
        if (isStart) {
          _rangeStart = picked;
        } else {
          _rangeEnd = picked;
        }
      });
    }
  }

  void _apply(AppProvider provider) {
    if (_range) {
      if (_rangeStart != null && _rangeEnd != null) {
        provider.setDateRangeFilter(_rangeStart!, _rangeEnd!);
      } else if (_rangeStart != null) {
        provider.setSingleDateFilter(_rangeStart!, DateFilterMode.onDay);
      } else if (_rangeEnd != null) {
        provider.setSingleDateFilter(_rangeEnd!, DateFilterMode.onDay);
      }
    } else if (_singleDate != null) {
      provider.setSingleDateFilter(_singleDate!, _singleMode);
    }
    Navigator.of(context).pop();
  }
}

class _ChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    return HoverInteractive(
      onTap: onTap,
      builder: (context, hovered, _) => AnimatedContainer(
        duration: AppMotion.microOf(context),
        curve: AppMotion.curve,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? c.accentSoft
              : (hovered ? c.surfaceHover : c.surfaceSubtle),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? c.accentBorder
                : (hovered ? c.borderStrong : c.border),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected ? c.accentText : c.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _RangeField extends StatelessWidget {
  final String label;
  final DateTime? date;
  final VoidCallback onTap;

  const _RangeField({
    required this.label,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);
    final formatted =
        date != null ? s.formatFullDate(date!) : s.selectDatePlaceholder;

    return HoverInteractive(
      onTap: onTap,
      builder: (context, hovered, _) => AnimatedContainer(
        duration: AppMotion.microOf(context),
        curve: AppMotion.curve,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: hovered ? c.surfaceHover : c.inputFill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hovered ? c.accentBorder : c.border,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: c.textMuted,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              formatted,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: date != null ? c.textPrimary : c.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
