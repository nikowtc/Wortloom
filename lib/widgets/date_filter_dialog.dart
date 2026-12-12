import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:palabra/providers/app_provider.dart';
import 'package:palabra/theme/app_theme.dart';

/// Discord-style date filter dialog with single-date and range modes.
class DateFilterDialog extends StatefulWidget {
  const DateFilterDialog({super.key});

  @override
  State<DateFilterDialog> createState() => _DateFilterDialogState();
}

class _DateFilterDialogState extends State<DateFilterDialog> {
  bool _range = false;
  DateTime? _singleDate;
  DateFilterMode _singleMode = DateFilterMode.onDay;
  DateTime? _rangeStart;
  DateTime? _rangeEnd;

  @override
  Widget build(BuildContext context) {
    final provider = appProviderOf(context);
    final surface = AppTheme.cardCollapsedColor(context);
    final border = AppTheme.cardBorderCollapsedColor(context);
    final active = provider.dateFilterMode != DateFilterMode.none;

    final hasAny = _range
        ? (_rangeStart != null || _rangeEnd != null)
        : (_singleDate != null);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Container(
          width: 420,
          decoration: BoxDecoration(
            color: surface,
            border: Border.all(color: border, width: 1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                decoration: BoxDecoration(
                  color: AppTheme.activeNavColor(context),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(13)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.calendar_today, size: 20, color: Color(0xFF6366F1)),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Tarih Filtresi',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),

              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Filtre Türü',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF9CA3AF)),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _ModePill(
                            label: 'Tek Tarih',
                            selected: !_range,
                            onTap: () => setState(() => _range = false),
                          ),
                          _ModePill(
                            label: 'Tarih Aralığı',
                            selected: _range,
                            onTap: () => setState(() => _range = true),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (!_range) _buildSingleDateSection()
                      else _buildRangeSection(),
                      const SizedBox(height: 16),
                      if (active)
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () {
                              provider.clearDateFilter();
                              Navigator.of(context).pop();
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.destructiveColor(),
                              side: BorderSide(color: AppTheme.destructiveColor().withValues(alpha: 0.5), width: 1),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: const Text('Filtreyi Temizle', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          ),
                        ),
                      const SizedBox(height: 10),
                      const SizedBox(height: 18),
                    ],
                  ),
                ),
              ),

              // Sticky footer: Uygula (apply) + Kapat (close).
              SizedBox(
                width: double.infinity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: hasAny ? () => _apply(provider) : null,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Text(_range ? 'Aralığı Uygula' : 'Uygula'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: FilledButton.styleFrom(
                          backgroundColor: surface,
                          foregroundColor: AppTheme.primaryTextColor(context),
                          side: BorderSide(color: border, width: 1),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(13),
                              bottomRight: Radius.circular(13),
                            ),
                          ),
                        ),
                        child: const Text('Kapat', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSingleDateSection() {
    final now = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CalendarDatePicker(
          initialDate: _singleDate ?? now,
          firstDate: DateTime(2024),
          lastDate: now,
          onDateChanged: (d) => setState(() => _singleDate = d),
        ),
        const SizedBox(height: 12),
        const Text(
          'Bu tarih için işlem',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF9CA3AF)),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _SingleModePill(
              label: 'Bu tarih boyunca',
              mode: DateFilterMode.onDay,
              selected: _singleMode == DateFilterMode.onDay,
              onTap: () => setState(() => _singleMode = DateFilterMode.onDay),
            ),
            _SingleModePill(
              label: 'Bu tarihten önce',
              mode: DateFilterMode.before,
              selected: _singleMode == DateFilterMode.before,
              onTap: () => setState(() => _singleMode = DateFilterMode.before),
            ),
            _SingleModePill(
              label: 'Bu tarihten sonra',
              mode: DateFilterMode.after,
              selected: _singleMode == DateFilterMode.after,
              onTap: () => setState(() => _singleMode = DateFilterMode.after),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRangeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _RangeDateButton(
                label: 'Başlangıç',
                date: _rangeStart,
                onTap: () => _pickRangeDate(context, true),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _RangeDateButton(
                label: 'Bitiş',
                date: _rangeEnd,
                onTap: () => _pickRangeDate(context, false),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _pickRangeDate(BuildContext context, bool start) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (start ? _rangeStart : _rangeEnd) ?? DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      locale: const Locale('tr', 'TR'),
    );
    if (picked != null && mounted) {
      setState(() {
        if (start) {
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

class _ModePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModePill({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final surface = AppTheme.cardCollapsedColor(context);
    final border = AppTheme.cardBorderCollapsedColor(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF6366F1).withValues(alpha: 0.15) : surface,
          border: Border.all(color: selected ? const Color(0xFF6366F1) : border, width: 1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected ? const Color(0xFF6366F1) : AppTheme.primaryTextColor(context),
          ),
        ),
      ),
    );
  }
}

class _SingleModePill extends StatelessWidget {
  final String label;
  final DateFilterMode mode;
  final bool selected;
  final VoidCallback onTap;

  const _SingleModePill({
    required this.label,
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF6366F1).withValues(alpha: 0.15) : Colors.transparent,
          border: Border.all(color: selected ? const Color(0xFF6366F1) : AppTheme.cardBorderCollapsedColor(context), width: 1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: selected ? const Color(0xFF6366F1) : AppTheme.primaryTextColor(context),
          ),
        ),
      ),
    );
  }
}

class _RangeDateButton extends StatelessWidget {
  final String label;
  final DateTime? date;
  final VoidCallback onTap;

  const _RangeDateButton({required this.label, required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final text = date != null ? DateFormat('d MMM yyyy', 'tr_TR').format(date!) : label;
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTheme.primaryTextColor(context),
        side: BorderSide(color: AppTheme.cardBorderCollapsedColor(context), width: 1),
        padding: const EdgeInsets.symmetric(vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
    );
  }
}
