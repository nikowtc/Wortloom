import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:palabra/models/entry_model.dart';
import 'package:palabra/providers/app_provider.dart';
import 'package:palabra/theme/app_theme.dart';
import 'package:palabra/widgets/date_filter_dialog.dart';
import 'package:palabra/widgets/entry_card.dart';
import 'package:palabra/widgets/entry_editor_sheet.dart';
import 'package:palabra/widgets/quick_day_stepper.dart';
import 'package:palabra/widgets/animations/animated_pill_tabs.dart';
import 'package:palabra/widgets/animations/smooth_tab_switcher.dart';
import 'package:palabra/widgets/animations/staggered_list_item.dart';
import 'package:provider/provider.dart';

const _kDesktopBreakpoint = 720.0;
const _kSidebarWidth = 230.0;
const _kMaxContentWidth = 680.0;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  bool _mobileSearchExpanded = false;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('tr_TR', null);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _isDesktop => MediaQuery.of(context).size.width >= _kDesktopBreakpoint;

  void _openEditor({EntryModel? entry}) {
    final provider = appProviderOf(context);
    if (_isDesktop) {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (_) => EntryEditorSheet(
          initial: entry,
          language: provider.language,
          category: entry?.type ?? provider.activeType,
          onSave: (e) => _saveEntry(e),
        ),
      );
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => EntryEditorSheet(
          initial: entry,
          language: provider.language,
          category: entry?.type ?? provider.activeType,
          onSave: (e) => _saveEntry(e),
        ),
      );
    }
  }

  Future<void> _saveEntry(EntryModel entry) async {
    final provider = appProviderOf(context);
    final now = DateTime.now();
    final toSave = entry.copyWith(
      searchKey: EntryModel.buildSearchKey(entry.mainText, entry.subText),
      createdAt: entry.id.isEmpty ? now : entry.createdAt,
    );
    await provider.saveEntry(toSave);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kaydedildi'), duration: Duration(seconds: 1)),
      );
    }
  }

  Future<void> _copyText(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kopyalandı'), duration: Duration(seconds: 1)),
      );
    }
  }

  Future<void> _confirmDelete(EntryModel entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.cardCollapsedColor(context),
        title: const Text('Silmek istediğinize emin misin?'),
        content: Text('"${entry.mainText}" kalıcı olarak silinecek.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.destructiveColor(),
              foregroundColor: Colors.white,
            ),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await appProviderOf(context).deleteEntry(entry.id);
    }
  }

  void _openDateFilterDialog() {
    showDialog(context: context, builder: (_) => const DateFilterDialog());
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          backgroundColor: AppTheme.canvasColor(context),
          body: _isDesktop ? _buildDesktopLayout(provider) : _buildMobileLayout(provider),
          floatingActionButton: _isDesktop
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => _openEditor(entry: null),
                  icon: const Icon(Icons.add, size: 20),
                  label: const Text('Yeni'),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
        );
      },
    );
  }

  // DESKTOP â€” Two-pane layout
  // â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•

  Widget _buildDesktopLayout(AppProvider provider) {
    return Row(
      children: [
        SizedBox(width: _kSidebarWidth, child: _DesktopSidebar(provider: provider)),
        Container(width: 1, color: AppTheme.dividerColor(context)),
        Expanded(
          child: _DesktopMainWorkspace(
            provider: provider,
            searchController: _searchController,
            onNew: () => _openEditor(entry: null),
            onPickDate: _openDateFilterDialog,
            onCopy: (s) => _copyText(s),
            onEdit: (e) => _openEditor(entry: e),
            onDelete: (e) => _confirmDelete(e),
          ),
        ),
      ],
    );
  }

  // â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
  // MOBILE LAYOUT
  // â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•

  Widget _buildMobileLayout(AppProvider provider) {
    return Column(
      children: [
        if (!_mobileSearchExpanded)
          _MobileTopBar(
            provider: provider,
            onSearchToggle: () => setState(() => _mobileSearchExpanded = !_mobileSearchExpanded),
            onPickDate: _openDateFilterDialog,
          ),
        if (_mobileSearchExpanded)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              onChanged: (v) => provider.setQuery(v),
              onSubmitted: (_) => setState(() => _mobileSearchExpanded = false),
              decoration: InputDecoration(
                hintText: 'Ara...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () {
                    _searchController.clear();
                    provider.setQuery('');
                    setState(() => _mobileSearchExpanded = false);
                  },
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                ),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        const SizedBox(height: 10),
        AnimatedPillTabs(
          labels: const ['Kelimeler', 'Gramer', 'Cümleler'],
          values: const ['word', 'grammar', 'sentence'],
          activeValue: provider.activeType,
          onValueChanged: (value) {
            provider.setType(value);
            provider.clearTags();
          },
        ),
        const SizedBox(height: 10),
        if (provider.activeTabTags.isNotEmpty)
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _MobileFilterChip(
                  label: 'Tümü',
                  selected: provider.activeTags.isEmpty,
                  onSelected: (_) => provider.clearTags(),
                ),
                const SizedBox(width: 6),
                for (final tag in provider.activeTabTags)
                  _MobileFilterChip(
                    label: '#$tag',
                    selected: provider.activeTags.contains(tag),
                    onSelected: (_) => provider.toggleTag(tag),
                  ),
                const SizedBox(width: 10),
                const QuickDayStepper(),
              ],
            ),
          ),
        const SizedBox(height: 6),
        if (provider.dateFilterMode != DateFilterMode.none)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: _buildDateChip(provider),
            ),
          ),
        Expanded(
          child: SmoothTabSwitcher(
            child: _EntryFeed(
              key: ValueKey('${provider.activeType}_${provider.activeTags.join(',')}'),
              provider: provider,
              onCopy: _copyText,
              onEdit: (e) => _openEditor(entry: e),
              onDelete: _confirmDelete,
            ),
          ),
        ),
      ],
    );
  }
}

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String _dateChipLabel(AppProvider provider) {
  final mode = provider.dateFilterMode;
  final p = provider.primaryDate;
  final s = provider.secondaryDate;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  String label(DateTime d) {
    if (_isSameDay(d, today)) return 'Bugün';
    if (_isSameDay(d, today.subtract(const Duration(days: 1)))) return 'Dün';
    return DateFormat('d MMM', 'tr_TR').format(d);
  }

  switch (mode) {
    case DateFilterMode.onDay:
      return p != null ? label(p) : 'Tümü';
    case DateFilterMode.before:
      return p != null ? '${label(p)} ve öncesi' : 'Tümü';
    case DateFilterMode.after:
      return p != null ? '${label(p)} ve sonrası' : 'Tümü';
    case DateFilterMode.range: {
      final start = (p != null && s != null && p.isBefore(s)) ? p : (s ?? p);
      final end = (p != null && s != null && p.isBefore(s)) ? s : (p ?? s);
      return '${start != null ? label(start) : ''} â€“ ${end != null ? label(end) : ''}';
    }
    case DateFilterMode.none:
      return 'Tümü';
  }
}

