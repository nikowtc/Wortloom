import 'package:flutter/material.dart';
import 'package:wortloom/l10n/app_strings.dart';
import 'package:wortloom/models/entry_model.dart';
import 'package:wortloom/theme/app_motion.dart';
import 'package:wortloom/theme/app_theme.dart';

/// Editorial paper card with open-by-default reading hierarchy.
///
/// Displays the entry's main heading alongside its translation or notes right
/// below, slim single-line compact tag pills, and subtle desktop hover lift
/// + surface emphasis without heavy drop shadows.
class EntryCard extends StatefulWidget {
  final EntryModel entry;
  final bool isDesktop;
  final Set<String> activeTags;
  final void Function(String tag) onTagTap;
  final VoidCallback onCopy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const EntryCard({
    super.key,
    required this.entry,
    required this.isDesktop,
    required this.activeTags,
    required this.onTagTap,
    required this.onCopy,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<EntryCard> createState() => _EntryCardState();
}

class _EntryCardState extends State<EntryCard> {
  bool _expanded = false;

  bool get _hasLongBody {
    if (widget.isDesktop) {
      final isGrammar = widget.entry.type == 'grammar';
      return widget.entry.subText.length > (isGrammar ? 145 : 100) ||
          widget.entry.subText.split('\n').length > (isGrammar ? 3 : 2);
    }
    return widget.entry.subText.length > 180 ||
        widget.entry.subText.split('\n').length > 4;
  }

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);
    final e = widget.entry;
    final isSentence = e.type == 'sentence';
    final isGrammar = e.type == 'grammar';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (widget.isDesktop) {
      return HoverInteractive(
        onTap: () => setState(() => _expanded = !_expanded),
        hoverLift: 1.5,
        builder: (context, hovered, _) {
          final showActions = hovered || _expanded;
          final isElevated = hovered;

          return AnimatedContainer(
            duration: AppMotion.fast,
            curve: AppMotion.curve,
            decoration: BoxDecoration(
              color: isElevated ? c.surfaceHover : c.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: (isElevated || _expanded) ? c.borderStrong : c.border,
                width: 1,
              ),
              boxShadow: isElevated
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.045),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : const [],
            ),
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Top section: heading + date on row 1, translation/notes right below
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (isGrammar)
                                Container(
                                  width: 6,
                                  height: 6,
                                  margin: const EdgeInsets.only(top: 7.5, right: 7),
                                  decoration: BoxDecoration(
                                    color: c.accent.withValues(alpha: 0.8),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              Expanded(
                                child: Text(
                                  e.mainText,
                                  maxLines: _expanded ? null : 2,
                                  overflow: _expanded
                                      ? TextOverflow.visible
                                      : TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: isSentence ? 15.5 : 16.5,
                                    fontWeight: isSentence
                                        ? FontWeight.w500
                                        : FontWeight.w600,
                                    fontStyle: isSentence
                                        ? FontStyle.italic
                                        : FontStyle.normal,
                                    color: c.textPrimary,
                                    letterSpacing: isSentence ? -0.1 : -0.3,
                                    height: 1.32,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              AnimatedOpacity(
                                opacity: showActions ? 0.0 : 1.0,
                                duration: AppMotion.fast,
                                curve: AppMotion.curve,
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 2.5),
                                  child: Text(
                                    s.formatRelativeDate(e.createdAt),
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                      color: c.textMuted,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (e.subText.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            AnimatedSize(
                              duration: AppMotion.normal,
                              curve: AppMotion.curve,
                              alignment: Alignment.topLeft,
                              child: Text(
                                e.subText,
                                maxLines: _expanded ? null : (isGrammar ? 3 : 2),
                                overflow: _expanded
                                    ? TextOverflow.visible
                                    : TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.8,
                                  fontWeight: FontWeight.w400,
                                  color: c.textSecondary,
                                  height: 1.48,
                                ),
                              ),
                            ),
                            if (_hasLongBody) ...[
                              const SizedBox(height: 4),
                              Text(
                                _expanded ? s.showLess : s.readMore,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: c.accent,
                                ),
                              ),
                            ],
                          ],
                        ],
                      ),

                      // Bottom single-line compact tag strip (only when tags exist)
                      if (e.tags.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: const ClampingScrollPhysics(),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (var i = 0; i < e.tags.length; i++) ...[
                                  if (i > 0) const SizedBox(width: 5),
                                  _CardTagChip(
                                    tag: e.tags[i],
                                    selected: widget.activeTags.contains(e.tags[i]),
                                    isDesktop: true,
                                    onTap: () => widget.onTagTap(e.tags[i]),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Elegant top-right hover action bar (copy / edit / delete)
                Positioned(
                  top: 9,
                  right: 10,
                  child: AnimatedOpacity(
                    opacity: showActions ? 1.0 : 0.0,
                    duration: AppMotion.fast,
                    curve: AppMotion.curve,
                    child: IgnorePointer(
                      ignoring: !showActions,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isElevated ? c.surfaceHover : c.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: c.border.withValues(alpha: 0.85),
                            width: 0.9,
                          ),
                        ),
                        child: _CardActionRow(
                          onCopy: widget.onCopy,
                          onEdit: widget.onEdit,
                          onDelete: widget.onDelete,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    // Mobile layout — preserved intact.
    return HoverInteractive(
      onTap: () => setState(() => _expanded = !_expanded),
      hoverLift: 0.0,
      builder: (context, hovered, _) {
        return AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.curve,
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _expanded ? c.borderStrong : c.border,
              width: 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(17, 14, 17, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top metadata bar: quiet date + mobile menu
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (isGrammar) ...[
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.only(right: 7),
                        decoration: BoxDecoration(
                          color: c.accent.withValues(alpha: 0.75),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                    Text(
                      s.formatRelativeDate(e.createdAt),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: c.textMuted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const Spacer(),
                    _MobileCardMenu(
                      onCopy: widget.onCopy,
                      onEdit: widget.onEdit,
                      onDelete: widget.onDelete,
                    ),
                  ],
                ),

                const SizedBox(height: 7),

                // Main word / grammar heading / sentence
                Text(
                  e.mainText,
                  style: TextStyle(
                    fontSize: isSentence ? 15.5 : 17,
                    fontWeight: isSentence ? FontWeight.w500 : FontWeight.w600,
                    fontStyle: isSentence ? FontStyle.italic : FontStyle.normal,
                    color: c.textPrimary,
                    letterSpacing: isSentence ? -0.1 : -0.35,
                    height: 1.36,
                  ),
                ),

                // Translation / explanation right below with editorial line-height
                if (e.subText.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  AnimatedSize(
                    duration: AppMotion.normal,
                    curve: AppMotion.curve,
                    alignment: Alignment.topLeft,
                    child: Text(
                      e.subText,
                      maxLines: _expanded ? null : (isGrammar ? 5 : 4),
                      overflow:
                          _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: c.textSecondary,
                        height: 1.55,
                      ),
                    ),
                  ),
                  if (_hasLongBody) ...[
                    const SizedBox(height: 5),
                    Text(
                      _expanded ? s.showLess : s.readMore,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: c.accent,
                      ),
                    ),
                  ],
                ],

                // Compact single-line pill tag chips
                if (e.tags.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 4.5,
                    runSpacing: 4.5,
                    children: [
                      for (final tag in e.tags)
                        _CardTagChip(
                          tag: tag,
                          selected: widget.activeTags.contains(tag),
                          isDesktop: false,
                          onTap: () => widget.onTagTap(tag),
                        ),
                    ],
                  ),
                ],

                // Mobile quick action strip when card is tapped
                AnimatedSize(
                  duration: AppMotion.fast,
                  curve: AppMotion.curve,
                  alignment: Alignment.topCenter,
                  child: _expanded
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(height: 11),
                            Container(height: 1, color: c.divider),
                            const SizedBox(height: 7),
                            Row(
                              children: [
                                _TextActionButton(
                                  icon: Icons.copy_rounded,
                                  label: s.copy,
                                  color: c.textSecondary,
                                  onTap: widget.onCopy,
                                ),
                                const SizedBox(width: 14),
                                _TextActionButton(
                                  icon: Icons.edit_outlined,
                                  label: s.edit,
                                  color: c.textSecondary,
                                  onTap: widget.onEdit,
                                ),
                                const Spacer(),
                                _TextActionButton(
                                  icon: Icons.delete_outline_rounded,
                                  label: s.delete,
                                  color: c.destructive,
                                  onTap: widget.onDelete,
                                ),
                              ],
                            ),
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CardTagChip extends StatelessWidget {
  final String tag;
  final bool selected;
  final bool isDesktop;
  final VoidCallback onTap;

  const _CardTagChip({
    required this.tag,
    required this.selected,
    required this.isDesktop,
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
        padding: isDesktop
            ? const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5)
            : const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: selected
              ? c.accentSoft
              : (hovered ? c.surfaceSubtle : c.canvas),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? c.accent.withValues(alpha: 0.4)
                : (hovered ? c.borderStrong : c.border),
            width: 0.85,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '#$tag',
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isDesktop ? 11.5 : 10.5,
                height: 1.2,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? c.accent : c.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardActionRow extends StatelessWidget {
  final VoidCallback onCopy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CardActionRow({
    required this.onCopy,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _IconAction(
          icon: Icons.copy_rounded,
          tooltip: s.copy,
          color: c.textMuted,
          onTap: onCopy,
        ),
        const SizedBox(width: 2),
        _IconAction(
          icon: Icons.edit_outlined,
          tooltip: s.edit,
          color: c.textMuted,
          onTap: onEdit,
        ),
        const SizedBox(width: 2),
        _IconAction(
          icon: Icons.delete_outline_rounded,
          tooltip: s.delete,
          color: c.destructive.withValues(alpha: 0.85),
          onTap: onDelete,
        ),
      ],
    );
  }
}

class _IconAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onTap;

  const _IconAction({
    required this.icon,
    required this.tooltip,
    required this.color,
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
          padding: const EdgeInsets.all(4.5),
          decoration: BoxDecoration(
            color: hovered ? c.surfaceSubtle : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 15, color: color),
        ),
      ),
    );
  }
}

class _MobileCardMenu extends StatelessWidget {
  final VoidCallback onCopy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _MobileCardMenu({
    required this.onCopy,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);
    return SizedBox(
      width: 28,
      height: 24,
      child: PopupMenuButton<String>(
        padding: EdgeInsets.zero,
        iconSize: 18,
        icon: Icon(Icons.more_horiz_rounded, color: c.textMuted),
        onSelected: (value) {
          switch (value) {
            case 'copy':
              onCopy();
              break;
            case 'edit':
              onEdit();
              break;
            case 'delete':
              onDelete();
              break;
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(
            value: 'copy',
            child: Row(
              children: [
                Icon(Icons.copy_rounded, size: 16, color: c.textSecondary),
                const SizedBox(width: 10),
                Text(s.copy, style: TextStyle(fontSize: 13.5, color: c.textPrimary)),
              ],
            ),
          ),
          PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                Icon(Icons.edit_outlined, size: 16, color: c.textSecondary),
                const SizedBox(width: 10),
                Text(s.edit, style: TextStyle(fontSize: 13.5, color: c.textPrimary)),
              ],
            ),
          ),
          PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete_outline_rounded, size: 16, color: c.destructive),
                const SizedBox(width: 10),
                Text(s.delete, style: TextStyle(fontSize: 13.5, color: c.destructive)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TextActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _TextActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
