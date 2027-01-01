import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wortloom/l10n/app_strings.dart';
import 'package:wortloom/models/language_model.dart';
import 'package:wortloom/providers/app_provider.dart';
import 'package:wortloom/theme/app_motion.dart';
import 'package:wortloom/theme/app_theme.dart';
import 'package:provider/provider.dart';

/// Opens the Language Manager dialog (desktop) or bottom sheet (mobile)
/// where users can add preset/custom languages, edit keyboard characters,
/// or remove languages they no longer need.
Future<void> showLanguageManager(
  BuildContext context, {
  bool startInAddMode = false,
}) {
  final isDesktop = MediaQuery.of(context).size.width >= AppBreakpoints.desktop;
  if (isDesktop) {
    return showWortloomDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 490,
            maxHeight: MediaQuery.of(context).size.height * 0.88,
          ),
          child: _LanguageManagerSurface(
            isSheet: false,
            startInAddMode: startInAddMode,
          ),
        ),
      ),
    );
  }

  return showWortloomSheet<void>(
    context: context,
    builder: (_) => Material(
      color: Colors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: _LanguageManagerSurface(
          isSheet: true,
          startInAddMode: startInAddMode,
        ),
      ),
    ),
  );
}

class _LanguageManagerSurface extends StatefulWidget {
  final bool isSheet;
  final bool startInAddMode;

  const _LanguageManagerSurface({
    required this.isSheet,
    required this.startInAddMode,
  });

  @override
  State<_LanguageManagerSurface> createState() =>
      _LanguageManagerSurfaceState();
}

class _LanguageManagerSurfaceState extends State<_LanguageManagerSurface> {
  bool _inForm = false;
  StudyLanguage? _editing; // null when adding new language
  String? _selectedPresetCode;
  bool _shortCodeTouched = false;
  bool _saving = false;
  String? _error;

