import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:palabra/utils/text_normalizer.dart';

/// A single notebook entry: word, grammar rule, or example sentence.
/// Bilingual: German ('de') or English ('en').
class EntryModel {
  final String id;
  final String language; // 'de' | 'en' (defaults to 'de' for legacy docs)
  final String type; // 'word', 'grammar', 'sentence'
  final String mainText;
  final String subText;
  final String searchKey;
  final List<String> tags;
  final DateTime createdAt;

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

  /// Builds the searchKey used for accent/umlaut-insensitive matching.
  static String buildSearchKey(String mainText, String subText) {
    return '${TextNormalizer.normalize(mainText)} ${TextNormalizer.normalize(subText)}';
  }

  factory EntryModel.fromFirestore(String id, Map<String, dynamic> data) {
    return EntryModel(
      id: id,
      language: (data['language'] as String? ?? 'de'),
      type: (data['type'] as String? ?? 'word'),
      mainText: (data['mainText'] as String? ?? ''),
      subText: (data['subText'] as String? ?? ''),
      searchKey: (data['searchKey'] as String? ??
          buildSearchKey(
            data['mainText'] as String? ?? '',
            data['subText'] as String? ?? '',
          )),
      tags: (data['tags'] as List<dynamic>? ?? <dynamic>[])
          .cast<String>()
          .toList(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'language': language,
      'type': type,
      'mainText': mainText,
      'subText': subText,
      'searchKey': searchKey,
      'tags': tags,
      'createdAt': FieldValue.serverTimestamp(),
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

  String get languageLabel => language == 'de' ? 'Almanca' : 'İngilizce';

  String get typeLabel {
    switch (type) {
      case 'grammar':
        return 'Gramer';
      case 'sentence':
        return 'Cümleler';
      default:
        return 'Kelimeler';
    }
  }

  IconData get typeIcon {
    switch (type) {
      case 'grammar':
        return Icons.description_outlined;
      case 'sentence':
        return Icons.format_quote_outlined;
      default:
        return Icons.label_outlined;
    }
  }
}
