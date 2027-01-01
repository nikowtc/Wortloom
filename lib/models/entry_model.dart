import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:wortloom/models/language_model.dart';
import 'package:wortloom/utils/text_normalizer.dart';

/// A single notebook entry: word, grammar rule, or example sentence.
/// Belongs to any user-configured [StudyLanguage] code (e.g. 'de', 'ru', 'fr', etc.).
class EntryModel {
  static const List<String> legacyDefaultLanguages = ['de', 'en', 'es'];

  // Size limits enforced by firestore.rules for users/{uid}/entries.
  // Keep these values in sync with the rules file.
  static const int maxMainTextLength = 5000;
  static const int maxSubTextLength = 20000;
  static const int maxSearchKeyLength = 60000;
  static const int maxTags = 100;
  static const int maxTagLength = 60;

  static final RegExp _controlCharsRegex = RegExp(r'[\x00-\x1F\x7F]');
  static final RegExp _whitespaceRegex = RegExp(r'\s+');

  /// Normalizes a single tag string for storage and Firestore rules compliance:
  /// strips control characters, collapses whitespace, trims, and enforces length.
  static String sanitizeTag(String raw) {
    var cleaned = raw.replaceAll(_controlCharsRegex, ' ').trim();
    if (cleaned.startsWith('#')) {
      cleaned = cleaned.substring(1).trim();
    }
    cleaned = cleaned.replaceAll(_whitespaceRegex, ' ');
    if (cleaned.length > maxTagLength) {
      cleaned = cleaned.substring(0, maxTagLength).trimRight();
    }
    return cleaned;
  }

  /// Whether this entry's content passes the Firestore rules size limits.
  bool get fitsCloudLimits {
    final key = buildSearchKey(mainText, subText);
    return StudyLanguage.isValidCode(language) &&
        mainText.isNotEmpty &&
        mainText.length <= maxMainTextLength &&
        subText.length <= maxSubTextLength &&
        key.length <= maxSearchKeyLength &&
        tags.length <= maxTags &&
        tags.every(
          (t) =>
              t.isNotEmpty &&
              t.length <= maxTagLength &&
              !_controlCharsRegex.hasMatch(t),
        );
  }

  /// Whether [id] can be used verbatim as a Firestore document ID.
  static bool isValidCloudDocId(String id) {
    if (id.isEmpty || id.length > 500) return false;
    if (id == '.' || id == '..') return false;
    if (id.contains('/')) return false;
    if (id.startsWith('__') && id.endsWith('__')) return false;
    return true;
  }

  final String id;
  final String language; // 'de' | 'en' | 'es' (defaults to 'de' for legacy docs)
  final String type; // 'word' | 'grammar' | 'sentence'
  final String mainText;
  final String subText;
  final String searchKey;
  final List<String> tags;
  final DateTime createdAt;

  /// Lazily computed normalized tags so search filtering avoids re-normalizing
  /// every entry's tags on each keystroke without changing the Firestore schema.
  late final List<String> normalizedTags = tags.isEmpty
      ? const <String>[]
      : List<String>.unmodifiable(
          tags.map(TextNormalizer.normalize),
        );

  EntryModel({
    required this.id,
    this.language = 'de',
    required this.type,
    required this.mainText,
    this.subText = '',
    required this.searchKey,
    this.tags = const [],
    required this.createdAt,
  });

  /// Builds the normalized searchKey used for accent/umlaut-insensitive matching.
  static String buildSearchKey(String mainText, String subText) {
    final mainNorm = TextNormalizer.normalize(mainText).trim();
    final subNorm = TextNormalizer.normalize(subText).trim();
    if (subNorm.isEmpty) return mainNorm;
    return '$mainNorm $subNorm';
  }

  static String sanitizeLanguage(dynamic raw) {
    return StudyLanguage.sanitizeCode(raw, fallback: 'de');
  }

  static String _sanitizeType(dynamic raw) {
    if (raw is String && (raw == 'word' || raw == 'grammar' || raw == 'sentence')) {
      return raw;
    }
    return 'word';
  }

  static List<String> _sanitizeTags(dynamic raw) {
    if (raw is! Iterable) return const <String>[];
    final result = <String>[];
    final seen = <String>{};
    for (final item in raw) {
      if (item == null) continue;
      final tag = item
          .toString()
          .replaceAll(_controlCharsRegex, ' ')
          .replaceAll(_whitespaceRegex, ' ')
          .trim();
      if (tag.isEmpty) continue;
      final bounded = tag.length > maxTagLength
          ? tag.substring(0, maxTagLength).trimRight()
          : tag;
      if (bounded.isNotEmpty && seen.add(bounded)) {
        result.add(bounded);
        if (result.length >= maxTags) break;
      }
    }
    return List<String>.unmodifiable(result);
  }

  static DateTime _parseCreatedAt(dynamic raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw);
    if (raw is String) {
      final parsed = DateTime.tryParse(raw);
      if (parsed != null) return parsed;
    }
    return DateTime.now();
  }

  factory EntryModel.fromFirestore(String id, Map<String, dynamic> data) {
    final main = data['mainText'] is String ? data['mainText'] as String : '';
    final sub = data['subText'] is String ? data['subText'] as String : '';
    final rawSearchKey = data['searchKey'];
    final searchKey = (rawSearchKey is String && rawSearchKey.isNotEmpty)
        ? TextNormalizer.normalize(rawSearchKey)
        : buildSearchKey(main, sub);

    return EntryModel(
      id: id,
      language: sanitizeLanguage(data['language']),
      type: _sanitizeType(data['type']),
      mainText: main,
      subText: sub,
      searchKey: searchKey,
      tags: _sanitizeTags(data['tags']),
      createdAt: _parseCreatedAt(data['createdAt']),
    );
  }

  factory EntryModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'] is String ? json['id'] as String : '';
    return EntryModel.fromFirestore(id, json);
  }

  /// Serializes to Firestore map.
  ///
  /// When [isUpdate] is true, `createdAt` is intentionally omitted so merging
  /// an edit never overwrites the original creation timestamp.
  Map<String, dynamic> toFirestore({bool isUpdate = false}) {
    final map = <String, dynamic>{
      'language': sanitizeLanguage(language),
      'type': _sanitizeType(type),
      'mainText': mainText,
      'subText': subText,
      'searchKey': searchKey.isNotEmpty ? searchKey : buildSearchKey(mainText, subText),
      'tags': _sanitizeTags(tags),
    };
    if (!isUpdate) {
      map['createdAt'] = FieldValue.serverTimestamp();
    }
    return map;
  }

  /// Serializes to local JSON map for offline Guest mode persistence.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'language': sanitizeLanguage(language),
      'type': _sanitizeType(type),
      'mainText': mainText,
      'subText': subText,
      'searchKey': searchKey.isNotEmpty ? searchKey : buildSearchKey(mainText, subText),
      'tags': tags,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  EntryModel copyWith({
    String? id,
    String? language,
    String? type,
    String? mainText,
    String? subText,
    String? searchKey,
    List<String>? tags,
    DateTime? createdAt,
  }) {
    return EntryModel(
      id: id ?? this.id,
      language: language ?? this.language,
      type: type ?? this.type,
      mainText: mainText ?? this.mainText,
      subText: subText ?? this.subText,
      searchKey: searchKey ?? this.searchKey,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  IconData get typeIcon {
    switch (type) {
      case 'grammar':
        return Icons.menu_book_outlined;
      case 'sentence':
        return Icons.format_quote_outlined;
      default:
        return Icons.bookmark_border_rounded;
    }
  }
}
