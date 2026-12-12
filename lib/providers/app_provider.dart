import 'dart:async';

import 'package:flutter/material.dart';
import 'package:palabra/models/entry_model.dart';
import 'package:palabra/services/firebase_service.dart';
import 'package:palabra/theme/app_theme.dart';
import 'package:palabra/utils/text_normalizer.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum DateFilterMode { none, onDay, before, after, range }

/// Central state for the Palabra notebook app.
///
/// Holds the full entries stream (fetched once from Firestore) and performs
/// all language / tab / tag / search / date filtering in-memory so switching
/// is instantaneous and no Firestore composite indexes are required.
class AppProvider extends ChangeNotifier {
  AppProvider(this._firebase) {
    _init();
  }

  final FirebaseService _firebase;

  SharedPreferences? _prefs;

  // ---- Auth ----
  bool _isLoading = true;
  bool _isAuthenticated = false;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;

  // ---- Entries ----
  List<EntryModel> _allEntries = [];
  List<EntryModel> get allEntries => _allEntries;

  StreamSubscription<List<EntryModel>>? _entriesSub;

  // ---- Filters ----
  String _activeType = 'word'; // 'word' | 'grammar' | 'sentence'
  String get activeType => _activeType;

  final Set<String> _activeTags = {};
  Set<String> get activeTags => _activeTags;

  String _query = '';
  String get query => _query;

  // ---- Date filter state ----
  DateFilterMode _dateFilterMode = DateFilterMode.none;
  DateTime? _primaryDate; // normalized to DateTime(year, month, day)
  DateTime? _secondaryDate; // used only for range

  DateFilterMode get dateFilterMode => _dateFilterMode;
  DateTime? get primaryDate => _primaryDate;
  DateTime? get secondaryDate => _secondaryDate;

  String _language = 'de'; // 'de' | 'en'
  String get language => _language;

  bool _themeDark = false;
  bool get themeDark => _themeDark;

  ThemeData get theme => _themeDark ? AppTheme.darkTheme() : AppTheme.lightTheme();

  // ---- Derived filtered list (respects language, type, tags, search, date) ----
  List<EntryModel> get filteredEntries {
    var result = _allEntries
        .where((e) => e.language == _language && e.type == _activeType)
        .toList();

    // Multi-tag AND filtering
    if (_activeTags.isNotEmpty) {
      result = result.where((e) => _activeTags.every((t) => e.tags.contains(t))).toList();
    }

    // Accent/umlaut-insensitive search against searchKey and tags
    if (_query.isNotEmpty) {
      final q = TextNormalizer.normalize(_query);
      result = result.where((e) {
        final key = TextNormalizer.normalize(e.searchKey);
        if (key.contains(q)) return true;
        return e.tags.any((t) => TextNormalizer.normalize(t).contains(q));
      }).toList();
    }

    // Calendar date filter (mode-based)
    if (_dateFilterMode != DateFilterMode.none && _primaryDate != null) {
      final p = _primaryDate!;
      final start = _primaryDate!;
      final end = _secondaryDate != null ? _secondaryDate! : p;
      final lo = start.isBefore(end) ? start : end;
      final hi = end.isAfter(start) ? end : start;

      result = result.where((e) {
        final entryDay = DateTime(e.createdAt.year, e.createdAt.month, e.createdAt.day);
        switch (_dateFilterMode) {
          case DateFilterMode.none:
            return true;
          case DateFilterMode.onDay:
            return entryDay == p;
          case DateFilterMode.before:
            return !entryDay.isAfter(p);
          case DateFilterMode.after:
            return !entryDay.isBefore(p);
          case DateFilterMode.range:
            return !entryDay.isBefore(lo) && !entryDay.isAfter(hi);
        }
      }).toList();
    }

    return result;
  }

  /// Unique hashtags belonging to the currently active language + category's
  /// entries (after search/date filtering, so the chip pool reflects the visible set).
  List<String> get activeTagPool {
    final tags = <String>{};
    for (final e in filteredEntries) {
      tags.addAll(e.tags);
    }
    return tags.toList()..sort();
  }

