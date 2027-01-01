import 'package:flutter/foundation.dart';
import 'package:wortloom/utils/text_normalizer.dart';

/// A user-configured study language notebook (e.g. German, Russian, French, or custom).
///
/// Each language carries its own stable [code] (matching [EntryModel.language]),
/// display [name], compact [shortCode], and optional [specialChars] list used to
/// render either a compact accent strip or an expandable mini-keyboard in the editor.
@immutable
class StudyLanguage {
  static const int maxCodeLength = 24;
  static const int maxNameLength = 60;
  static const int maxShortCodeLength = 4;
  static const int maxSpecialChars = 80;
  static const int maxCharLength = 4;

  static final RegExp validCodeRegex = RegExp(r'^[a-z0-9_-]{1,24}$');
  static final RegExp _controlCharsRegex = RegExp(r'[\x00-\x1F\x7F]');
  static final RegExp _separatorRegex = RegExp(r'[\s,;]+');

  final String code;
  final String name;
  final String shortCode;
  final List<String> specialChars;
  final int sortOrder;

  const StudyLanguage({
    required this.code,
    required this.name,
    required this.shortCode,
    this.specialChars = const [],
    this.sortOrder = 0,
  });

  static bool isValidCode(String raw) {
    final trimmed = raw.trim().toLowerCase();
    return validCodeRegex.hasMatch(trimmed);
  }

  static String sanitizeCode(dynamic raw, {String fallback = 'de'}) {
    if (raw is String) {
      final cleaned = raw.trim().toLowerCase();
      if (validCodeRegex.hasMatch(cleaned)) return cleaned;
    }
    return fallback;
  }

  /// Generates a safe lowercase slug from an arbitrary language name.
  static String slugify(String name) {
    final normalized = TextNormalizer.normalize(name).trim().toLowerCase();
    final slug = normalized
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    if (slug.isEmpty) {
      return 'lang_${DateTime.now().millisecondsSinceEpoch % 100000}';
    }
    return slug.length > maxCodeLength ? slug.substring(0, maxCodeLength) : slug;
  }

  /// Sanitizes a short display badge code (2–4 uppercase characters).
  static String sanitizeShortCode(String raw, String fallbackCode) {
    final cleaned = raw.trim().toUpperCase();
    if (cleaned.isNotEmpty) {
      return cleaned.length > maxShortCodeLength
          ? cleaned.substring(0, maxShortCodeLength)
          : cleaned;
    }
    final upper = fallbackCode.toUpperCase();
    return upper.length > 3 ? upper.substring(0, 3) : upper;
  }

  /// Parses user-entered special characters (either space/comma-separated like
  /// `ä ö ü ß` or continuous like `абвгдеё`) into a deduplicated character list.
  static List<String> parseSpecialCharsInput(String raw) {
    final trimmed = raw.replaceAll(_controlCharsRegex, ' ').trim();
    if (trimmed.isEmpty) return const <String>[];

    final hasSeparators = _separatorRegex.hasMatch(trimmed);
    final tokens = hasSeparators
        ? trimmed.split(_separatorRegex)
        : trimmed.runes.map(String.fromCharCode);

    final result = <String>[];
    final seen = <String>{};
    for (final token in tokens) {
      final t = token.replaceAll(_controlCharsRegex, '').trim();
      if (t.isEmpty) continue;
      if (t.length <= maxCharLength) {
        if (seen.add(t)) {
          result.add(t);
          if (result.length >= maxSpecialChars) break;
        }
      } else {
        // If user pasted a long unbroken token alongside spaces, split by rune.
        for (final rune in t.runes) {
          if (rune <= 0x1F || rune == 0x7F) continue;
          final ch = String.fromCharCode(rune);
          if (seen.add(ch)) {
            result.add(ch);
            if (result.length >= maxSpecialChars) break;
          }
        }
        if (result.length >= maxSpecialChars) break;
      }
    }
    return List<String>.unmodifiable(result);
  }

