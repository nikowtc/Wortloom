import 'dart:async';

import 'package:flutter/material.dart';
import 'package:wortloom/l10n/app_strings.dart';
import 'package:wortloom/models/entry_model.dart';
import 'package:wortloom/theme/app_motion.dart';
import 'package:wortloom/theme/app_theme.dart';

/// Compact editorial notebook card with clear typographic hierarchy,
/// non-overlapping top-right actions, instant copy check feedback, and
/// tap-to-expand tags & long-text reveal via [WortloomAnimatedSize] (220ms).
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
  bool _copied = false;
  Timer? _copiedTimer;

  @override
  void dispose() {
    _copiedTimer?.cancel();
    super.dispose();
  }

  /// Counts newline characters up to [maxNewlines] without allocating a split list.
  static bool _hasMoreNewlinesThan(String text, int maxNewlines) {
    var count = 0;
    for (var i = 0; i < text.length; i++) {
      if (text.codeUnitAt(i) == 0x0A) {
        count++;
        if (count > maxNewlines) return true;
      }
    }
    return false;
  }

  bool get _hasLongBody {
    final sub = widget.entry.subText;
    if (widget.isDesktop) {
      final isGrammar = widget.entry.type == 'grammar';
      return sub.length > (isGrammar ? 140 : 95) ||
          _hasMoreNewlinesThan(sub, isGrammar ? 2 : 1);
    }
    return sub.length > 165 || _hasMoreNewlinesThan(sub, 2);
  }

  bool get _canExpand =>
      widget.entry.tags.isNotEmpty || _hasLongBody || !widget.isDesktop;

  bool get _hasActiveFilteredTag =>
      widget.entry.tags.any(widget.activeTags.contains);

  void _handleCopy() {
    widget.onCopy();
    _copiedTimer?.cancel();
    setState(() => _copied = true);
    _copiedTimer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  void _toggleExpanded() {
    if (!_canExpand) return;
    setState(() => _expanded = !_expanded);
  }

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);
    final e = widget.entry;
    final isSentence = e.type == 'sentence';
    final isGrammar = e.type == 'grammar';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final micro = AppMotion.microOf(context);

    if (widget.isDesktop) {
      return HoverInteractive(
        onTap: _canExpand ? _toggleExpanded : null,
        hoverLift: 1.5,
        pressScale: 0.985,
        builder: (context, hovered, _) {
          final showActions = hovered || _expanded || _copied;
          final surfaceColor = hovered
              ? c.surfaceHover
              : (_expanded ? c.surfaceElevated : c.surface);
          final borderColor = hovered
              ? c.accentBorder
              : (_expanded ? c.borderStrong : c.border);

          return AnimatedContainer(
            duration: micro,
            curve: AppMotion.curve,
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor, width: 1),
              boxShadow: hovered
                  ? [
                      BoxShadow(
                        color: Colors.black
                            .withValues(alpha: isDark ? 0.22 : 0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : const [],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top + body section
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Row 1: Main heading + dedicated non-overlapping action slot
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 1),
                              child: Text(
                                e.mainText,
                                maxLines: _expanded ? null : 2,
                                overflow: _expanded
                                    ? TextOverflow.visible
                                    : TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: isSentence ? 15 : 16.5,
                                  fontWeight: isSentence
                                      ? FontWeight.w500
                                      : FontWeight.w700,
                                  fontStyle: isSentence
                                      ? FontStyle.italic
                                      : FontStyle.normal,
                                  color: c.textPrimary,
                                  letterSpacing: isSentence ? -0.1 : -0.35,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          AnimatedOpacity(
                            opacity: showActions ? 1.0 : 0.0,
                            duration: micro,
                            curve: AppMotion.curve,
                            child: IgnorePointer(
                              ignoring: !showActions,
                              child: _CardActionRow(
                                copied: _copied,
                                onCopy: _handleCopy,
                                onEdit: widget.onEdit,
                                onDelete: widget.onDelete,
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Row 2: Meaning / translation / notes
                      if (e.subText.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        WortloomAnimatedSize(
                          duration: AppMotion.standard,
                          alignment: Alignment.topLeft,
                          child: _SubTextBlock(
                            text: e.subText,
                            isSentenceOrGrammar: isSentence || isGrammar,
                            maxLines: _expanded ? null : (isGrammar ? 3 : 2),
                            fontSize: 13.6,
                            lineHeight: 1.48,
                          ),
                        ),
                      ],

                      // Tap-to-expand tags (hidden in default collapsed state)
                      if (e.tags.isNotEmpty)
                        WortloomAnimatedSize(
                          duration: AppMotion.standard,
                          alignment: Alignment.topLeft,
                          child: _expanded
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      for (final tag in e.tags)
                                        _CardTagChip(
                                          tag: tag,
                                          selected:
                                              widget.activeTags.contains(tag),
                                          isDesktop: true,
                                          onTap: () => widget.onTagTap(tag),
                                        ),
                                    ],
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                    ],
                  ),

                  // Compact bottom footer: quiet date + subtle tag count / expand indicator
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          s.formatRelativeDate(e.createdAt),
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: c.textMuted,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const Spacer(),
                        if (e.tags.isNotEmpty || _hasLongBody)
                          _CompactExpandIndicator(
                            tagCount: e.tags.length,
                            hasActiveTag: _hasActiveFilteredTag,
                            expanded: _expanded,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    // Mobile compact layout
    return HoverInteractive(
      onTap: _toggleExpanded,
      hoverLift: 0.0,
      pressScale: 0.985,
      builder: (context, hovered, _) {
        return AnimatedContainer(
          duration: micro,
          curve: AppMotion.curve,
          decoration: BoxDecoration(
            color: _expanded ? c.surfaceElevated : c.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _expanded ? c.accentBorder : c.border,
              width: 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 13, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top row: main heading + non-overlapping quick copy & overflow menu
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Text(
                          e.mainText,
                          maxLines: _expanded ? null : 2,
                          overflow: _expanded
                              ? TextOverflow.visible
                              : TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isSentence ? 15.5 : 17,
                            fontWeight:
                                isSentence ? FontWeight.w500 : FontWeight.w700,
                            fontStyle: isSentence
                                ? FontStyle.italic
                                : FontStyle.normal,
                            color: c.textPrimary,
                            letterSpacing: isSentence ? -0.1 : -0.35,
                            height: 1.32,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    _IconAction(
                      icon: _copied ? Icons.check_rounded : Icons.copy_rounded,
                      iconKey: _copied ? 'copied' : 'copy',
                      tooltip: _copied ? s.copiedToClipboard : s.copy,
                      color: _copied ? c.accentText : c.textMuted,
                      hoverColor: _copied ? c.accentText : c.textPrimary,
                      onTap: _handleCopy,
                    ),
                    _MobileCardMenu(
                      onCopy: _handleCopy,
                      onEdit: widget.onEdit,
                      onDelete: widget.onDelete,
                    ),
                  ],
                ),

                // Meaning / translation right below
                if (e.subText.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: WortloomAnimatedSize(
                      duration: AppMotion.standard,
                      alignment: Alignment.topLeft,
                      child: _SubTextBlock(
                        text: e.subText,
                        isSentenceOrGrammar: isSentence || isGrammar,
                        maxLines: _expanded ? null : (isGrammar ? 3 : 2),
                        fontSize: 14,
                        lineHeight: 1.5,
                      ),
                    ),
                  ),
                ],

                // Tap-to-expand tags + mobile action bar (hidden when collapsed)
                WortloomAnimatedSize(
                  duration: AppMotion.standard,
                  alignment: Alignment.topLeft,
                  child: _expanded
                      ? Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (e.tags.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    for (final tag in e.tags)
                                      _CardTagChip(
                                        tag: tag,
                                        selected:
                                            widget.activeTags.contains(tag),
                                        isDesktop: false,
                                        onTap: () => widget.onTagTap(tag),
                                      ),
                                  ],
                                ),
                              ],
                              const SizedBox(height: 10),
                              Container(height: 1, color: c.divider),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  _TextActionButton(
                                    icon: _copied
                                        ? Icons.check_rounded
                                        : Icons.copy_rounded,
                                    label: _copied
                                        ? s.copiedToClipboard
                                        : s.copy,
                                    color: _copied
                                        ? c.accentText
                                        : c.textSecondary,
                                    onTap: _handleCopy,
                                  ),
                                  const SizedBox(width: 10),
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
                          ),
                        )
                      : const SizedBox.shrink(),
                ),

                // Compact bottom footer: date + subtle #count & chevron
                Padding(
                  padding: const EdgeInsets.only(top: 9, right: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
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
                      if (e.tags.isNotEmpty || _hasLongBody)
                        _CompactExpandIndicator(
                          tagCount: e.tags.length,
                          hasActiveTag: _hasActiveFilteredTag,
                          expanded: _expanded,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Secondary meaning / translation / note body with optional editorial accent bar
/// for grammar rules and example sentences.
class _SubTextBlock extends StatelessWidget {
  final String text;
  final bool isSentenceOrGrammar;
  final int? maxLines;
  final double fontSize;
  final double lineHeight;

  const _SubTextBlock({
    required this.text,
    required this.isSentenceOrGrammar,
    required this.maxLines,
    required this.fontSize,
    required this.lineHeight,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final textWidget = Text(
      text,
      maxLines: maxLines,
      overflow:
          maxLines == null ? TextOverflow.visible : TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w400,
        color: c.textSecondary,
        height: lineHeight,
      ),
    );

    if (!isSentenceOrGrammar) return textWidget;

    return Container(
      padding: const EdgeInsets.only(left: 10),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            color: c.accent.withValues(alpha: 0.65),
            width: 2,
          ),
        ),
      ),
      child: textWidget,
    );
  }
}

/// Minimal footer cue showing `#N` tag count (when tags exist) and a subtle
/// rotating chevron indicating the card expands on tap.
class _CompactExpandIndicator extends StatelessWidget {
  final int tagCount;
  final bool hasActiveTag;
  final bool expanded;

  const _CompactExpandIndicator({
    required this.tagCount,
    required this.hasActiveTag,
    required this.expanded,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final highlight = hasActiveTag || expanded;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (tagCount > 0) ...[
          AnimatedContainer(
            duration: AppMotion.microOf(context),
            curve: AppMotion.curve,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
            decoration: BoxDecoration(
              color: highlight ? c.accentSoft : c.surfaceSubtle,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: highlight ? c.accentBorder : c.border,
                width: 0.85,
              ),
            ),
            child: Text(
              '#$tagCount',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: highlight ? c.accentText : c.textMuted,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
        AnimatedRotation(
          turns: expanded ? 0.5 : 0.0,
          duration: AppMotion.microOf(context),
          curve: AppMotion.curve,
          child: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 16,
            color: highlight ? c.accentText : c.textMuted,
          ),
        ),
      ],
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
        duration: AppMotion.microOf(context),
        curve: AppMotion.curve,
        padding: isDesktop
            ? const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5)
            : const EdgeInsets.symmetric(horizontal: 7.5, vertical: 2.5),
        decoration: BoxDecoration(
          color: selected
              ? c.accentSoft
              : (hovered ? c.surfaceSubtle : c.canvas),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? c.accentBorder
                : (hovered ? c.borderStrong : c.border),
            width: 0.9,
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 220),
          child: Text(
            '#$tag',
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: isDesktop ? 11.5 : 11,
              height: 1.2,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? c.accentText : c.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _CardActionRow extends StatelessWidget {
  final bool copied;
  final VoidCallback onCopy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CardActionRow({
    required this.copied,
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
          icon: copied ? Icons.check_rounded : Icons.copy_rounded,
          iconKey: copied ? 'copied' : 'copy',
          tooltip: copied ? s.copiedToClipboard : s.copy,
          color: copied ? c.accentText : c.textMuted,
          hoverColor: copied ? c.accentText : c.textPrimary,
          onTap: onCopy,
        ),
        const SizedBox(width: 2),
        _IconAction(
          icon: Icons.edit_outlined,
          tooltip: s.edit,
          color: c.textMuted,
          hoverColor: c.accentText,
          onTap: onEdit,
        ),
        const SizedBox(width: 2),
        _IconAction(
          icon: Icons.delete_outline_rounded,
          tooltip: s.delete,
          color: c.destructive.withValues(alpha: 0.85),
          hoverColor: c.destructive,
          onTap: onDelete,
        ),
      ],
    );
  }
}

class _IconAction extends StatelessWidget {
  final IconData icon;
  final String? iconKey;
  final String tooltip;
  final Color color;
  final Color hoverColor;
  final VoidCallback onTap;

  const _IconAction({
    required this.icon,
    this.iconKey,
    required this.tooltip,
    required this.color,
    required this.hoverColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final micro = AppMotion.microOf(context);
    return Tooltip(
      message: tooltip,
      child: HoverInteractive(
        onTap: onTap,
        builder: (context, hovered, _) => AnimatedContainer(
          duration: micro,
          curve: AppMotion.curve,
          padding: const EdgeInsets.all(4.5),
          decoration: BoxDecoration(
            color: hovered ? c.surfaceSubtle : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: AnimatedSwitcher(
            duration: micro,
            switchInCurve: AppMotion.curve,
            switchOutCurve: AppMotion.exitCurve,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.82, end: 1.0).animate(animation),
                child: child,
              ),
            ),
            child: Icon(
              icon,
              key: ValueKey<Object>(iconKey ?? icon),
              size: 15,
              color: hovered ? hoverColor : color,
            ),
          ),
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
      width: 26,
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
    final c = WortloomColors.of(context);
    return HoverInteractive(
      onTap: onTap,
      builder: (context, hovered, _) => AnimatedContainer(
        duration: AppMotion.microOf(context),
        curve: AppMotion.curve,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: hovered ? c.surfaceSubtle : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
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