  /// All unique lowercase tags across entries of the active language + category,
  /// computed dynamically from `_allEntries`. Used by the sidebar tag list so
  /// newly created hashtags appear immediately.
  List<String> get activeTabTags {
    final tags = <String>{};
    for (final e in _allEntries) {
      if (e.language == _language && e.type == _activeType) {
        tags.addAll(e.tags);
      }
    }
    return tags.toList()..sort();
  }

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
    _themeDark = _prefs?.getBool('theme_dark') ?? false;
    _language = _prefs?.getString('app_language') ?? 'de';

    await _firebase.ensureFirestoreSettings();

    _firebase.authStateChanges.listen((user) async {
      _isAuthenticated = user != null;
      if (user != null) {
        _listenEntries();
      } else {
        _entriesSub?.cancel();
        _allEntries = [];
      }
      _isLoading = false;
      notifyListeners();
    });
  }

  void _listenEntries() {
    _entriesSub?.cancel();
    _entriesSub = _firebase.entriesStream().listen((entries) {
      _allEntries = entries;
      notifyListeners();
    });
  }

  // ---- Actions ----

  Future<void> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _firebase.signIn(email, password);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();
    await _firebase.signOut();
    _isLoading = false;
    notifyListeners();
  }

  /// Persist the selected language ('de' | 'en') and refresh the workspace.
  void setLanguage(String lang) {
    if (_language == lang) return;
    _language = lang;
    _activeTags.clear();
    _prefs?.setString('app_language', lang);
    notifyListeners();
  }

  void setType(String type) {
    _activeType = type;
    _activeTags.clear();
    notifyListeners();
  }

  void toggleTag(String tag) {
    if (_activeTags.contains(tag)) {
      _activeTags.remove(tag);
    } else {
      _activeTags.add(tag);
    }
    notifyListeners();
  }

  void clearTags() {
    _activeTags.clear();
    notifyListeners();
  }

  void setQuery(String q) => _query = q;

  DateTime _normalize(DateTime date) => DateTime(date.year, date.month, date.day);

  void setSingleDateFilter(DateTime date, DateFilterMode mode) {
    _dateFilterMode = mode;
    _primaryDate = _normalize(date);
    _secondaryDate = null;
    notifyListeners();
  }

  void setDateRangeFilter(DateTime first, DateTime second) {
    _dateFilterMode = DateFilterMode.range;
    _primaryDate = _normalize(first);
    _secondaryDate = _normalize(second);
    notifyListeners();
  }

  void clearDateFilter() {
    _dateFilterMode = DateFilterMode.none;
    _primaryDate = null;
    _secondaryDate = null;
    notifyListeners();
  }

  DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  void toggleTodayFilter() {
    if (_dateFilterMode == DateFilterMode.none) {
      setSingleDateFilter(_today(), DateFilterMode.onDay);
    } else {
      clearDateFilter();
    }
  }

  void stepDayPrevious() {
    if (_dateFilterMode == DateFilterMode.none) {
      setSingleDateFilter(_today(), DateFilterMode.onDay);
    } else if (_primaryDate != null) {
      setSingleDateFilter(_primaryDate!.subtract(const Duration(days: 1)), DateFilterMode.onDay);
    }
  }

  void stepDayNext() {
    if (_dateFilterMode == DateFilterMode.none) {
      return;
    }
    if (_primaryDate == null) {
      return;
    }
    if (!_primaryDate!.isBefore(_today())) {
      clearDateFilter();
      return;
    }
    setSingleDateFilter(_primaryDate!.add(const Duration(days: 1)), DateFilterMode.onDay);
  }

  Future<void> toggleTheme() async {
    _themeDark = !_themeDark;
    await _prefs?.setBool('theme_dark', _themeDark);
    notifyListeners();
  }

  Future<void> saveEntry(EntryModel entry) async {
    await _firebase.saveEntry(entry);
    // Stream will push the update back into _allEntries automatically.
  }

  Future<void> deleteEntry(String id) async {
    await _firebase.deleteEntry(id);
  }

  @override
  void dispose() {
    _entriesSub?.cancel();
    super.dispose();
  }
}

/// Convenience provider builder used by MaterialApp providers.
AppProvider appProviderOf(BuildContext context) => Provider.of<AppProvider>(context, listen: false);