/// Dismissible chip shown when an advanced date filter is active.
Widget _buildDateChip(AppProvider provider) {
  if (provider.dateFilterMode == DateFilterMode.none) {
    return const SizedBox.shrink();
  }
  return Chip(
    avatar: const Icon(Icons.calendar_today, size: 16),
    label: Text(_dateChipLabel(provider)),
    deleteIcon: const Icon(Icons.close, size: 18),
    onDeleted: () => provider.clearDateFilter(),
    visualDensity: VisualDensity.compact,
  );
}

// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
// DESKTOP SIDEBAR
// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•

class _DesktopSidebar extends StatelessWidget {
  final AppProvider provider;

  const _DesktopSidebar({required this.provider});

  static const List<_SidebarItem> _navItems = [
    _SidebarItem('word', Icons.label_outlined, 'Kelimeler'),
    _SidebarItem('grammar', Icons.description_outlined, 'Gramer'),
    _SidebarItem('sentence', Icons.format_quote_outlined, 'Cümleler'),
  ];

  int _entryCount(AppProvider p, String type) {
    return p.allEntries.where((e) => e.language == p.language && e.type == type).length;
  }

  @override
  Widget build(BuildContext context) {
    final primary = AppTheme.primaryTextColor(context);
    final muted = AppTheme.mutedTextColor(context);
    final activeNav = AppTheme.activeNavColor(context);
    final activeNavText = AppTheme.activeNavTextColor(context);
    final activeNavBadge = AppTheme.activeNavBadgeColor(context);

    return Container(
      color: AppTheme.sidebarColor(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Palabra',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.5),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.calendar_today, size: 18),
                      onPressed: () => showDialog(
                        context: context,
                        builder: (_) => const DateFilterDialog(),
                      ),
                      constraints: const BoxConstraints(),
                      padding: EdgeInsets.zero,
                      tooltip: 'Takvim',
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      icon: Icon(provider.themeDark ? Icons.wb_sunny : Icons.wb_cloudy),
                      onPressed: provider.toggleTheme,
                      constraints: const BoxConstraints(),
                      padding: EdgeInsets.zero,
                      tooltip: provider.themeDark ? 'Aydınlık Mod' : 'Karanlık Mod',
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _LanguagePill(
                  value: provider.language,
                  onChanged: provider.setLanguage,
                  primary: primary,
                  activeNav: activeNav,
                  activeNavText: activeNavText,
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            height: 1,
            color: AppTheme.dividerColor(context),
          ),
          const SizedBox(height: 14),

          ..._navItems.map((item) {
            final isActive = provider.activeType == item.value;
            final count = _entryCount(provider, item.value);
            return _SidebarNavItem(
              icon: item.icon,
              label: item.label,
              isActive: isActive,
              count: count,
              primary: primary,
              muted: muted,
              activeNav: activeNav,
              activeNavText: activeNavText,
              activeNavBadge: activeNavBadge,
              onTap: () => provider.setType(item.value),
            );
          }),

          const Spacer(),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Text(
              'ETİKETLER',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
                color: muted,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              children: [
                _SidebarTagChip(
                  label: 'Tümü',
                  selected: provider.activeTags.isEmpty,
                  onTap: () => provider.clearTags(),
                  primary: primary,
                  muted: muted,
                  activeNav: activeNav,
                  activeNavText: activeNavText,
                ),
                const SizedBox(height: 6),
                for (final tag in provider.activeTabTags)
                  _SidebarTagChip(
                    label: '#$tag',
                    selected: provider.activeTags.contains(tag),
                    onTap: () => provider.toggleTag(tag),
                    primary: primary,
                    muted: muted,
                    activeNav: activeNav,
                    activeNavText: activeNavText,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _SidebarItem {
  final String value;
  final IconData icon;
  final String label;

  const _SidebarItem(this.value, this.icon, this.label);
}

class _SidebarNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final int count;
  final Color primary;
  final Color muted;
  final Color activeNav;
  final Color activeNavText;
  final Color activeNavBadge;
  final VoidCallback onTap;

  const _SidebarNavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.count,
    required this.primary,
    required this.muted,
    required this.activeNav,
    required this.activeNavText,
    required this.activeNavBadge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          color: isActive ? activeNav : Colors.transparent,
          child: Row(
            children: [
              Icon(icon, size: 17, color: isActive ? activeNavText : muted),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: isActive ? activeNavText : primary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: (isActive ? activeNavBadge : muted).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isActive ? activeNavBadge : muted,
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

class _SidebarTagChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color primary;
  final Color muted;
  final Color activeNav;
  final Color activeNavText;

  const _SidebarTagChip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.primary,
    required this.muted,
    required this.activeNav,
    required this.activeNavText,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          color: selected ? activeNav : Colors.transparent,
          child: Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: selected ? activeNavText : muted,
                ),
              ),
              const Spacer(),
              if (selected)
                const Icon(Icons.check, size: 14, color: Color(0xFF3B82F6)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-width sleek pill language toggle (Almanca | İngilizce) with
/// AnimatedAlign indicator (200ms).
class _LanguagePill extends StatefulWidget {
  final String value; // 'de' | 'en'
  final ValueChanged<String> onChanged;
  final Color primary;
  final Color activeNav;
  final Color activeNavText;

  const _LanguagePill({
    required this.value,
    required this.onChanged,
    required this.primary,
    required this.activeNav,
    required this.activeNavText,
  });

  @override
  State<_LanguagePill> createState() => _LanguagePillState();
}

class _LanguagePillState extends State<_LanguagePill> {
  late Alignment _alignment;

  @override
  void initState() {
    super.initState();
    _alignment = widget.value == 'de' ? Alignment.centerLeft : Alignment.centerRight;
  }

  @override
  void didUpdateWidget(_LanguagePill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      setState(() {
        _alignment = widget.value == 'de' ? Alignment.centerLeft : Alignment.centerRight;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        widget.onChanged(widget.value == 'de' ? 'en' : 'de');
      },
      child: AnimatedAlign(
        alignment: _alignment,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: Container(
          width: double.infinity,
          height: 32,
          decoration: BoxDecoration(
            color: widget.activeNav,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PillSide(label: 'Almanca', selected: widget.value == 'de', primary: widget.primary, activeNavText: widget.activeNavText),
              const SizedBox(width: 6),
              _PillSide(label: 'İngilizce', selected: widget.value == 'en', primary: widget.primary, activeNavText: widget.activeNavText),
            ],
          ),
        ),
      ),
    );
  }
}

class _PillSide extends StatelessWidget {
  final String label;
  final bool selected;
  final Color primary;
  final Color activeNavText;

  const _PillSide({
    required this.label,
    required this.selected,
    required this.primary,
    required this.activeNavText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? Colors.transparent : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: selected ? activeNavText : primary,
        ),
      ),
    );
  }
}

// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
// DESKTOP MAIN WORKSPACE
// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•

class _DesktopMainWorkspace extends StatelessWidget {
  final AppProvider provider;
  final TextEditingController searchController;
  final VoidCallback onNew;
  final VoidCallback onPickDate;
  final void Function(String) onCopy;
  final void Function(EntryModel?) onEdit;
  final void Function(EntryModel) onDelete;

  const _DesktopMainWorkspace({
    required this.provider,
    required this.searchController,
    required this.onNew,
    required this.onPickDate,
    required this.onCopy,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _kMaxContentWidth),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 24, left: 24, right: 24, bottom: 16),
              child: Row(
                children: [
                  Expanded(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 340),
                      child: TextField(
                        controller: searchController,
                        onChanged: (v) => provider.setQuery(v),
                        decoration: InputDecoration(
                          hintText: 'Ara...',
                          prefixIcon: const Icon(Icons.search, size: 18),
                          suffixIcon: searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    searchController.clear();
                                    provider.setQuery('');
                                  },
                                  constraints: const BoxConstraints(),
                                  padding: EdgeInsets.zero,
                                )
                              : null,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        textInputAction: TextInputAction.search,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (provider.dateFilterMode != DateFilterMode.none) ...[
                    _buildDateChip(provider),
                    const SizedBox(width: 8),
                  ],
                  const QuickDayStepper(),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Yeni'),
                    onPressed: onNew,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _EntryFeed(
                provider: provider,
                onCopy: onCopy,
                onEdit: onEdit,
                onDelete: onDelete,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
// MOBILE TOP BAR
// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•

class _MobileTopBar extends StatelessWidget {
  final AppProvider provider;
  final VoidCallback onSearchToggle;
  final VoidCallback onPickDate;

  const _MobileTopBar({
    required this.provider,
    required this.onSearchToggle,
    required this.onPickDate,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('Palabra', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.5)),
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          tooltip: 'Ara',
          onPressed: onSearchToggle,
        ),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: () => provider.setLanguage(provider.language == 'de' ? 'en' : 'de'),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.cardCollapsedColor(context),
              border: Border.all(color: AppTheme.cardBorderCollapsedColor(context), width: 1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  provider.language == 'de' ? 'DE' : 'EN',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 6),
        IconButton(
          icon: const Icon(Icons.calendar_today),
          tooltip: provider.dateFilterMode != DateFilterMode.none
              ? 'Tarih Filtresini Temizle'
              : 'Tarih Seç',
          onPressed: onPickDate,
        ),
        const SizedBox(width: 6),
        IconButton(
          icon: Icon(provider.themeDark ? Icons.wb_sunny : Icons.wb_cloudy),
          onPressed: provider.toggleTheme,
          tooltip: provider.themeDark ? 'Aydınlık Mod' : 'Karanlık Mod',
        ),
      ],
    );
  }
}

// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
// ENTRY FEED (shared)
// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•

class _EntryFeed extends StatelessWidget {
  final AppProvider provider;
  final void Function(String) onCopy;
  final void Function(EntryModel?) onEdit;
  final void Function(EntryModel) onDelete;

  const _EntryFeed({
    super.key,
    required this.provider,
    required this.onCopy,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final entries = provider.filteredEntries;
    final theme = Theme.of(context);
    final muted = AppTheme.mutedTextColor(context);

    if (entries.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_outlined, size: 56, color: muted),
            const SizedBox(height: 14),
            Text('Henüz giriş yok', style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              'Yeni bir kelime, gramer kuralı veya cümle ekleyerek başlayın.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, color: muted, height: 1.5),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: entries.length,
      itemBuilder: (_, i) {
        final e = entries[i];
        return Column(
          children: [
            StaggeredListItem(
              index: i,
              child: EntryCard(
                entry: e,
                onCopy: () => onCopy(e.mainText),
                onEdit: () => onEdit(e),
                onDelete: () => onDelete(e),
              ),
            ),
            if (i < entries.length - 1)
              Divider(height: 1, color: theme.dividerTheme.color),
          ],
        );
      },
    );
  }
}

// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
// MOBILE FILTER CHIP
// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•

class _MobileFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  const _MobileFilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = AppTheme.primaryTextColor(context);
    final border = AppTheme.cardBorderCollapsedColor(context);

    return GestureDetector(
      onTapDown: (_) => onSelected(true),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? primary.withValues(alpha: 0.10) : Colors.transparent,
          border: Border.all(
            color: selected ? primary : border,
            width: selected ? 1.0 : 0.5,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? primary : theme.textTheme.bodyMedium?.color,
          ),
        ),
      ),
    );
  }
}


