import 'package:flutter/material.dart';
import 'package:wortloom/l10n/app_strings.dart';
import 'package:wortloom/models/language_model.dart';
import 'package:wortloom/providers/app_provider.dart';
import 'package:wortloom/theme/app_motion.dart';
import 'package:wortloom/theme/app_theme.dart';

/// Opens the notebook statistics breakdown dialog (desktop) or sheet (mobile).
void showStatsBreakdown(
  BuildContext context, {
  required EntryStats stats,
  required List<StudyLanguage> languages,
  required String activeLanguage,
}) {
  final isDesktop = MediaQuery.of(context).size.width >= AppBreakpoints.desktop;
  if (isDesktop) {
    showWortloomDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 396),
          child: _StatsBreakdownCard(
            stats: stats,
            languages: languages,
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
          languages: languages,
          activeLanguage: activeLanguage,
          isSheet: true,
        ),
      ),
    );
  }
}

/// Single, quiet inline summary pill designed to sit cleanly alongside
/// the category tabs (desktop) or date controls (mobile).
///
/// Replaces redundant dual counters so the workspace stays calm and uncluttered.
/// Tapping opens the full notebook breakdown.
class StatsSummaryPill extends StatelessWidget {
  final EntryStats stats;
  final List<StudyLanguage> languages;
  final String activeLanguage;
  final bool compact;

  const StatsSummaryPill({
    super.key,
    required this.stats,
    required this.languages,
    required this.activeLanguage,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);
    final hasToday = stats.todayCount > 0;
    final micro = AppMotion.microOf(context);

    return HoverInteractive(
      onTap: () => showStatsBreakdown(
        context,
        stats: stats,
        languages: languages,
        activeLanguage: activeLanguage,
      ),
      builder: (context, hovered, _) => AnimatedContainer(
        duration: micro,
        curve: AppMotion.curve,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 9 : 10.5,
          vertical: compact ? 4.5 : 5,
        ),
        decoration: BoxDecoration(
          color: hovered ? c.surfaceHover : c.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: hovered ? c.accentBorder : c.border,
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
                color: hasToday ? c.accent : c.textMuted.withValues(alpha: 0.6),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            if (!compact) ...[
              Text(
                hasToday
                    ? s.todayAddedBadge(stats.todayCount)
                    : s.todayEmptyBadge,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: hasToday ? c.accentText : c.textMuted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  '·',
                  style: TextStyle(fontSize: 11.5, color: c.textMuted),
                ),
              ),
            ],
            Text(
              compact
                  ? s.entriesCount(stats.totalAll)
                  : s.totalSummaryLabel(stats.totalAll),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: c.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 15,
              color: hovered ? c.accentText : c.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsBreakdownCard extends StatelessWidget {
  final EntryStats stats;
  final List<StudyLanguage> languages;
  final String activeLanguage;
  final bool isSheet;

  const _StatsBreakdownCard({
    required this.stats,
    required this.languages,
    required this.activeLanguage,
    required this.isSheet,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);

    StudyLanguage? activeObj;
    for (final l in languages) {
      if (l.code == activeLanguage) {
        activeObj = l;
        break;
      }
    }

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
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, isSheet ? 12 : 22, 24, 24),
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
              const SizedBox(height: 16),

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
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricTile(
                      label: s.totalWordsLabel,
                      value: '${stats.totalWordsAll}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricTile(
                      label: s.today,
                      value: '+${stats.todayCount}',
                    ),
                  ),
                ],
              ),

              if (languages.isNotEmpty) ...[
                const SizedBox(height: 20),

                // Dynamic language breakdown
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
                for (var i = 0; i < languages.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  _BreakdownRow(
                    label: s.studyLanguageWithCode(
                      languages[i].code,
                      displayName: languages[i].name,
                      shortCode: languages[i].shortCode,
                    ),
                    count: stats.countForLanguage(languages[i].code),
                    total: stats.totalAll,
                    active: activeLanguage == languages[i].code,
                  ),
                ],
              ],

              if (activeLanguage.isNotEmpty) ...[
                const SizedBox(height: 20),

                // Active language category breakdown
                Text(
                  s.activeLanguageCategoriesHeading(
                    activeLanguage,
                    displayName: activeObj?.name,
                  ),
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
          color: highlight ? c.accentBorder : c.border,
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
              color: highlight ? c.accentText : c.textPrimary,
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
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  color: active ? c.textPrimary : c.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 8),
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
            child: AnimatedFractionallySizedBox(
              duration: AppMotion.standardOf(context),
              curve: AppMotion.curve,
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
