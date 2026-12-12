import 'package:flutter/material.dart';
import 'package:palabra/models/entry_model.dart';
import 'package:palabra/theme/app_theme.dart';
import 'package:palabra/widgets/german_char_bar.dart';

/// Category- and language-aware editor for adding or editing an entry.
///
/// Shows a subtle badge indicating which language (Almanca / İngilizce) the
/// entry is being saved under. `subText` is optional everywhere.
class EntryEditorSheet extends StatefulWidget {
  final EntryModel? initial;
  final String language; // 'de' | 'en'
  final String category; // 'word', 'grammar', 'sentence'
  final Future<void> Function(EntryModel entry) onSave;

  const EntryEditorSheet({
    super.key,
    this.initial,
    this.language = 'de',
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
  final FocusNode _tagFocus = FocusNode();

  final List<String> _tags = <String>[];
  final Set<String> _tagSet = <String>{};
  bool _saving = false;

  TextEditingController? _focusedController;

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      _mainController.text = widget.initial!.mainText;
      _subController.text = widget.initial!.subText;
      _tags.addAll(widget.initial!.tags);
      _tagSet.addAll(widget.initial!.tags);
    }
  }

  @override
  void dispose() {
    _mainController.dispose();
    _subController.dispose();
    _tagController.dispose();
    _tagFocus.dispose();
    super.dispose();
  }

  void _addTagFromInput() {
    var tag = _tagController.text.trim();
    if (tag.startsWith('#')) tag = tag.substring(1);
    tag = tag.toLowerCase().trim();
    tag = tag.replaceAll(RegExp(r'\s+'), ' ');
    if (tag.isEmpty || tag.contains('#')) {
      _tagController.clear();
      _tagFocus.requestFocus();
      return;
    }
    if (_tagSet.contains(tag)) {
      _tagController.clear();
      _tagFocus.requestFocus();
      return;
    }
    setState(() {
      _tags.add(tag);
      _tagSet.add(tag);
    });
    _tagController.clear();
    _tagFocus.requestFocus();
  }

  void _removeTag(String tag) {
    setState(() {
      _tags.remove(tag);
      _tagSet.remove(tag);
    });
  }

  void _commitPendingTag() {
    final raw = _tagController.text.trim();
    if (raw.isEmpty) return;
    var tag = raw;
    if (tag.startsWith('#')) tag = tag.substring(1);
    tag = tag.toLowerCase().trim();
    tag = tag.replaceAll(RegExp(r'\s+'), ' ');
    if (tag.isNotEmpty && !tag.contains('#') && !_tagSet.contains(tag)) {
      _tags.add(tag);
      _tagSet.add(tag);
    }
    _tagController.clear();
  }

  Future<void> _save() async {
    _commitPendingTag();
    final main = _mainController.text.trim();
    final sub = _subController.text.trim();
    if (main.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bu alanı doldurunuz.')),
        );
      }
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.onSave(EntryModel(
        id: widget.initial?.id ?? '',
        language: widget.language,
        type: widget.category,
        mainText: main,
        subText: sub,
        searchKey: '', // filled by caller
        tags: _tags,
        createdAt: widget.initial?.createdAt ?? DateTime.now(),
      ));
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _insertChar(String ch) {
    final ctrl = _focusedController ?? _mainController;
    final pos = ctrl.selection.baseOffset;
    final text = ctrl.text;
    ctrl.text = text.replaceRange(pos, pos, ch);
    ctrl.selection = TextSelection.collapsed(offset: pos + ch.length);
  }

  String _mainLabel() {
    switch (widget.category) {
      case 'grammar':
        return 'Konu / Kural Başlığı';
      case 'sentence':
        return 'Cümle';
      default:
        return 'Kelime';
    }
  }

  String _mainHint() {
    switch (widget.category) {
      case 'grammar':
        return 'Örn: Ser ve Estar farkı';
      case 'sentence':
        return 'Örn: Ich heiße Nicole.';
      default:
        return 'Örn: der Apfel';
    }
  }

