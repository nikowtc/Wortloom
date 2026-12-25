import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wortloom/l10n/app_strings.dart';
import 'package:wortloom/models/entry_model.dart';
import 'package:wortloom/providers/app_provider.dart';
import 'package:wortloom/services/firebase_service.dart';
import 'package:wortloom/theme/app_motion.dart';
import 'package:wortloom/theme/app_theme.dart';
import 'package:wortloom/widgets/date_filter_dialog.dart';
import 'package:wortloom/widgets/entry_card.dart';
import 'package:wortloom/widgets/entry_editor_sheet.dart';
import 'package:wortloom/widgets/quick_day_stepper.dart';
import 'package:wortloom/widgets/stats_popover.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= AppBreakpoints.desktop;

  void _openEditor({EntryModel? entry}) {
    final provider = appProviderOf(context);
    final isDesktop = _isDesktop(context);

    final editor = EntryEditorSheet(
      initial: entry,
      language: entry?.language ?? provider.language,
      category: entry?.type ?? provider.activeType,
      onSave: _saveEntry,
    );

    if (isDesktop) {
      showWortloomDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (_) => editor,
      );
    } else {
      showWortloomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => editor,
      );
    }
  }

  Future<void> _saveEntry(EntryModel entry) async {
    final provider = appProviderOf(context);
    final s = AppStrings.read(context);
    final isNew = entry.id.isEmpty;
    final toSave = entry.copyWith(
      searchKey: EntryModel.buildSearchKey(entry.mainText, entry.subText),
      createdAt: isNew ? DateTime.now() : entry.createdAt,
    );

    await provider.saveEntry(toSave);

    // If user created a new entry in a different category inside the editor,
    // switch smoothly so the newly added item is immediately visible.
    if (isNew && provider.activeType != toSave.type) {
      provider.setType(toSave.type);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isNew ? s.entryAdded : s.entryUpdated),
          duration: const Duration(milliseconds: 1400),
        ),
      );
    }
  }

  Future<void> _copyText(EntryModel entry) async {
    final s = AppStrings.read(context);
    final payload = entry.subText.isNotEmpty
        ? '${entry.mainText} — ${entry.subText}'
        : entry.mainText;
    await Clipboard.setData(ClipboardData(text: payload));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.copiedToClipboard),
          duration: const Duration(milliseconds: 1200),
        ),
      );
    }
  }

  Future<void> _confirmDelete(EntryModel entry) async {
    final c = WortloomColors.of(context);
    final s = AppStrings.read(context);
    final confirmed = await showWortloomDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          s.deleteDialogTitle,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
        ),
        content: Text(
          s.deleteDialogBody(entry.mainText),
          style: TextStyle(fontSize: 14, color: c.textSecondary, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: c.destructive,
              foregroundColor: Colors.white,
            ),
            child: Text(s.delete),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await appProviderOf(context).deleteEntry(entry.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(s.entryDeleted),
              duration: const Duration(milliseconds: 1200),
            ),
          );
        }
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(s.deleteError)),
          );
        }
      }
    }
  }

  Future<void> _confirmSignOut() async {
    final c = WortloomColors.of(context);
    final s = AppStrings.read(context);
    final isGuest = appProviderOf(context).isGuest;

    final confirmed = await showWortloomDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          isGuest ? s.exitGuestDialogTitle : s.signOutDialogTitle,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
        ),
        content: Text(
          isGuest ? s.exitGuestDialogBody : s.signOutDialogBody,
          style: TextStyle(fontSize: 14, color: c.textSecondary, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: c.destructive,
              foregroundColor: Colors.white,
            ),
            child: Text(isGuest ? s.exitGuestConfirm : s.signOutConfirm),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await appProviderOf(context).signOut();
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(s.signOutError)),
          );
        }
      }
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final provider = appProviderOf(context);
    if (provider.isGuest || !provider.isAuthenticated) return;

    final s = AppStrings.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final deleted = await showWortloomDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DeleteAccountDialog(
        email: provider.userEmail ?? '',
      ),
    );

    if (deleted == true) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(s.deleteAccountSuccess),
          duration: const Duration(milliseconds: 3000),
        ),
      );
    }
  }

  void _openDateFilterDialog() {
    showWortloomDialog<void>(
      context: context,
      builder: (_) => const DateFilterDialog(),
    );
  }

  void _clearAllFilters(AppProvider provider) {
    _searchController.clear();
    provider.clearAllFilters();
  }

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final isDesktop = _isDesktop(context);

    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        // Keep text field synced if filters were cleared programmatically
        if (provider.query.isEmpty && _searchController.text.isNotEmpty) {
          _searchController.clear();
        }

        if (isDesktop) {
          return Scaffold(
            backgroundColor: c.canvas,
            body: _DesktopEditorialLayout(
              provider: provider,
              searchController: _searchController,
              onNew: () => _openEditor(),
              onPickDate: _openDateFilterDialog,
              onSignOut: _confirmSignOut,
              onDeleteAccount: _confirmDeleteAccount,
              onClearAllFilters: () => _clearAllFilters(provider),
              onCopy: _copyText,
              onEdit: (e) => _openEditor(entry: e),
              onDelete: _confirmDelete,
            ),
          );
        }

        return Scaffold(
          backgroundColor: c.canvas,
          body: _MobileErgonomicLayout(
            provider: provider,
            searchController: _searchController,
            onNew: () => _openEditor(),
            onPickDate: _openDateFilterDialog,
            onSignOut: _confirmSignOut,
            onDeleteAccount: _confirmDeleteAccount,
            onClearAllFilters: () => _clearAllFilters(provider),
            onCopy: _copyText,
            onEdit: (e) => _openEditor(entry: e),
            onDelete: _confirmDelete,
          ),
          bottomNavigationBar: _MobileBottomDock(
            provider: provider,
            onNew: () => _openEditor(),
          ),
        );
      },
    );
  }
}

