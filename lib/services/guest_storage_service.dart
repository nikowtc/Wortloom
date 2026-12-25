import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:wortloom/models/entry_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local persistent JSON storage for Guest mode backed by [SharedPreferences].
///
/// Guarantees zero Firestore/network traffic while the user is in guest mode.
class GuestStorageService {
  GuestStorageService._();
  static final GuestStorageService instance = GuestStorageService._();

  static const String _entriesKey = 'palabra_guest_entries_v1';
  static const String _guestActiveKey = 'palabra_guest_mode';

  int _idCounter = 0;

  Future<bool> isGuestModeActive(SharedPreferences? prefs) async {
    return prefs?.getBool(_guestActiveKey) ?? false;
  }

  Future<void> setGuestModeActive(SharedPreferences? prefs, bool active) async {
    await prefs?.setBool(_guestActiveKey, active);
  }

  /// Loads all locally stored guest entries sorted newest-first.
  List<EntryModel> loadEntries(SharedPreferences? prefs) {
    final raw = prefs?.getString(_entriesKey);
    if (raw == null || raw.isEmpty) return const <EntryModel>[];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const <EntryModel>[];
      final result = <EntryModel>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          result.add(EntryModel.fromJson(item));
        } else if (item is Map) {
          result.add(EntryModel.fromJson(Map<String, dynamic>.from(item)));
        }
      }
      result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return result;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Wortloom: failed to decode guest entries: $e');
      }
      return const <EntryModel>[];
    }
  }

  /// Persists the full guest entry list as JSON to [SharedPreferences].
  Future<void> persistEntries(
    SharedPreferences? prefs,
    List<EntryModel> entries,
  ) async {
    if (prefs == null) return;
    final payload = jsonEncode(entries.map((e) => e.toJson()).toList());
    await prefs.setString(_entriesKey, payload);
  }

  /// Generates a collision-free local ID for a new guest entry.
  String nextLocalId() {
    _idCounter++;
    return 'guest_${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
  }
}