  String _subLabel() {
    switch (widget.category) {
      case 'grammar':
        return 'Açıklama / Notlar (İsteğe bağlı)';
      case 'sentence':
        return 'Türkçe Çevirisi (İsteğe bağlı)';
      default:
        return 'Türkçe Anlamı (İsteğe bağlı)';
    }
  }

  String _subHint() {
    switch (widget.category) {
      case 'grammar':
        return 'Gramer kuralını kendi kelimelerinizle açıklayın.';
      case 'sentence':
        return 'Cümlenin Türkçe karşılığını yazın.';
      default:
        return 'Kelimenin Türkçe anlamını yazın.';
    }
  }

  bool _mainIsMultiline() => widget.category == 'sentence';
  bool _subIsMultiline() => widget.category != 'word';

  @override
  Widget build(BuildContext context) {
    final secondary = AppTheme.secondaryTextColor(context);
    final showGermanBar = widget.language == 'de';

    return Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width > 600 ? 520 : double.infinity,
            maxHeight: MediaQuery.of(context).size.height * 0.92,
          ),
          child: Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.initial == null ? 'Yeni Ekle' : 'Düzenle',
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: -0.4),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppTheme.cardCollapsedColor(context),
                                border: Border.all(
                                  color: AppTheme.cardBorderCollapsedColor(context),
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    widget.language == 'de' ? Icons.public : Icons.language,
                                    size: 12,
                                    color: secondary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    widget.language == 'de' ? 'Almanca' : 'İngilizce',
                                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: secondary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () => Navigator.of(context).pop(),
                        constraints: const BoxConstraints(),
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _mainController,
                    onTap: () => _focusedController = _mainController,
                    decoration: InputDecoration(
                      labelText: _mainLabel(),
                      hintText: _mainHint(),
                    ),
                    maxLines: _mainIsMultiline() ? null : 1,
                    minLines: _mainIsMultiline() ? 2 : null,
                    textInputAction: _mainIsMultiline() ? TextInputAction.newline : TextInputAction.next,
                    onSubmitted: (!_mainIsMultiline()) ? (_) => _focusedController = _subController : null,
                  ),
                  if (showGermanBar) ...[
                    const SizedBox(height: 12),
                    GermanCharBar(onInsert: _insertChar, visible: true),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: _subController,
                    onTap: () => _focusedController = _subController,
                    decoration: InputDecoration(
                      labelText: _subLabel(),
                      hintText: _subHint(),
                    ),
                    maxLines: _subIsMultiline() ? (widget.category == 'grammar' ? 12 : null) : 1,
                    minLines: _subIsMultiline() ? (widget.category == 'grammar' ? 5 : 2) : null,
                    textInputAction: TextInputAction.newline,
                  ),
                  const SizedBox(height: 16),
                  const Text('Etiketler', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final tag in _tags)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.cardCollapsedColor(context),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('#$tag', style: TextStyle(fontSize: 11.5, color: secondary)),
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: () => _removeTag(tag),
                                child: const Icon(Icons.close, size: 14, color: Color(0xFF71717A)),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _tagController,
                    focusNode: _tagFocus,
                    onSubmitted: (_) => _addTagFromInput(),
                    textInputAction: TextInputAction.none,
                    onChanged: (v) {
                      final last = v.isNotEmpty ? v[v.length - 1] : '';
                      if (last == ' ' || last == ',' || last == '\n' || last == '+') {
                        _addTagFromInput();
                      } else {
                        setState(() {});
                      }
                    },
                    decoration: InputDecoration(
                      hintText: 'Etiket ekle (boşluk, virgül, enter veya +)',
                      suffixIcon: _tagController.text.isNotEmpty && !_saving
                          ? GestureDetector(
                              onTap: _addTagFromInput,
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: const Icon(Icons.add, size: 18, color: Color(0xFF18181B)),
                              ),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      if (widget.initial != null)
                        TextButton(
                          onPressed: _saving ? null : () => Navigator.of(context).pop(),
                          child: const Text('İptal'),
                        ),
                      const Spacer(),
                      FilledButton(
                        onPressed: _saving ? null : _save,
                        child: _saving
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Text('Kaydet'),
                      ),
                    ],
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