/// Builds a stable transition key whenever language, category, or calendar day changes.
String _workspaceSwitchKey(AppProvider p) =>
    '${p.language}|${p.activeType}|${p.dateFilterMode.name}|'
    '${p.primaryDate?.millisecondsSinceEpoch ?? 0}|'
    '${p.secondaryDate?.millisecondsSinceEpoch ?? 0}';

// ═══════════════════════════════════════════════════════════════════════════
// DESKTOP — TIGHT SINGLE-ROW COMMAND BAR + EDITORIAL TABS + MASONRY GRID
// ═══════════════════════════════════════════════════════════════════════════

class _DesktopEditorialLayout extends StatelessWidget {
  final AppProvider provider;
  final TextEditingController searchController;
  final VoidCallback onNew;
  final VoidCallback onPickDate;
  final VoidCallback onSignOut;
  final VoidCallback onDeleteAccount;
  final VoidCallback onClearAllFilters;
  final void Function(EntryModel) onCopy;
  final void Function(EntryModel) onEdit;
  final void Function(EntryModel) onDelete;

  const _DesktopEditorialLayout({
    required this.provider,
    required this.searchController,
    required this.onNew,
    required this.onPickDate,
    required this.onSignOut,
    required this.onDeleteAccount,
    required this.onClearAllFilters,
    required this.onCopy,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);
    final stats = provider.stats;
    final entries = provider.filteredEntries;
    final hasAdvancedDate = provider.dateFilterMode != DateFilterMode.none &&
        provider.dateFilterMode != DateFilterMode.onDay;
    final switchKey = _workspaceSwitchKey(provider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Tight, optically aligned single-row desktop control strip (32px controls)
        Container(
          decoration: BoxDecoration(
            color: c.surface,
            border: Border(bottom: BorderSide(color: c.divider, width: 1)),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppBreakpoints.maxContentWidth),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 9),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Left group: Wordmark + compact count + optional Guest chip + DE|EN|ES segment
                    const _BrandWordmark(fontSize: 19),
                    const SizedBox(width: 10),
                    EntryCounterBadge(
                      stats: stats,
                      activeLanguage: provider.language,
                      compact: true,
                    ),
                    if (provider.isGuest) ...[
                      const SizedBox(width: 6),
                      _GuestPill(label: s.guestBadge),
                    ],
                    const SizedBox(width: 12),
                    Container(width: 1, height: 18, color: c.divider),
                    const SizedBox(width: 12),
                    _DesktopLanguageSwitch(
                      language: provider.language,
                      onChanged: provider.setLanguage,
                    ),

                    const SizedBox(width: 14),

                    // Right-aligned search + stepper + compact utility group + New CTA
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 250),
                          child: _SearchInput(
                            controller: searchController,
                            query: provider.query,
                            height: 32,
                            hint: s.searchHintDesktop,
                            onChanged: provider.setQuery,
                            onClear: () {
                              searchController.clear();
                              provider.setQuery('');
                            },
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),
                    const QuickDayStepper(height: 32),
                    const SizedBox(width: 6),

                    // Grouped utility controls (all 32px height)
                    _HeaderIconButton(
                      icon: Icons.calendar_today_outlined,
                      tooltip: s.dateFilterTooltip,
                      active: provider.dateFilterMode != DateFilterMode.none,
                      size: 32,
                      iconSize: 16,
                      onTap: onPickDate,
                    ),
                    const SizedBox(width: 4),
                    _UiLocaleTogglePill(
                      isTr: s.isTr,
                      tooltip: s.switchUiLanguageTooltip,
                      onTap: provider.toggleUiLocale,
                    ),
                    const SizedBox(width: 4),
                    _HeaderIconButton(
                      icon: provider.themeDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      tooltip:
                          provider.themeDark ? s.lightThemeTooltip : s.darkThemeTooltip,
                      size: 32,
                      iconSize: 16.5,
                      onTap: provider.toggleTheme,
                    ),
                    const SizedBox(width: 4),
                    _HeaderIconButton(
                      icon: Icons.logout_rounded,
                      tooltip:
                          provider.isGuest ? s.exitGuestTooltip : s.signOutTooltip,
                      size: 32,
                      iconSize: 16.5,
                      onTap: onSignOut,
                    ),
                    if (!provider.isGuest) ...[
                      const SizedBox(width: 4),
                      _DesktopAccountMenuButton(
                        email: provider.userEmail,
                        onSignOut: onSignOut,
                        onDeleteAccount: onDeleteAccount,
                      ),
                    ],

                    const SizedBox(width: 8),
                    Container(width: 1, height: 18, color: c.divider),
                    const SizedBox(width: 10),

                    _DesktopPrimaryButton(
                      label: s.newButton,
                      onTap: onNew,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        if (provider.syncErrorKind != null)
          _SyncNoticeBanner(message: s.syncErrorMessage(provider.syncErrorKind!)),
        if (provider.guestImportSkippedCount > 0)
          _SyncNoticeBanner(
            message: s.guestImportSkippedNotice(provider.guestImportSkippedCount),
          ),

        // 2. Scrollable editorial workspace: underline category tabs + compact tag strip + masonry grid
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= AppBreakpoints.wideDesktop ? 3 : 2;
              return SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 48),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppBreakpoints.maxContentWidth,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 18),

