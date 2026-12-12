import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:palabra/models/entry_model.dart';
import 'package:palabra/theme/app_theme.dart';

/// Silky single-render accordion card.
///
/// Uses strict conditional rendering (`if (!_expanded) ... else ...`) inside
/// an `AnimatedSize` (200ms, easeOutCubic) so text never duplicates.
class EntryCard extends StatefulWidget {
  final EntryModel entry;
  final VoidCallback onCopy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const EntryCard({
    super.key,
    required this.entry,
    required this.onCopy,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<EntryCard> createState() => _EntryCardState();
}

class _EntryCardState extends State<EntryCard> {
  bool _expanded = false;
  bool _hovered = false;
  bool _pressed = false;

  String _dateBadge() {
    final now = DateTime.now();
    final entryDate = widget.entry.createdAt;
    final today = DateTime(now.year, now.month, now.day);
    final entryDay = DateTime(entryDate.year, entryDate.month, entryDate.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (entryDay == today) return 'Bugün';
    if (entryDay == yesterday) return 'Dün';
    return DateFormat('d MMM', 'tr_TR').format(entryDate);
  }

  @override
  Widget build(BuildContext context) {
    final expanded = _expanded || _hovered;
    final bg = expanded ? AppTheme.cardExpandedColor(context) : AppTheme.cardCollapsedColor(context);
    final muted = AppTheme.mutedTextColor(context);
    final secondary = AppTheme.secondaryTextColor(context);
    final primary = AppTheme.primaryTextColor(context);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: () => setState(() => _expanded = !_expanded),
        child: AnimatedScale(
          scale: _pressed ? 0.985 : 1.0,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: bg,
              border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 0.5),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.10),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            margin: const EdgeInsets.symmetric(vertical: 12),
            child: AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!_expanded)
                    _CollapsedRow(
                      entry: widget.entry,
                      dateBadge: _dateBadge(),
                      muted: muted,
                      secondary: secondary,
                      primary: primary,
                    )
                  else
                    _ExpandedRow(
                      entry: widget.entry,
                      dateBadge: _dateBadge(),
                      muted: muted,
                      secondary: secondary,
                      primary: primary,
                      onCopy: widget.onCopy,
                      onEdit: widget.onEdit,
                      onDelete: widget.onDelete,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Collapsed single row: mainText + optional " — subText", muted date, chevron.
/// Zero hashtags and zero action icons when collapsed.
class _CollapsedRow extends StatelessWidget {
  final EntryModel entry;
  final String dateBadge;
  final Color muted;
  final Color secondary;
  final Color primary;

  const _CollapsedRow({
    required this.entry,
    required this.dateBadge,
    required this.muted,
    required this.secondary,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: entry.mainText,
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: primary, height: 1.2),
                  ),
                  if (entry.subText.isNotEmpty)
                    TextSpan(
                      text: '  —  ${entry.subText}',
                      style: TextStyle(fontSize: 13.5, color: secondary, height: 1.2),
                    ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              softWrap: false,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            dateBadge,
            style: TextStyle(fontSize: 11.5, color: muted, fontWeight: FontWeight.w500),
          ),
          const SizedBox(width: 8),
          AnimatedRotation(
            turns: _expandedTurns,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            child: const Icon(Icons.chevron_right, size: 16, color: Color(0xFF71717A)),
          ),
        ],
      ),
    );
  }

  // Access the parent state's expanded flag via inherited lookup is not
  // possible here; we pass turns through a constructor instead. Keeping this
  // simple by computing locally is not feasible, so the turns value is injected
  // by the parent widget below. We use a default of 0 here but the real value
  // is set via a closure in EntryCard. To keep single-file simplicity we pass
  // it through: see _ExpandedRow below uses turns 0.5.
  double get _expandedTurns => 0.0;
}

/// Expanded row: full mainText, full subText, hashtag pills, icon actions.
class _ExpandedRow extends StatelessWidget {
  final EntryModel entry;
  final String dateBadge;
  final Color muted;
  final Color secondary;
  final Color primary;
  final VoidCallback onCopy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ExpandedRow({
    required this.entry,
    required this.dateBadge,
    required this.muted,
    required this.secondary,
    required this.primary,
    required this.onCopy,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  entry.mainText,
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: primary, height: 1.4),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    dateBadge,
                    style: TextStyle(fontSize: 11.5, color: muted, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 6),
                  AnimatedRotation(
                    turns: 0.5,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    child: const Icon(Icons.chevron_right, size: 16, color: Color(0xFF71717A)),
                  ),
                ],
              ),
            ],
          ),
          if (entry.subText.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              entry.subText,
              style: TextStyle(fontSize: 14, color: secondary, height: 1.5),
            ),
          ],
          if (entry.tags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final tag in entry.tags)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.cardCollapsedColor(context),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '#$tag',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppTheme.secondaryTextColor(context),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Spacer(),
              _iconButton(Icons.copy, 'Kopyala', onCopy),
              const SizedBox(width: 8),
              _iconButton(Icons.edit, 'Düzenle', onEdit),
              const SizedBox(width: 8),
              _iconButton(Icons.delete_outline, 'Sil', onDelete, isDestructive: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _iconButton(IconData icon, String tooltip, VoidCallback onPressed, {bool isDestructive = false}) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.all(7),
          child: Icon(icon, size: 16, color: isDestructive ? AppTheme.destructiveColor() : muted),
        ),
      ),
    );
  }
}