  /// Formats [specialChars] back into a neat space-separated string for editing.
  String get specialCharsAsInput => specialChars.join(' ');

  /// Uppercase variant for a single keycap character (handles ß -> ẞ, ı -> I, ə -> Ə, etc.).
  static String uppercaseChar(String ch) {
    switch (ch) {
      case 'ß':
        return 'ẞ';
      case 'ı':
        return 'I';
      case 'i':
        return 'İ';
      case 'ə':
        return 'Ə';
      case 'ς':
        return 'Σ';
      default:
        return ch.toUpperCase();
    }
  }

  bool get fitsCloudLimits {
    return isValidCode(code) &&
        name.trim().isNotEmpty &&
        name.trim().length <= maxNameLength &&
        shortCode.trim().isNotEmpty &&
        shortCode.trim().length <= maxShortCodeLength &&
        specialChars.length <= maxSpecialChars &&
        specialChars.every(
          (c) =>
              c.isNotEmpty &&
              c.length <= maxCharLength &&
              !_controlCharsRegex.hasMatch(c),
        ) &&
        sortOrder >= 0 &&
        sortOrder <= 100000;
  }

  static List<String> _sanitizeSpecialChars(dynamic raw) {
    if (raw is! Iterable) return const <String>[];
    final result = <String>[];
    final seen = <String>{};
    for (final item in raw) {
      if (item == null) continue;
      final ch = item.toString().replaceAll(_controlCharsRegex, '').trim();
      if (ch.isNotEmpty && ch.length <= maxCharLength && seen.add(ch)) {
        result.add(ch);
        if (result.length >= maxSpecialChars) break;
      }
    }
    return List<String>.unmodifiable(result);
  }

  factory StudyLanguage.fromFirestore(String id, Map<String, dynamic> data) {
    final code = sanitizeCode(data['code'] ?? id, fallback: sanitizeCode(id));
    final rawName = data['name'] is String ? (data['name'] as String).trim() : '';
    final name = rawName.isNotEmpty
        ? (rawName.length > maxNameLength
            ? rawName.substring(0, maxNameLength)
            : rawName)
        : code.toUpperCase();
    final rawShort =
        data['shortCode'] is String ? (data['shortCode'] as String) : '';
    final shortCode = sanitizeShortCode(rawShort, code);
    final chars = _sanitizeSpecialChars(data['specialChars']);
    final order = data['sortOrder'] is int ? data['sortOrder'] as int : 0;

    return StudyLanguage(
      code: code,
      name: name,
      shortCode: shortCode,
      specialChars: chars,
      sortOrder: order,
    );
  }

  factory StudyLanguage.fromJson(Map<String, dynamic> json) {
    final id = json['code'] is String ? json['code'] as String : '';
    return StudyLanguage.fromFirestore(id, json);
  }

  /// Generates a unique valid language code within [maxCodeLength] even when
  /// [baseCode] is already at the 24-character ceiling.
  static String disambiguateCode(String baseCode, Set<String> existingCodes) {
    final cleanBase = sanitizeCode(baseCode, fallback: 'lang');
    if (!existingCodes.contains(cleanBase)) return cleanBase;
    var suffix = 2;
    while (true) {
      final suffixStr = '_$suffix';
      final maxPrefixLen = maxCodeLength - suffixStr.length;
      final prefix = cleanBase.length > maxPrefixLen
          ? cleanBase.substring(0, maxPrefixLen)
          : cleanBase;
      final candidate = '$prefix$suffixStr';
      if (!existingCodes.contains(candidate)) return candidate;
      suffix++;
    }
  }

  Map<String, dynamic> toFirestore() {
    final trimmedName = name.trim();
    final boundedName = trimmedName.length > maxNameLength
        ? trimmedName.substring(0, maxNameLength)
        : trimmedName;
    final clampedOrder = sortOrder < 0 ? 0 : (sortOrder > 100000 ? 100000 : sortOrder);
    return <String, dynamic>{
      'code': code,
      'name': boundedName,
      'shortCode': sanitizeShortCode(shortCode, code),
      'specialChars': _sanitizeSpecialChars(specialChars),
      'sortOrder': clampedOrder,
    };
  }

