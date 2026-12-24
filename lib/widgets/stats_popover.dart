import 'package:flutter/material.dart';
import 'package:wortloom/l10n/app_strings.dart';
import 'package:wortloom/providers/app_provider.dart';
import 'package:wortloom/theme/app_motion.dart';
import 'package:wortloom/theme/app_theme.dart';

/// Quiet, understated total-entry counter pill shown near the top header.
///
/// Tapping opens a clean breakdown dialog/sheet showing total entries,
/// DE / EN / ES language split, category counts, and today's progress.
class EntryCounterBadge extends StatelessWidget {
  final EntryStats stats;
  final String activeLanguage;
  final bool compact;

  const EntryCounterBadge({
    super.key,
    required this.stats,
    required this.activeLanguage,
    this.compact = false,
  });

  void _openBreakdown(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= AppBreakpoints.desktop;
    if (isDesktop) {
      showWortloomDialog<void>(
        context: context,
        builder: (_) => Dialog(
          backgroundColor: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: _StatsBreakdownCard(
              stats: stats,
              activeLanguage: activeLanguage,
              isSheet: false,
            ),
          ),
        ),
      );
    } else {
      showWortloomSheet<void>(
        context: context,
        builder: (_) => Material(
          color: Colors.transparent,
          child: _StatsBreakdownCard(
            stats: stats,
            activeLanguage: activeLanguage,
            isSheet: true,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);
    final label = s.entriesCount(stats.totalAll);

    return Tooltip(
      message: s.statsTooltip,
      child: HoverInteractive(
        onTap: () => _openBreakdown(context),
        builder: (context, hovered, _) => AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.curve,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8.5 : 10,
            vertical: compact ? 3.5 : 4.5,
          ),
          decoration: BoxDecoration(
            color: hovered ? c.surfaceHover : c.surfaceSubtle,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: hovered ? c.borderStrong : c.border,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 5.5,
                height: 5.5,
                decoration: BoxDecoration(
                  color: c.accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5.5),
              Text(
                label,
                style: TextStyle(
                  fontSize: compact ? 11.5 : 12,
                  fontWeight: FontWeight.w600,
                  color: c.textSecondary,
                  letterSpacing: -0.1,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsBreakdownCard extends StatelessWidget {
  final EntryStats stats;
  final String activeLanguage;
  final bool isSheet;

  const _StatsBreakdownCard({
    required this.stats,
    required this.activeLanguage,
    required this.isSheet,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: isSheet
            ? const BorderRadius.vertical(top: Radius.circular(22))
            : BorderRadius.circular(18),
        border: Border.all(color: c.border, width: 1),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(22, isSheet ? 12 : 20, 22, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isSheet)
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: c.borderStrong,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.statsTitle,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.35,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          s.statsSubtitle,
                          style: TextStyle(fontSize: 12.5, color: c.textMuted),
                        ),
                      ],
                    ),
                  ),
                  if (!isSheet)
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close_rounded, size: 18, color: c.textMuted),
                      tooltip: s.close,
                    ),
                ],
              ),
              const SizedBox(height: 18),

              // Primary totals row
              Row(
                children: [
                  Expanded(
                    child: _MetricTile(
                      label: s.totalEntriesLabel,
                      value: '${stats.totalAll}',
                      highlight: true,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricTile(
                      label: s.totalWordsLabel,
                      value: '${stats.totalWordsAll}',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricTile(
                      label: s.today,
                      value: '+${stats.todayCount}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Language breakdown (DE / EN / ES)
              Text(
                s.languageSplitHeading,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.9,
                  color: c.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              _BreakdownRow(
                label: s.studyLanguageWithCode('de'),
                count: stats.totalDe,
                total: stats.totalAll,
                active: activeLanguage == 'de',
              ),
              const SizedBox(height: 7),
              _BreakdownRow(
                label: s.studyLanguageWithCode('en'),
                count: stats.totalEn,
                total: stats.totalAll,
                active: activeLanguage == 'en',
              ),
              const SizedBox(height: 7),
              _BreakdownRow(
                label: s.studyLanguageWithCode('es'),
                count: stats.totalEs,
                total: stats.totalAll,
                active: activeLanguage == 'es',
              ),
              const SizedBox(height: 18),

              // Active language category breakdown
              Text(
                s.activeLanguageCategoriesHeading(activeLanguage),
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.9,
                  color: c.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              _CategoryCountRow(
                label: s.categoryPlural('word'),
                count: stats.activeWords,
              ),
              _CategoryCountRow(
                label: s.categoryPlural('grammar'),
                count: stats.activeGrammar,
              ),
              _CategoryCountRow(
                label: s.categoryPlural('sentence'),
                count: stats.activeSentences,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _MetricTile({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: highlight ? c.accentSoft : c.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlight ? c.accent.withValues(alpha: 0.3) : c.border,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
              color: highlight ? c.accent : c.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: c.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final bool active;

  const _BreakdownRow({
    required this.label,
    required this.count,
    required this.total,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final ratio = total > 0 ? (count / total).clamp(0.0, 1.0) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                color: active ? c.textPrimary : c.textSecondary,
              ),
            ),
            const Spacer(),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: Container(
            height: 5,
            color: c.surfaceSubtle,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: ratio,
              child: Container(
                color: active ? c.accent : c.borderStrong,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryCountRow extends StatelessWidget {
  final String label;
  final int count;

  const _CategoryCountRow({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 13.5, color: c.textSecondary),
          ),
          const Spacer(),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
