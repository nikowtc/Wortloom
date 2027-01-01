import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wortloom/l10n/app_strings.dart';
import 'package:wortloom/models/entry_model.dart';
import 'package:wortloom/models/language_model.dart';
import 'package:wortloom/theme/app_motion.dart';
import 'package:wortloom/theme/app_theme.dart';
import 'package:wortloom/widgets/special_char_bar.dart';

/// Editorial add/edit entry surface.
///
/// Renders as a centered dialog on desktop and a keyboard-aware bottom sheet
/// on mobile, with dynamic special-character / mini-keyboard insertion and tag management.
class EntryEditorSheet extends StatefulWidget {
  final EntryModel? initial;
  final StudyLanguage language;
  final String category; // 'word' | 'grammar' | 'sentence'
  final Future<void> Function(EntryModel entry) onSave;

  const EntryEditorSheet({
    super.key,
    this.initial,
    required this.language,
    required this.category,
    required this.onSave,
  });

  @override
  State<EntryEditorSheet> createState() => _EntryEditorSheetState();
}

class _EntryEditorSheetState extends State<EntryEditorSheet> {
  final _mainController = TextEditingController();
  final _subController = TextEditingController();
  final _tagController = TextEditingController();
  final _mainFocus = FocusNode();
  final _subFocus = FocusNode();
  final _tagFocus = FocusNode();

  late String _category;
  final List<String> _tags = <String>[];
  final Set<String> _tagSet = <String>{};
  bool _saving = false;
  String? _validationError;

  TextEditingController? _focusedController;

  @override
  void initState() {
    super.initState();
    _category = widget.initial?.type ?? widget.category;
    if (widget.initial != null) {
      _mainController.text = widget.initial!.mainText;
      _subController.text = widget.initial!.subText;
      _tags.addAll(widget.initial!.tags);
      _tagSet.addAll(widget.initial!.tags);
    }
    _focusedController = _mainController;

    _mainFocus.addListener(() {
      if (_mainFocus.hasFocus) _focusedController = _mainController;
    });
    _subFocus.addListener(() {
      if (_subFocus.hasFocus) _focusedController = _subController;
    });
  }

  @override
  void dispose() {
    _mainController.dispose();
    _subController.dispose();
    _tagController.dispose();
    _mainFocus.dispose();
    _subFocus.dispose();
    _tagFocus.dispose();
    super.dispose();
  }

  void _addTagFromInput() {
    final tag = EntryModel.sanitizeTag(_tagController.text).toLowerCase();
    if (tag.isEmpty || tag.contains('#') || _tagSet.contains(tag)) {
      _tagController.clear();
      _tagFocus.requestFocus();
      return;
    }
    if (_tags.length >= EntryModel.maxTags) {
      final s = AppStrings.read(context);
      setState(() => _validationError = s.errTooManyTags(EntryModel.maxTags));
      _tagFocus.requestFocus();
      return;
    }
    setState(() {
      _tags.add(tag);
      _tagSet.add(tag);
      _validationError = null;
    });
    _tagController.clear();
    _tagFocus.requestFocus();
  }

  void _removeTag(String tag) {
    setState(() {
      _tags.remove(tag);
      _tagSet.remove(tag);
      _validationError = null;
    });
  }

  bool _commitPendingTag() {
    final raw = _tagController.text.trim();
    if (raw.isEmpty) return true;
    final tag = EntryModel.sanitizeTag(raw).toLowerCase();
    if (tag.isNotEmpty && !tag.contains('#') && !_tagSet.contains(tag)) {
      if (_tags.length >= EntryModel.maxTags) {
        return false;
      }
      _tags.add(tag);
      _tagSet.add(tag);
    }
    _tagController.clear();
    return true;
  }