  final _nameController = TextEditingController();
  final _shortCodeController = TextEditingController();
  final _charsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.startInAddMode) {
      _inForm = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _shortCodeController.dispose();
    _charsController.dispose();
    super.dispose();
  }

  void _openAddForm() {
    setState(() {
      _inForm = true;
      _editing = null;
      _selectedPresetCode = null;
      _shortCodeTouched = false;
      _error = null;
      _nameController.clear();
      _shortCodeController.clear();
      _charsController.clear();
    });
  }

  void _openEditForm(StudyLanguage lang) {
    setState(() {
      _inForm = true;
      _editing = lang;
      _selectedPresetCode = lang.code;
      _shortCodeTouched = true;
      _error = null;
      _nameController.text = lang.name;
      _shortCodeController.text = lang.shortCode;
      _charsController.text = lang.specialCharsAsInput;
    });
  }

  void _applyPreset(LanguagePreset preset, AppStrings s) {
    setState(() {
      _selectedPresetCode = preset.code;
      _shortCodeTouched = true;
      _error = null;
      _nameController.text = s.studyLanguageName(preset.code);
      _shortCodeController.text = preset.shortCode;
      _charsController.text = preset.specialChars.join(' ');
    });
  }

  void _onNameChanged(String value) {
    if (_error != null) setState(() => _error = null);
    if (!_shortCodeTouched && _editing == null) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) {
        _shortCodeController.clear();
      } else {
        final slug = StudyLanguage.slugify(trimmed);
        final suggestion =
            slug.length >= 2 ? slug.substring(0, 2).toUpperCase() : slug.toUpperCase();
        _shortCodeController.text = suggestion;
      }
      setState(() {});
    }
  }

  Future<void> _saveForm() async {
    if (_saving) return;
    final provider = appProviderOf(context);
    final s = AppStrings.read(context);
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      setState(() => _error = s.errLanguageNameEmpty);
      return;
    }

    final chars = StudyLanguage.parseSpecialCharsInput(_charsController.text);

    if (_editing != null) {
      final updated = _editing!.copyWith(
        name: name,
        shortCode: StudyLanguage.sanitizeShortCode(
          _shortCodeController.text,
          _editing!.code,
        ),
        specialChars: chars,
      );
      setState(() {
        _saving = true;
        _error = null;
      });
      try {
        await provider.updateLanguage(updated);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(s.languageUpdated),
            duration: const Duration(milliseconds: 1400),
          ),
        );
        setState(() {
          _saving = false;
          _inForm = false;
          _editing = null;
        });
      } catch (_) {
        if (mounted) {
          setState(() {
            _saving = false;
            _error = s.errSaveFailed;
          });
        }
      }
      return;
    }

    // Adding a new language
    final baseCode = _selectedPresetCode ?? StudyLanguage.slugify(name);
    final existingCodes = provider.languages.map((l) => l.code).toSet();

    String finalCode = StudyLanguage.sanitizeCode(
      baseCode,
      fallback: StudyLanguage.slugify(name),
    );
    if (existingCodes.contains(finalCode)) {
      if (_selectedPresetCode != null) {
        setState(() => _error = s.errLanguageDuplicate);
        return;
      }
      // Disambiguate custom language slug while staying within maxCodeLength (24).
      finalCode = StudyLanguage.disambiguateCode(finalCode, existingCodes);
    }

    final shortCode = StudyLanguage.sanitizeShortCode(
      _shortCodeController.text,
      finalCode,
    );

    final newLang = StudyLanguage(
      code: finalCode,
      name: name,
      shortCode: shortCode,
      specialChars: chars,
    );

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await provider.addLanguage(newLang);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(s.languageAdded),
          duration: const Duration(milliseconds: 1400),
        ),
      );
      if (widget.startInAddMode && provider.languages.length == 1) {
        Navigator.of(context).pop();
      } else {
        setState(() {
          _saving = false;
          _inForm = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = s.errSaveFailed;
        });
      }
    }
  }

  Future<void> _handleDelete(StudyLanguage lang, int entryCount) async {
    final provider = appProviderOf(context);
    final s = AppStrings.read(context);
    final c = WortloomColors.of(context);

    // 0 entries -> delete directly without extra friction.
    if (entryCount > 0) {
      final confirmed = await showWortloomDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(
            s.deleteLanguageTitle,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          content: Text(
            s.deleteLanguageWithEntriesBody(lang.name, entryCount),
            style: TextStyle(
              fontSize: 14,
              color: c.textSecondary,
              height: 1.5,
            ),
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
      if (confirmed != true || !mounted) return;
    }

    try {
      await provider.deleteLanguage(lang.code);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(s.languageDeleted),
            duration: const Duration(milliseconds: 1400),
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

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);
    final provider = context.watch<AppProvider>();
    final languages = provider.languages;
    final stats = provider.stats;

    final title = !_inForm
        ? s.languagesTitle
        : (_editing != null ? s.editLanguage : s.newLanguageTitle);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: widget.isSheet
              ? const BorderRadius.vertical(top: Radius.circular(22))
              : BorderRadius.circular(18),
          border: Border.all(color: c.border, width: 1),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.isSheet)
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(top: 12),
                    decoration: BoxDecoration(
                      color: c.borderStrong,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),

              // Header
              Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  widget.isSheet ? 14 : 18,
                  14,
                  14,
                ),
                child: Row(
                  children: [
                    if (_inForm && languages.isNotEmpty) ...[
                      IconButton(
                        onPressed: _saving
                            ? null
                            : () => setState(() {
                                  _inForm = false;
                                  _editing = null;
                                  _error = null;
                                }),
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          size: 19,
                          color: c.textSecondary,
                        ),
                        tooltip: s.backAction,
                      ),
                      const SizedBox(width: 2),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.35,
                              color: c.textPrimary,
                            ),
                          ),
                          if (!_inForm) ...[
                            const SizedBox(height: 2),
                            Text(
                              s.languagesSubtitle,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: c.textMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close_rounded,
                        size: 19,
                        color: c.textMuted,
                      ),
                      tooltip: s.close,
                    ),
                  ],
                ),
              ),
              Container(height: 1, color: c.divider),

              // Body
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: WortloomContentSwitcher(
                    switchKey: _inForm
                        ? 'form_${_editing?.code ?? 'new'}'
                        : 'list',
                    child: _inForm
                        ? _buildForm(c, s, languages)
                        : _buildList(c, s, provider, languages, stats),
                  ),
                ),
              ),

              Container(height: 1, color: c.divider),

              // Footer
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                child: _inForm
                    ? Row(
                        children: [
                          TextButton(
                            onPressed: _saving
                                ? null
                                : () {
                                    if (languages.isEmpty) {
                                      Navigator.of(context).pop();
                                    } else {
                                      setState(() {
                                        _inForm = false;
                                        _editing = null;
                                        _error = null;
                                      });
                                    }
                                  },
                            child: Text(
                              languages.isEmpty ? s.cancel : s.backAction,
                            ),
                          ),
                          const Spacer(),
                          FilledButton(
                            onPressed: _saving ? null : _saveForm,
                            child: _saving
                                ? SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: c.accentOnSolid,
                                    ),
                                  )
                                : Text(_editing != null ? s.update : s.save),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(s.close),
                          ),
                          const Spacer(),
                          FilledButton.icon(
                            onPressed: _openAddForm,
                            icon: const Icon(Icons.add_rounded, size: 17),
                            label: Text(s.addLanguage),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(
    WortloomColors c,
    AppStrings s,
    AppProvider provider,
    List<StudyLanguage> languages,
    EntryStats stats,
  ) {
    if (languages.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: c.accentSoft,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: c.accentBorder, width: 1),
              ),
              child: Icon(
                Icons.translate_rounded,
                size: 21,
                color: c.accentText,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              s.noLanguagesTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              s.noLanguagesBody,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: c.textMuted,
                height: 1.5,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < languages.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _LanguageListRow(
            language: languages[i],
            active: provider.language == languages[i].code,
            entryCount: stats.countForLanguage(languages[i].code),
            onSelect: () {
              provider.setLanguage(languages[i].code);
              Navigator.of(context).pop();
            },
            onEdit: () => _openEditForm(languages[i]),
            onDelete: () => _handleDelete(
              languages[i],
              stats.countForLanguage(languages[i].code),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildForm(
    WortloomColors c,
    AppStrings s,
    List<StudyLanguage> existingLanguages,
  ) {
    final existingCodes = existingLanguages.map((l) => l.code).toSet();
    final parsedChars =
        StudyLanguage.parseSpecialCharsInput(_charsController.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Quick presets (only when creating a new language)
        if (_editing == null) ...[
          Text(
            s.quickPresetsHeading,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.9,
              color: c.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final preset in LanguagePresets.all)
                _PresetChip(
                  shortCode: preset.shortCode,
                  label: s.studyLanguageName(preset.code),
                  selected: _selectedPresetCode == preset.code,
                  alreadyAdded: existingCodes.contains(preset.code),
                  onTap: existingCodes.contains(preset.code)
                      ? null
                      : () => _applyPreset(preset, s),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: c.divider),
          const SizedBox(height: 16),
        ],

        Text(
          s.customLanguageHeading,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.9,
            color: c.textMuted,
          ),
        ),
        const SizedBox(height: 10),

        // Name + Short Code row
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.languageNameLabel,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: c.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _nameController,
                    maxLength: StudyLanguage.maxNameLength,
                    onChanged: _onNameChanged,
                    style: TextStyle(fontSize: 14, color: c.textPrimary),
                    decoration: InputDecoration(
                      hintText: s.languageNameHint,
                      counterText: '',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.languageCodeLabel,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: c.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _shortCodeController,
                    maxLength: StudyLanguage.maxShortCodeLength,
                    textCapitalization: TextCapitalization.characters,
                    onChanged: (_) {
                      _shortCodeTouched = true;
                      if (_error != null) setState(() => _error = null);
                    },
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: s.languageCodeHint,
                      counterText: '',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Special characters / alphabet keys
        Row(
          children: [
            Expanded(
              child: Text(
                s.specialCharsFieldLabel,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: c.textSecondary,
                ),
              ),
            ),
            if (_charsController.text.isNotEmpty)
              HoverInteractive(
                onTap: () => setState(() => _charsController.clear()),
                builder: (context, hovered, _) => Text(
                  s.clearChars,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: hovered ? c.accentText : c.textMuted,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _charsController,
          minLines: 2,
          maxLines: 3,
          inputFormatters: [
            LengthLimitingTextInputFormatter(500),
          ],
          onChanged: (_) => setState(() {}),
          style: TextStyle(fontSize: 14, color: c.textPrimary, height: 1.45),
          decoration: InputDecoration(
            hintText: s.specialCharsFieldHint,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          s.specialCharsHelper,
          style: TextStyle(
            fontSize: 11.5,
            color: c.textMuted,
            height: 1.4,
          ),
        ),

        // Live preview of parsed keycaps
        WortloomAnimatedSize(
          duration: AppMotion.micro,
          alignment: Alignment.topLeft,
          child: parsedChars.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: c.canvas,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: c.border, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.keysCountLabel(parsedChars.length),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: c.accentText,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 4.5,
                          runSpacing: 4.5,
                          children: [
                            for (final ch in parsedChars)
                              Container(
                                constraints: const BoxConstraints(minWidth: 26),
                                height: 24,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 5),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: c.surface,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: c.border, width: 1),
                                ),
                                child: Text(
                                  ch,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),

        // Inline validation error
        WortloomAnimatedSize(
          duration: AppMotion.micro,
          alignment: Alignment.topLeft,
          child: _error != null
              ? Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: c.destructive,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _LanguageListRow extends StatelessWidget {
  final StudyLanguage language;
  final bool active;
  final int entryCount;
  final VoidCallback onSelect;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _LanguageListRow({
    required this.language,
    required this.active,
    required this.entryCount,
    required this.onSelect,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    final s = AppStrings.of(context);
    final keyCount = language.specialChars.length;

    return HoverInteractive(
      onTap: onSelect,
      pressScale: 0.99,
      builder: (context, hovered, _) => AnimatedContainer(
        duration: AppMotion.microOf(context),
        curve: AppMotion.curve,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: active
              ? c.accentSoft
              : (hovered ? c.surfaceHover : c.canvas),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active
                ? c.accentBorder
                : (hovered ? c.borderStrong : c.border),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              constraints: const BoxConstraints(minWidth: 36),
              height: 28,
              padding: const EdgeInsets.symmetric(horizontal: 7),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? c.surfaceElevated : c.surfaceSubtle,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: active ? c.accentBorder : c.border,
                  width: 1,
                ),
              ),
              child: Text(
                language.shortCode,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                  color: active ? c.accentText : c.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    language.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 1.5),
                  Text(
                    '${s.entriesCount(entryCount)} · '
                    '${keyCount > 0 ? s.keysCountLabel(keyCount) : s.noSpecialKeysLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: c.textMuted,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            Tooltip(
              message: s.edit,
              child: HoverInteractive(
                onTap: onEdit,
                builder: (context, h, _) => AnimatedContainer(
                  duration: AppMotion.microOf(context),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: h ? c.surfaceSubtle : Colors.transparent,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(
                    Icons.edit_outlined,
                    size: 16,
                    color: h ? c.accentText : c.textMuted,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 2),
            Tooltip(
              message: s.delete,
              child: HoverInteractive(
                onTap: onDelete,
                builder: (context, h, _) => AnimatedContainer(
                  duration: AppMotion.microOf(context),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: h ? c.destructiveSoft : Colors.transparent,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    size: 16,
                    color: c.destructive.withValues(alpha: h ? 1.0 : 0.8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  final String shortCode;
  final String label;
  final bool selected;
  final bool alreadyAdded;
  final VoidCallback? onTap;

  const _PresetChip({
    required this.shortCode,
    required this.label,
    required this.selected,
    required this.alreadyAdded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = WortloomColors.of(context);
    return HoverInteractive(
      onTap: onTap,
      enabled: !alreadyAdded,
      builder: (context, hovered, _) => AnimatedContainer(
        duration: AppMotion.microOf(context),
        curve: AppMotion.curve,
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5.5),
        decoration: BoxDecoration(
          color: alreadyAdded
              ? c.surfaceSubtle.withValues(alpha: 0.55)
              : (selected
                  ? c.accentSoft
                  : (hovered ? c.surfaceHover : c.canvas)),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: alreadyAdded
                ? c.border.withValues(alpha: 0.6)
                : (selected
                    ? c.accentBorder
                    : (hovered ? c.borderStrong : c.border)),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              shortCode,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: alreadyAdded
                    ? c.textMuted.withValues(alpha: 0.6)
                    : (selected ? c.accentText : c.textMuted),
              ),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: alreadyAdded
                    ? c.textMuted.withValues(alpha: 0.6)
                    : (selected ? c.accentText : c.textPrimary),
              ),
            ),
            if (alreadyAdded) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.check_rounded,
                size: 13,
                color: c.textMuted.withValues(alpha: 0.7),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