  Map<String, dynamic> toJson() => toFirestore();

  StudyLanguage copyWith({
    String? code,
    String? name,
    String? shortCode,
    List<String>? specialChars,
    int? sortOrder,
  }) {
    return StudyLanguage(
      code: code ?? this.code,
      name: name ?? this.name,
      shortCode: shortCode ?? this.shortCode,
      specialChars: specialChars ?? this.specialChars,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StudyLanguage &&
        other.code == code &&
        other.name == name &&
        other.shortCode == shortCode &&
        other.sortOrder == sortOrder &&
        listEquals(other.specialChars, specialChars);
  }

  @override
  int get hashCode =>
      Object.hash(code, name, shortCode, sortOrder, Object.hashAll(specialChars));
}

/// Curated one-tap language templates with pre-configured special character strips
/// and full mini-keyboards (e.g. Cyrillic for Russian, Greek alphabet for Greek).
class LanguagePreset {
  final String code;
  final String nameTr;
  final String nameEn;
  final String shortCode;
  final List<String> specialChars;

  const LanguagePreset({
    required this.code,
    required this.nameTr,
    required this.nameEn,
    required this.shortCode,
    required this.specialChars,
  });

  String localizedName({required bool isTr}) => isTr ? nameTr : nameEn;

  StudyLanguage toStudyLanguage({
    bool isTr = true,
    String? nameOverride,
    int sortOrder = 0,
  }) {
    return StudyLanguage(
      code: code,
      name: (nameOverride != null && nameOverride.trim().isNotEmpty)
          ? nameOverride.trim()
          : localizedName(isTr: isTr),
      shortCode: shortCode,
      specialChars: specialChars,
      sortOrder: sortOrder,
    );
  }
}

class LanguagePresets {
  LanguagePresets._();