  Future<void> _save() async {
    final s = AppStrings.read(context);
    if (!_commitPendingTag()) {
      setState(() => _validationError = s.errTooManyTags(EntryModel.maxTags));
      _tagFocus.requestFocus();
      return;
    }
    final main = _mainController.text.trim();
    final sub = _subController.text.trim();

    if (main.isEmpty) {
      setState(() => _validationError = s.errMainFieldEmpty);
      _mainFocus.requestFocus();
      return;
    }
    if (main.length > EntryModel.maxMainTextLength) {
      setState(() => _validationError = s.errMainTextTooLong(EntryModel.maxMainTextLength));
      _mainFocus.requestFocus();
      return;
    }
    if (sub.length > EntryModel.maxSubTextLength) {
      setState(() => _validationError = s.errSubTextTooLong(EntryModel.maxSubTextLength));
      _subFocus.requestFocus();
      return;
    }
    if (_tags.length > EntryModel.maxTags) {
      setState(() => _validationError = s.errTooManyTags(EntryModel.maxTags));
      _tagFocus.requestFocus();
      return;
    }

    setState(() {
      _saving = true;
      _validationError = null;
    });

    try {
      await widget.onSave(
        EntryModel(
          id: widget.initial?.id ?? '',
          language: widget.initial?.language ?? widget.language.code,
          type: _category,
          mainText: main,
          subText: sub,
          searchKey: EntryModel.buildSearchKey(main, sub),
          tags: List<String>.unmodifiable(_tags),
          createdAt: widget.initial?.createdAt ?? DateTime.now(),
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() => _validationError = s.errSaveFailed);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _insertChar(String ch) {
    final ctrl = _focusedController ?? _mainController;
    final text = ctrl.text;
    final sel = ctrl.selection;
    final start = (sel.start < 0 || sel.start > text.length) ? text.length : sel.start;
    final end = (sel.end < 0 || sel.end > text.length) ? start : sel.end;
    ctrl.text = text.replaceRange(start, end, ch);
    ctrl.selection = TextSelection.collapsed(offset: start + ch.length);
  }

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);
    final isWide = MediaQuery.of(context).size.width >= AppBreakpoints.desktop;
    final lang = widget.language;
    final showCharBar = lang.specialChars.isNotEmpty;
    final isMainMultiline = _category == 'sentence';
    final isSubMultiline = _category != 'word';

    final card = Container(
      margin: isWide ? const EdgeInsets.all(24) : EdgeInsets.zero,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: isWide
            ? BorderRadius.circular(18)
            : const BorderRadius.vertical(top: Radius.circular(22)),
        border: Border.all(color: c.border, width: 1),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(22, isWide ? 20 : 12, 22, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!isWide)
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: c.borderStrong,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),

              // Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Text(
                          widget.initial == null ? s.newEntryTitle : s.editEntryTitle,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: c.surfaceSubtle,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: c.border, width: 1),
                          ),
                          child: Text(
                            lang.name,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, size: 19, color: c.textMuted),
                    tooltip: s.close,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Inline category selector (subtle editorial chips)
              Row(
                children: [
                  _CategoryPill(
                    label: s.categorySingular('word'),
                    selected: _category == 'word',
                    onTap: () => setState(() => _category = 'word'),
                  ),
                  const SizedBox(width: 8),
                  _CategoryPill(
                    label: s.categorySingular('grammar'),
                    selected: _category == 'grammar',
                    onTap: () => setState(() => _category = 'grammar'),
                  ),
                  const SizedBox(width: 8),
                  _CategoryPill(
                    label: s.categorySingular('sentence'),
                    selected: _category == 'sentence',
                    onTap: () => setState(() => _category = 'sentence'),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              Container(height: 1, color: c.divider),
              const SizedBox(height: 16),

              // Primary field
              _FieldLabel(label: s.editorMainLabel(_category)),
              const SizedBox(height: 7),
              TextField(
                controller: _mainController,
                focusNode: _mainFocus,
                autofocus: widget.initial == null,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(EntryModel.maxMainTextLength),
                ],
                onChanged: (_) {
                  if (_validationError != null) {
                    setState(() => _validationError = null);
                  }
                },
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w500,
                  color: c.textPrimary,
                ),
                maxLines: isMainMultiline ? 4 : 1,
                minLines: isMainMultiline ? 2 : 1,
                textInputAction:
                    isMainMultiline ? TextInputAction.newline : TextInputAction.next,
                onSubmitted: isMainMultiline ? null : (_) => _subFocus.requestFocus(),
                decoration: InputDecoration(
                  hintText: s.editorMainHint(lang.code, _category),
                ),
              ),

              if (showCharBar) ...[
                const SizedBox(height: 10),
                SpecialCharBar(
                  shortCode: lang.shortCode,
                  chars: lang.specialChars,
                  onInsert: _insertChar,
                ),
              ],

              const SizedBox(height: 16),

              // Secondary field
              _FieldLabel(label: s.editorSubLabel(_category), optional: true),
              const SizedBox(height: 7),
              TextField(
                controller: _subController,
                focusNode: _subFocus,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(EntryModel.maxSubTextLength),
                ],
                onChanged: (_) {
                  if (_validationError != null) {
                    setState(() => _validationError = null);
                  }
                },
                style: TextStyle(
                  fontSize: 14.5,
                  color: c.textPrimary,
                  height: 1.5,
                ),
                maxLines: isSubMultiline ? (_category == 'grammar' ? 9 : 4) : 2,
                minLines: isSubMultiline ? (_category == 'grammar' ? 4 : 2) : 1,
                textInputAction: TextInputAction.newline,
                decoration: InputDecoration(hintText: s.editorSubHint(_category)),
              ),