                          // Editorial underline category bar + active filter info
                          Container(
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: c.divider, width: 1),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                _EditorialUnderlineTabs(
                                  activeType: provider.activeType,
                                  stats: stats,
                                  onChanged: provider.setType,
                                ),
                                const Spacer(),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (hasAdvancedDate) ...[
                                        _DateFilterTag(provider: provider),
                                        const SizedBox(width: 10),
                                      ],
                                      if (provider.hasActiveFilters) ...[
                                        Text(
                                          s.resultsCount(entries.length),
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: c.textMuted,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        HoverInteractive(
                                          onTap: onClearAllFilters,
                                          builder: (context, hovered, _) => AnimatedContainer(
                                            duration: AppMotion.fast,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2.5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: hovered
                                                  ? c.accentSoft
                                                  : Colors.transparent,
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              s.clear,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: c.accent,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Compact tag filter strip
                          if (provider.activeTabTags.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            _TagFilterStrip(
                              tags: provider.activeTabTags,
                              activeTags: provider.activeTags,
                              onClear: provider.clearTags,
                              onToggle: provider.toggleTag,
                            ),
                          ],

                          const SizedBox(height: 16),

                          // Smooth AnimatedSwitcher on language / category / date changes
                          WortloomContentSwitcher(
                            switchKey: switchKey,
                            child: entries.isEmpty
                                ? _EditorialEmptyState(
                                    hasFilters: provider.hasActiveFilters,
                                    activeType: provider.activeType,
                                    onNew: onNew,
                                    onClearFilters: onClearAllFilters,
                                  )
                                : _DesktopBalancedGrid(
                                    entries: entries,
                                    columnCount: columns,
                                    activeTags: provider.activeTags,
                                    onTagTap: provider.toggleTag,
                                    onCopy: onCopy,
                                    onEdit: onEdit,
                                    onDelete: onDelete,
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Equal-height-per-row desktop card grid so adjacent cards align cleanly on
/// every row while staying compact without wasted vertical whitespace.
class _DesktopBalancedGrid extends StatelessWidget {
  final List<EntryModel> entries;
  final int columnCount;
  final Set<String> activeTags;
  final void Function(String tag) onTagTap;
  final void Function(EntryModel) onCopy;
  final void Function(EntryModel) onEdit;
  final void Function(EntryModel) onDelete;

  const _DesktopBalancedGrid({
    required this.entries,
    required this.columnCount,
    required this.activeTags,
    required this.onTagTap,
    required this.onCopy,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final rowCount = (entries.length / columnCount).ceil();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var row = 0; row < rowCount; row++) ...[
          if (row > 0) const SizedBox(height: 14),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var col = 0; col < columnCount; col++) ...[
                  if (col > 0) const SizedBox(width: 14),
                  Expanded(
                    child: (row * columnCount + col < entries.length)
                        ? _buildCard(row * columnCount + col)
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCard(int index) {
    final entry = entries[index];
    return StaggeredEntrance(
      key: ValueKey('anim_${entry.id}'),
      index: index,
      child: EntryCard(
        key: ValueKey(entry.id),
        entry: entry,
        isDesktop: true,
        activeTags: activeTags,
        onTagTap: onTagTap,
        onCopy: () => onCopy(entry),
        onEdit: () => onEdit(entry),
        onDelete: () => onDelete(entry),
      ),
    );
  }
}

class _EditorialUnderlineTabs extends StatelessWidget {
  final String activeType;
  final EntryStats stats;
  final ValueChanged<String> onChanged;

  const _EditorialUnderlineTabs({
    required this.activeType,
    required this.stats,
    required this.onChanged,
  });

  static const _types = ['word', 'grammar', 'sentence'];

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final type in _types) ...[
          _UnderlineTabItem(
            label: s.categoryPlural(type),
            count: stats.countForType(type),
            active: activeType == type,
            colors: c,
            onTap: () => onChanged(type),
          ),
          const SizedBox(width: 24),
        ],
      ],
    );
  }
}

class _UnderlineTabItem extends StatelessWidget {
  final String label;
  final int count;
  final bool active;
  final WortloomColors colors;
  final VoidCallback onTap;

  const _UnderlineTabItem({
    required this.label,
    required this.count,
    required this.active,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = colors;
    return HoverInteractive(
      onTap: onTap,
      builder: (context, hovered, _) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    letterSpacing: -0.2,
                    color: active
                        ? c.textPrimary
                        : (hovered ? c.textSecondary : c.textMuted),
                  ),
                ),
                const SizedBox(width: 5.5),
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: active ? c.accent : c.textMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          AnimatedContainer(
            duration: AppMotion.normal,
            curve: AppMotion.curve,
            height: 2,
            width: active ? 48 : 0,
            decoration: BoxDecoration(
              color: c.accent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tight segmented study-language pill (`DE | EN | ES`) at 32px height.
class _DesktopLanguageSwitch extends StatelessWidget {
  final String language;
  final ValueChanged<String> onChanged;

  const _DesktopLanguageSwitch({
    required this.language,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);

    return Container(
      height: 32,
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        color: c.surfaceSubtle,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: c.border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final code in EntryModel.supportedLanguages)
            _LangSegment(
              code: code.toUpperCase(),
              tooltip: s.studyLanguageName(code),
              active: language == code,
              onTap: () => onChanged(code),
            ),
        ],
      ),
    );
  }
}

class _LangSegment extends StatelessWidget {
  final String code;
  final String tooltip;
  final bool active;
  final VoidCallback onTap;

  const _LangSegment({
    required this.code,
    required this.tooltip,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    return Tooltip(
      message: tooltip,
      child: HoverInteractive(
        onTap: onTap,
        builder: (context, hovered, _) => AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.curve,
          height: 25,
          padding: const EdgeInsets.symmetric(horizontal: 9),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? c.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(6.5),
            border: Border.all(
              color: active ? c.border : Colors.transparent,
              width: 1,
            ),
          ),
          child: Text(
            code,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              letterSpacing: 0.3,
              color: active
                  ? c.textPrimary
                  : (hovered ? c.textSecondary : c.textMuted),
            ),
          ),
        ),
      ),
    );
  }
}

class _UiLocaleTogglePill extends StatelessWidget {
  final bool isTr;
  final String tooltip;
  final VoidCallback onTap;

  const _UiLocaleTogglePill({
    required this.isTr,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    return Tooltip(
      message: tooltip,
      child: HoverInteractive(
        onTap: onTap,
        builder: (context, hovered, _) => AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.curve,
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 8.5),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: hovered ? c.surfaceHover : Colors.transparent,
            borderRadius: BorderRadius.circular(8.5),
            border: Border.all(
              color: hovered ? c.borderStrong : c.border,
              width: 1,
            ),
          ),
          child: Text(
            isTr ? 'TR' : 'EN',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
              color: hovered ? c.textPrimary : c.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _DesktopPrimaryButton({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    return HoverInteractive(
      onTap: onTap,
      hoverLift: 0.75,
      builder: (context, hovered, pressed) => AnimatedContainer(
        duration: AppMotion.fast,
        curve: AppMotion.curve,
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: pressed
              ? c.accentSolidBg.withValues(alpha: 0.88)
              : (hovered ? c.accent : c.accentSolidBg),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_rounded, size: 16, color: c.accentOnSolid),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.1,
                color: c.accentOnSolid,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuestPill extends StatelessWidget {
  final String label;

  const _GuestPill({required this.label});

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: c.accentSoft,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c.accent.withValues(alpha: 0.3), width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: c.accent,
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// MOBILE — ONE-HANDED ERGONOMIC LAYOUT + BOTTOM NAVIGATION & ACTION DOCK
// (Preserved layout structure with DE/EN/ES picker, TR/EN toggle & compact pills)
// ═══════════════════════════════════════════════════════════════════════════

class _MobileErgonomicLayout extends StatelessWidget {
  final AppProvider provider;
  final TextEditingController searchController;
  final VoidCallback onNew;
  final VoidCallback onPickDate;
  final VoidCallback onSignOut;
  final VoidCallback onDeleteAccount;
  final VoidCallback onClearAllFilters;
  final void Function(EntryModel) onCopy;
  final void Function(EntryModel) onEdit;
  final void Function(EntryModel) onDelete;

  const _MobileErgonomicLayout({
    required this.provider,
    required this.searchController,
    required this.onNew,
    required this.onPickDate,
    required this.onSignOut,
    required this.onDeleteAccount,
    required this.onClearAllFilters,
    required this.onCopy,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);
    final stats = provider.stats;
    final entries = provider.filteredEntries;
    final hasAdvancedDate = provider.dateFilterMode != DateFilterMode.none &&
        provider.dateFilterMode != DateFilterMode.onDay;
    final switchKey = _workspaceSwitchKey(provider);

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Clean mobile header: brand + total counter + compact controls
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 12, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const _BrandWordmark(fontSize: 22),
                const SizedBox(width: 10),
                EntryCounterBadge(
                  stats: stats,
                  activeLanguage: provider.language,
                  compact: true,
                ),
                const Spacer(),
                // Compact DE / EN / ES study language picker (same footprint as before)
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  tooltip: s.studyLanguageName(provider.language),
                  onSelected: provider.setLanguage,
                  itemBuilder: (_) => [
                    for (final code in EntryModel.supportedLanguages)
                      PopupMenuItem<String>(
                        value: code,
                        child: Row(
                          children: [
                            Text(
                              code.toUpperCase(),
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: provider.language == code
                                    ? c.accent
                                    : c.textMuted,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                s.studyLanguageName(code),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: provider.language == code
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: c.textPrimary,
                                ),
                              ),
                            ),
                            if (provider.language == code)
                              Icon(Icons.check_rounded, size: 16, color: c.accent),
                          ],
                        ),
                      ),
                  ],
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: c.border, width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          provider.language.toUpperCase(),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 15,
                          color: c.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                _HeaderIconButton(
                  icon: provider.themeDark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                  tooltip:
                      provider.themeDark ? s.lightThemeTooltip : s.darkThemeTooltip,
                  onTap: provider.toggleTheme,
                ),
                const SizedBox(width: 2),
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  icon: Icon(Icons.more_vert_rounded, size: 20, color: c.textSecondary),
                  onSelected: (value) {
                    if (value == 'locale') provider.toggleUiLocale();
                    if (value == 'date') onPickDate();
                    if (value == 'signout') onSignOut();
                    if (value == 'delete_account') onDeleteAccount();
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'locale',
                      child: Row(
                        children: [
                          Icon(Icons.translate_rounded, size: 17, color: c.textSecondary),
                          const SizedBox(width: 10),
                          Text(
                            s.uiLanguageMenuLabel,
                            style: TextStyle(fontSize: 14, color: c.textPrimary),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'date',
                      child: Row(
                        children: [
                          Icon(Icons.calendar_today_outlined, size: 17, color: c.textSecondary),
                          const SizedBox(width: 10),
                          Text(
                            s.dateRangeMenuLabel,
                            style: TextStyle(fontSize: 14, color: c.textPrimary),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'signout',
                      child: Row(
                        children: [
                          Icon(Icons.logout_rounded, size: 17, color: c.textSecondary),
                          const SizedBox(width: 10),
                          Text(
                            provider.isGuest ? s.exitGuestConfirm : s.signOutConfirm,
                            style: TextStyle(fontSize: 14, color: c.textPrimary),
                          ),
                        ],
                      ),
                    ),
                    if (!provider.isGuest) ...[
                      const PopupMenuDivider(),
                      PopupMenuItem(
                        value: 'delete_account',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_forever_outlined,
                              size: 17,
                              color: c.destructive,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              s.deleteAccount,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: c.destructive,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          if (provider.syncErrorKind != null)
            _SyncNoticeBanner(message: s.syncErrorMessage(provider.syncErrorKind!)),
          if (provider.guestImportSkippedCount > 0)
            _SyncNoticeBanner(
              message: s.guestImportSkippedNotice(provider.guestImportSkippedCount),
            ),

          // 2. Perfectly aligned full-width search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _SearchInput(
              controller: searchController,
              query: provider.query,
              height: 42,
              hint: s.searchHintMobile,
              onChanged: provider.setQuery,
              onClear: () {
                searchController.clear();
                provider.setQuery('');
              },
            ),
          ),

          const SizedBox(height: 10),

          // 3. Compact daily date stepper + calendar + visible count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const QuickDayStepper(compact: true, height: 36),
                const SizedBox(width: 6),
                _HeaderIconButton(
                  icon: Icons.calendar_today_outlined,
                  tooltip: s.dateFilterTooltip,
                  active: provider.dateFilterMode != DateFilterMode.none,
                  size: 36,
                  onTap: onPickDate,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: hasAdvancedDate
                        ? _DateFilterTag(provider: provider)
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                s.entriesCount(entries.length),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: c.textMuted,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                              if (provider.hasActiveFilters) ...[
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: onClearAllFilters,
                                  child: Text(
                                    s.clear,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: c.accent,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),

          // 4. Compact horizontal pill tag filter strip
          if (provider.activeTabTags.isNotEmpty) ...[
            const SizedBox(height: 9),
            SizedBox(
              height: 28,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Center(
                    child: _FilterTagChip(
                      label: s.all,
                      selected: provider.activeTags.isEmpty,
                      compact: true,
                      onTap: provider.clearTags,
                    ),
                  ),
                  const SizedBox(width: 5),
                  for (final tag in provider.activeTabTags) ...[
                    Center(
                      child: _FilterTagChip(
                        label: '#$tag',
                        selected: provider.activeTags.contains(tag),
                        compact: true,
                        onTap: () => provider.toggleTag(tag),
                      ),
                    ),
                    const SizedBox(width: 5),
                  ],
                ],
              ),
            ),
          ],

          const SizedBox(height: 10),

          // 5. Spacious vertical reading feed with smooth AnimatedSwitcher
          Expanded(
            child: WortloomContentSwitcher(
              switchKey: switchKey,
              child: entries.isEmpty
                  ? SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
                      child: _EditorialEmptyState(
                        hasFilters: provider.hasActiveFilters,
                        activeType: provider.activeType,
                        onNew: onNew,
                        onClearFilters: onClearAllFilters,
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: entries.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (_, index) {
                        final entry = entries[index];
                        return StaggeredEntrance(
                          key: ValueKey('m_anim_${entry.id}'),
                          index: index,
                          child: EntryCard(
                            key: ValueKey(entry.id),
                            entry: entry,
                            isDesktop: false,
                            activeTags: provider.activeTags,
                            onTagTap: provider.toggleTag,
                            onCopy: () => onCopy(entry),
                            onEdit: () => onEdit(entry),
                            onDelete: () => onDelete(entry),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One-handed bottom dock with category switcher + integrated primary `+` CTA.
class _MobileBottomDock extends StatelessWidget {
  final AppProvider provider;
  final VoidCallback onNew;

  const _MobileBottomDock({
    required this.provider,
    required this.onNew,
  });

  static const _items = [
    (value: 'word', icon: Icons.bookmark_border_rounded),
    (value: 'grammar', icon: Icons.menu_book_outlined),
    (value: 'sentence', icon: Icons.format_quote_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);
    final stats = provider.stats;

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.divider, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
          child: Row(
            children: [
              for (final item in _items)
                Expanded(
                  child: _BottomCategoryButton(
                    icon: item.icon,
                    label: s.categoryPlural(item.value),
                    count: stats.countForType(item.value),
                    active: provider.activeType == item.value,
                    onTap: () => provider.setType(item.value),
                  ),
                ),
              const SizedBox(width: 8),
              Tooltip(
                message: s.addNewEntryTooltip,
                child: Material(
                  color: c.accentSolidBg,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: onNew,
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      width: 48,
                      height: 46,
                      child: Icon(
                        Icons.add_rounded,
                        size: 24,
                        color: c.accentOnSolid,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomCategoryButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final bool active;
  final VoidCallback onTap;

  const _BottomCategoryButton({
    required this.icon,
    required this.label,
    required this.count,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.curve,
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
          decoration: BoxDecoration(
            color: active ? c.accentSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: 18,
                    color: active ? c.accent : c.textMuted,
                  ),
                  if (count > 0) ...[
                    const SizedBox(width: 4),
                    Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: active ? c.accent : c.textMuted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? c.accent : c.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// SHARED EDITORIAL PRIMITIVES
// ═══════════════════════════════════════════════════════════════════════════

class _BrandWordmark extends StatelessWidget {
  final double fontSize;

  const _BrandWordmark({required this.fontSize});

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          'Wortloom',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.7,
            color: c.textPrimary,
          ),
        ),
        const SizedBox(width: 2),
        Container(
          width: 5.5,
          height: 5.5,
          decoration: BoxDecoration(
            color: c.accent,
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }
}

class _SearchInput extends StatelessWidget {
  final TextEditingController controller;
  final String query;
  final double height;
  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchInput({
    required this.controller,
    required this.query,
    required this.height,
    required this.hint,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);
    final compact = height <= 34;

    return SizedBox(
      height: height,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textAlignVertical: TextAlignVertical.center,
        textInputAction: TextInputAction.search,
        style: TextStyle(fontSize: compact ? 12.5 : 13.5, color: c.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(fontSize: compact ? 12.5 : 13.5, color: c.textMuted),
          filled: true,
          fillColor: c.inputFill,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: compact ? 16 : 18,
            color: c.textMuted,
          ),
          prefixIconConstraints: BoxConstraints(
            minWidth: compact ? 30 : height,
            minHeight: height,
          ),
          suffixIcon: query.isNotEmpty
              ? IconButton(
                  onPressed: onClear,
                  icon: Icon(Icons.close_rounded, size: 15, color: c.textMuted),
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(
                    minWidth: height - 4,
                    minHeight: height - 4,
                  ),
                  tooltip: s.clearSearchTooltip,
                )
              : null,
          suffixIconConstraints: BoxConstraints(
            minWidth: height - 4,
            minHeight: height - 4,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(compact ? 9 : 11),
            borderSide: BorderSide(color: c.border, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(compact ? 9 : 11),
            borderSide: BorderSide(color: c.accent, width: 1.4),
          ),
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool active;
  final double size;
  final double iconSize;

  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.active = false,
    this.size = 36,
    this.iconSize = 18,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    return Tooltip(
      message: tooltip,
      child: HoverInteractive(
        onTap: onTap,
        builder: (context, hovered, _) => AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.curve,
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active
                ? c.accentSoft
                : (hovered ? c.surfaceHover : Colors.transparent),
            borderRadius: BorderRadius.circular(size <= 34 ? 8.5 : 10),
            border: Border.all(
              color: active
                  ? c.accent.withValues(alpha: 0.35)
                  : (hovered ? c.border : Colors.transparent),
              width: 1,
            ),
          ),
          child: Icon(
            icon,
            size: iconSize,
            color: active
                ? c.accent
                : (hovered ? c.textPrimary : c.textSecondary),
          ),
        ),
      ),
    );
  }
}

/// Scroll behavior enabling touch, trackpad, and mouse drag for horizontal strips.
class _HorizontalDragScrollBehavior extends MaterialScrollBehavior {
  const _HorizontalDragScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.unknown,
      };
}

/// Single-row horizontally scrollable compact tag filter strip with mouse-wheel
/// and click-drag support on desktop.
class _TagFilterStrip extends StatefulWidget {
  final List<String> tags;
  final Set<String> activeTags;
  final VoidCallback onClear;
  final ValueChanged<String> onToggle;

  const _TagFilterStrip({
    required this.tags,
    required this.activeTags,
    required this.onClear,
    required this.onToggle,
  });

  @override
  State<_TagFilterStrip> createState() => _TagFilterStripState();
}

class _TagFilterStripState extends State<_TagFilterStrip> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || !_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.maxScrollExtent <= 0) return;

    final delta = event.scrollDelta.dx != 0
        ? event.scrollDelta.dx
        : event.scrollDelta.dy;
    final target = (_scrollController.offset + delta).clamp(
      0.0,
      position.maxScrollExtent,
    );
    if (target != _scrollController.offset) {
      _scrollController.jumpTo(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final totalCount = widget.tags.length + 1;

    return SizedBox(
      height: 34,
      child: Listener(
        onPointerSignal: _handlePointerSignal,
        child: ScrollConfiguration(
          behavior: const _HorizontalDragScrollBehavior(),
          child: ListView.separated(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            physics: const ClampingScrollPhysics(),
            itemCount: totalCount,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (_, index) {
              if (index == 0) {
                return Center(
                  child: _FilterTagChip(
                    label: s.all,
                    selected: widget.activeTags.isEmpty,
                    onTap: widget.onClear,
                  ),
                );
              }
              final tag = widget.tags[index - 1];
              return Center(
                child: _FilterTagChip(
                  label: '#$tag',
                  selected: widget.activeTags.contains(tag),
                  onTap: () => widget.onToggle(tag),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Sleek, intrinsic-width single-line pill chip for tag filtering.
///
/// Intentionally avoids `alignment` on [AnimatedContainer] so the chip never
/// expands to `double.infinity` and always hugs only its own text width.
class _FilterTagChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  const _FilterTagChip({
    required this.label,
    required this.selected,
    this.compact = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    return HoverInteractive(
      onTap: onTap,
      builder: (context, hovered, _) => AnimatedContainer(
        duration: AppMotion.fast,
        curve: AppMotion.curve,
        padding: compact
            ? const EdgeInsets.symmetric(horizontal: 9, vertical: 3)
            : const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: selected
              ? c.accentSoft
              : (hovered ? c.surfaceHover : c.surface),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? c.accent.withValues(alpha: 0.4)
                : (hovered ? c.borderStrong : c.border),
            width: 0.9,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: compact ? 11.5 : 12,
                height: 1.2,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? c.accent : c.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact desktop account menu button exposing the signed-in email and
/// destructive "Delete Account" action without disturbing the top command bar.
class _DesktopAccountMenuButton extends StatelessWidget {
  final String? email;
  final VoidCallback onSignOut;
  final VoidCallback onDeleteAccount;

  const _DesktopAccountMenuButton({
    required this.email,
    required this.onSignOut,
    required this.onDeleteAccount,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);

    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      tooltip: email?.isNotEmpty == true ? email! : s.accountMenuTooltip,
      offset: const Offset(0, 38),
      onSelected: (value) {
        if (value == 'signout') onSignOut();
        if (value == 'delete_account') onDeleteAccount();
      },
      itemBuilder: (_) => [
        if (email != null && email!.isNotEmpty) ...[
          PopupMenuItem<String>(
            enabled: false,
            height: 34,
            child: Row(
              children: [
                Icon(Icons.alternate_email_rounded, size: 14, color: c.textMuted),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    email!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const PopupMenuDivider(),
        ],
        PopupMenuItem<String>(
          value: 'signout',
          child: Row(
            children: [
              Icon(Icons.logout_rounded, size: 16, color: c.textSecondary),
              const SizedBox(width: 10),
              Text(
                s.signOutConfirm,
                style: TextStyle(fontSize: 13.5, color: c.textPrimary),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'delete_account',
          child: Row(
            children: [
              Icon(Icons.delete_forever_outlined, size: 16, color: c.destructive),
              const SizedBox(width: 10),
              Text(
                s.deleteAccount,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: c.destructive,
                ),
              ),
            ],
          ),
        ),
      ],
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: HoverInteractive(
          builder: (context, hovered, _) => AnimatedContainer(
            duration: AppMotion.fast,
            curve: AppMotion.curve,
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: hovered ? c.surfaceHover : Colors.transparent,
              borderRadius: BorderRadius.circular(8.5),
              border: Border.all(
                color: hovered ? c.border : Colors.transparent,
                width: 1,
              ),
            ),
            child: Icon(
              Icons.manage_accounts_outlined,
              size: 17,
              color: hovered ? c.textPrimary : c.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Two-step confirmation dialog for permanent account & data deletion.
class _DeleteAccountDialog extends StatefulWidget {
  final String email;

  const _DeleteAccountDialog({required this.email});

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  int _step = 0; // 0: initial warning, 1: final explicit confirmation
  bool _confirmedCheck = false;
  bool _deleting = false;
  String? _error;
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  bool get _canDelete =>
      !_deleting && _confirmedCheck && _passwordController.text.isNotEmpty;

  Future<void> _executeDelete() async {
    if (!_canDelete) return;
    setState(() {
      _deleting = true;
      _error = null;
    });

    try {
      await appProviderOf(context).deleteAccount(_passwordController.text);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        final s = AppStrings.read(context);
        setState(() {
          _error = FirebaseService.formatAuthError(e, s);
          _deleting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);

    return AlertDialog(
      scrollable: true,
      title: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 21,
            color: c.destructive,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              _step == 0 ? s.deleteAccountStep1Title : s.deleteAccountStep2Title,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                color: c.textPrimary,
              ),
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_step == 0)
              Text(
                s.deleteAccountStep1Body(widget.email),
                style: TextStyle(
                  fontSize: 13.5,
                  color: c.textSecondary,
                  height: 1.55,
                ),
              )
            else ...[
              Text(
                s.deleteAccountStep2Body,
                style: TextStyle(
                  fontSize: 13.5,
                  color: c.textSecondary,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _passwordController,
                enabled: !_deleting,
                obscureText: true,
                autocorrect: false,
                enableSuggestions: false,
                autofillHints: const [AutofillHints.password],
                onChanged: (_) => setState(() => _error = null),
                onSubmitted: (_) => _executeDelete(),
                decoration: InputDecoration(
                  labelText: s.deleteAccountPasswordLabel,
                ),
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: _deleting
                    ? null
                    : () => setState(() {
                          _confirmedCheck = !_confirmedCheck;
                          _error = null;
                        }),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: c.surfaceSubtle,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _confirmedCheck
                          ? c.destructive.withValues(alpha: 0.45)
                          : c.border,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: Checkbox(
                          value: _confirmedCheck,
                          activeColor: c.destructive,
                          onChanged: _deleting
                              ? null
                              : (val) => setState(() {
                                    _confirmedCheck = val ?? false;
                                    _error = null;
                                  }),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          s.deleteAccountCheckboxLabel,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: c.textPrimary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: c.destructiveSoft,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: c.destructive.withValues(alpha: 0.35),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: c.destructive,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
      actions: _step == 0
          ? [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(s.cancel),
              ),
              FilledButton(
                onPressed: () => setState(() => _step = 1),
                style: FilledButton.styleFrom(
                  backgroundColor: c.destructive,
                  foregroundColor: Colors.white,
                ),
                child: Text(s.continueAction),
              ),
            ]
          : [
              TextButton(
                onPressed: _deleting
                    ? null
                    : () => setState(() {
                          _step = 0;
                          _confirmedCheck = false;
                          _passwordController.clear();
                          _error = null;
                        }),
                child: Text(s.backAction),
              ),
              FilledButton(
                onPressed: _canDelete ? _executeDelete : null,
                style: FilledButton.styleFrom(
                  backgroundColor: c.destructive,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: c.destructive.withValues(alpha: 0.35),
                  disabledForegroundColor: Colors.white.withValues(alpha: 0.8),
                ),
                child: _deleting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(s.deleteAccountConfirmButton),
              ),
            ],
    );
  }
}

class _DateFilterTag extends StatelessWidget {
  final AppProvider provider;

  const _DateFilterTag({required this.provider});

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _label(AppStrings s) {
    final mode = provider.dateFilterMode;
    final p = provider.primaryDate;
    final sec = provider.secondaryDate;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    String fmt(DateTime d) {
      if (_isSameDay(d, today)) return s.today;
      if (_isSameDay(d, today.subtract(const Duration(days: 1)))) return s.yesterday;
      return s.formatShortDate(d);
    }

    switch (mode) {
      case DateFilterMode.onDay:
        return p != null ? fmt(p) : '';
      case DateFilterMode.before:
        return p != null ? s.dateOnOrBefore(fmt(p)) : '';
      case DateFilterMode.after:
        return p != null ? s.dateOnOrAfter(fmt(p)) : '';
      case DateFilterMode.range:
        final start = (p != null && sec != null && p.isBefore(sec)) ? p : (sec ?? p);
        final end = (p != null && sec != null && p.isBefore(sec)) ? sec : (p ?? sec);
        return '${start != null ? fmt(start) : ''} – ${end != null ? fmt(end) : ''}';
      case DateFilterMode.none:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);
    final label = _label(s);
    if (label.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.only(left: 9, right: 6, top: 3, bottom: 3),
      decoration: BoxDecoration(
        color: c.accentSoft,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c.accent.withValues(alpha: 0.35), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: c.accent,
              ),
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: provider.clearDateFilter,
            child: Icon(Icons.close_rounded, size: 13.5, color: c.accent),
          ),
        ],
      ),
    );
  }
}

class _SyncNoticeBanner extends StatelessWidget {
  final String message;

  const _SyncNoticeBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: c.destructiveSoft,
        border: Border(bottom: BorderSide(color: c.destructive.withValues(alpha: 0.25))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_off_rounded, size: 15, color: c.destructive),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: c.destructive,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditorialEmptyState extends StatelessWidget {
  final bool hasFilters;
  final String activeType;
  final VoidCallback onNew;
  final VoidCallback onClearFilters;

  const _EditorialEmptyState({
    required this.hasFilters,
    required this.activeType,
    required this.onNew,
    required this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 64),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.border, width: 1),
                ),
                child: Icon(
                  hasFilters ? Icons.search_off_rounded : Icons.edit_note_rounded,
                  size: 22,
                  color: c.textMuted,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                hasFilters
                    ? s.noMatchingEntriesTitle
                    : s.emptyCategoryTitle(activeType),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.25,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                hasFilters
                    ? s.noMatchingEntriesBody
                    : s.emptyCategoryBody(activeType),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  color: c.textMuted,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 18),
              if (hasFilters)
                OutlinedButton(
                  onPressed: onClearFilters,
                  child: Text(s.clearFilters),
                )
              else
                FilledButton.icon(
                  onPressed: onNew,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(s.addFirstEntry),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