  static const List<LanguagePreset> all = [
    LanguagePreset(
      code: 'az',
      nameTr: 'Azerbaycanca',
      nameEn: 'Azerbaijani',
      shortCode: 'AZ',
      specialChars: ['ç', 'ə', 'ğ', 'ı', 'ö', 'ş', 'ü'],
    ),
    LanguagePreset(
      code: 'de',
      nameTr: 'Almanca',
      nameEn: 'German',
      shortCode: 'DE',
      specialChars: ['ä', 'ö', 'ü', 'ß'],
    ),
    LanguagePreset(
      code: 'en',
      nameTr: 'İngilizce',
      nameEn: 'English',
      shortCode: 'EN',
      specialChars: [],
    ),
    LanguagePreset(
      code: 'es',
      nameTr: 'İspanyolca',
      nameEn: 'Spanish',
      shortCode: 'ES',
      specialChars: ['á', 'é', 'í', 'ó', 'ú', 'ñ', 'ü', '¿', '¡'],
    ),
    LanguagePreset(
      code: 'fr',
      nameTr: 'Fransızca',
      nameEn: 'French',
      shortCode: 'FR',
      specialChars: [
        'à', 'â', 'ç', 'é', 'è', 'ê', 'ë', 'î', 'ï', 'ô', 'ù', 'û', 'ü', 'ÿ', 'œ', 'æ',
      ],
    ),
    LanguagePreset(
      code: 'ru',
      nameTr: 'Rusça',
      nameEn: 'Russian',
      shortCode: 'RU',
      specialChars: [
        'а', 'б', 'в', 'г', 'д', 'е', 'ё', 'ж', 'з', 'и', 'й',
        'к', 'л', 'м', 'н', 'о', 'п', 'р', 'с', 'т', 'у', 'ф',
        'х', 'ц', 'ч', 'ш', 'щ', 'ъ', 'ы', 'ь', 'э', 'ю', 'я',
      ],
    ),
    LanguagePreset(
      code: 'it',
      nameTr: 'İtalyanca',
      nameEn: 'Italian',
      shortCode: 'IT',
      specialChars: ['à', 'è', 'é', 'ì', 'ò', 'ó', 'ù'],
    ),
    LanguagePreset(
      code: 'pt',
      nameTr: 'Portekizce',
      nameEn: 'Portuguese',
      shortCode: 'PT',
      specialChars: ['á', 'à', 'â', 'ã', 'ç', 'é', 'ê', 'í', 'ó', 'ô', 'õ', 'ú'],
    ),
    LanguagePreset(
      code: 'tr',
      nameTr: 'Türkçe',
      nameEn: 'Turkish',
      shortCode: 'TR',
      specialChars: ['ç', 'ğ', 'ı', 'ö', 'ş', 'ü'],
    ),
    LanguagePreset(
      code: 'zh',
      nameTr: 'Çince',
      nameEn: 'Chinese',
      shortCode: 'ZH',
      specialChars: [
        'ā', 'á', 'ǎ', 'à',
        'ē', 'é', 'ě', 'è',
        'ī', 'í', 'ǐ', 'ì',
        'ō', 'ó', 'ǒ', 'ò',
        'ū', 'ú', 'ǔ', 'ù',
        'ǖ', 'ǘ', 'ǚ', 'ǜ',
      ],
    ),
    LanguagePreset(
      code: 'ja',
      nameTr: 'Japonca',
      nameEn: 'Japanese',
      shortCode: 'JA',
      specialChars: [],
    ),
    LanguagePreset(
      code: 'pl',
      nameTr: 'Lehçe',
      nameEn: 'Polish',
      shortCode: 'PL',
      specialChars: ['ą', 'ć', 'ę', 'ł', 'ń', 'ó', 'ś', 'ź', 'ż'],
    ),
    LanguagePreset(
      code: 'el',
      nameTr: 'Yunanca',
      nameEn: 'Greek',
      shortCode: 'EL',
      specialChars: [
        'α', 'β', 'γ', 'δ', 'ε', 'ζ', 'η', 'θ', 'ι', 'κ', 'λ', 'μ',
        'ν', 'ξ', 'ο', 'π', 'ρ', 'σ', 'ς', 'τ', 'υ', 'φ', 'χ', 'ψ', 'ω',
      ],
    ),
    LanguagePreset(
      code: 'sv',
      nameTr: 'İsveççe',
      nameEn: 'Swedish',
      shortCode: 'SV',
      specialChars: ['å', 'ä', 'ö'],
    ),
    LanguagePreset(
      code: 'no',
      nameTr: 'Norveççe',
      nameEn: 'Norwegian',
      shortCode: 'NO',
      specialChars: ['æ', 'ø', 'å'],
    ),
  ];

  static LanguagePreset? findByCode(String code) {
    final lower = code.trim().toLowerCase();
    for (final preset in all) {
      if (preset.code == lower) return preset;
    }
    return null;
  }

  /// Resolves a [StudyLanguage] for any existing entry's language code so
  /// legacy or synced entries always have a valid notebook representation.
  static StudyLanguage fallbackForCode(
    String code, {
    bool isTr = true,
    String? nameOverride,
    int sortOrder = 0,
  }) {
    final preset = findByCode(code);
    if (preset != null) {
      return preset.toStudyLanguage(
        isTr: isTr,
        nameOverride: nameOverride,
        sortOrder: sortOrder,
      );
    }
    final clean = StudyLanguage.sanitizeCode(code, fallback: 'de');
    final shortCode = StudyLanguage.sanitizeShortCode(clean, clean);
    return StudyLanguage(
      code: clean,
      name: (nameOverride != null && nameOverride.trim().isNotEmpty)
          ? nameOverride.trim()
          : shortCode,
      shortCode: shortCode,
      specialChars: const [],
      sortOrder: sortOrder,
    );
  }
}