              const SizedBox(height: 16),

              // Tags field
              _FieldLabel(label: s.tagsLabel, optional: true),
              WortloomAnimatedSize(
                duration: AppMotion.micro,
                alignment: Alignment.topLeft,
                child: _tags.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final tag in _tags)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.5,
                                  vertical: 3.5,
                                ),
                                decoration: BoxDecoration(
                                  color: c.accentSoft,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: c.accentBorder,
                                    width: 1,
                                  ),
                                ),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 220),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          '#$tag',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                            color: c.accentText,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      GestureDetector(
                                        onTap: () => _removeTag(tag),
                                        child: Icon(
                                          Icons.close_rounded,
                                          size: 13,
                                          color: c.accentText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _tagController,
                focusNode: _tagFocus,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(EntryModel.maxTagLength + 1),
                ],
                style: TextStyle(fontSize: 13.5, color: c.textPrimary),
                onSubmitted: (_) => _addTagFromInput(),
                textInputAction: TextInputAction.done,
                onChanged: (v) {
                  final last = v.isNotEmpty ? v[v.length - 1] : '';
                  if (last == ' ' || last == ',' || last == '\n' || last == '+') {
                    _addTagFromInput();
                  } else {
                    setState(() {});
                  }
                },
                decoration: InputDecoration(
                  hintText: s.tagsInputHint,
                  suffixIcon: _tagController.text.trim().isNotEmpty && !_saving
                      ? IconButton(
                          onPressed: _addTagFromInput,
                          icon: Icon(Icons.add_rounded, size: 18, color: c.accentText),
                          tooltip: s.addTagTooltip,
                        )
                      : null,
                ),
              ),

              WortloomAnimatedSize(
                duration: AppMotion.micro,
                alignment: Alignment.topLeft,
                child: _validationError != null
                    ? Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          _validationError!,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: c.destructive,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),

              const SizedBox(height: 20),

              // Footer buttons
              Row(
                children: [
                  TextButton(
                    onPressed: _saving ? null : () => Navigator.of(context).pop(),
                    child: Text(s.editorCancel),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: c.accentOnSolid,
                            ),
                          )
                        : Text(widget.initial == null ? s.save : s.update),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Center(
        heightFactor: isWide ? null : 1.0,
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isWide ? 540 : double.infinity,
              maxHeight: MediaQuery.of(context).size.height * 0.92,
            ),
            child: Material(
              color: Colors.transparent,
              child: card,
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  final bool optional;

  const _FieldLabel({required this.label, this.optional = false});

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: c.textSecondary,
          ),
        ),
        if (optional) ...[
          const SizedBox(width: 6),
          Text(
            s.optionalLabel,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w400,
              color: c.textMuted,
            ),
          ),
        ],
      ],
    );
  }
}

class _CategoryPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryPill({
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
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5.5),
        decoration: BoxDecoration(
          color: selected
              ? c.accentSoft
              : (hovered ? c.surfaceHover : c.surfaceSubtle),
          borderRadius: BorderRadius.circular(9),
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
