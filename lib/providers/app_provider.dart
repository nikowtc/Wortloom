import 'dart:async';
import 'dart:collection';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:wortloom/models/entry_model.dart';
import 'package:wortloom/services/firebase_service.dart';
import 'package:wortloom/services/guest_storage_service.dart';
import 'package:wortloom/theme/app_theme.dart';
import 'package:wortloom/utils/text_normalizer.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum DateFilterMode { none, onDay, before, after, range }

enum SyncErrorKind { authVerifyFailed, offlineCache }

/// Lightweight, immutable counter snapshot for displaying user progress
/// without forcing repeated O(N) list scans in widget build methods.
@immutable
class EntryStats {
  final int totalAll;
  final int totalWordsAll;
  final int totalDe;
  final int totalEn;
  final int totalEs;
  final int activeLanguageTotal;
  final int activeWords;
  final int activeGrammar;
  final int activeSentences;
  final int todayCount;

  const EntryStats({
    this.totalAll = 0,
    this.totalWordsAll = 0,
    this.totalDe = 0,
    this.totalEn = 0,
    this.totalEs = 0,
    this.activeLanguageTotal = 0,
    this.activeWords = 0,
    this.activeGrammar = 0,
    this.activeSentences = 0,
    this.todayCount = 0,
  });

  int countForType(String type) {
    switch (type) {
      case 'grammar':
        return activeGrammar;
      case 'sentence':
        return activeSentences;
      default:
        return activeWords;
    }
  }
}

/// Central state for the Wortloom notebook app.
///
/// Supports two storage backends transparently:
/// - **Authenticated (Firebase)**: streams `users/{uid}/entries` from Cloud Firestore.
/// - **Guest mode (Local)**: stores entries as JSON in [SharedPreferences] with zero Firestore calls.
///
/// All language / category / tag / search / date filtering is performed in-memory
/// with memoized caches so switching is instantaneous.
class AppProvider extends ChangeNotifier {
  AppProvider(this._firebase, [GuestStorageService? guestStorage])
      : _guestStorage = guestStorage ?? GuestStorageService.instance {
    _init();
  }

  final FirebaseService _firebase;
  final GuestStorageService _guestStorage;

  SharedPreferences? _prefs;
  bool _disposed = false;

  // Cached ThemeData instances so non-theme notifyListeners() calls never
  // rebuild MaterialApp's theme tree.
  final ThemeData _lightTheme = AppTheme.lightTheme();
  final ThemeData _darkTheme = AppTheme.darkTheme();

  // ---- Auth & Session ----
  bool _isLoading = true;
  bool _isAuthenticated = false;
  bool _isEmailVerified = false;
  bool _isGuest = false;
  String? _userEmail;
  SyncErrorKind? _syncErrorKind;
  int _guestImportSkippedCount = 0;

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  bool get isEmailVerified => _isEmailVerified;
  bool get isGuest => _isGuest;
  bool get needsEmailVerification =>
      _isAuthenticated && !_isGuest && !_isEmailVerified;
  bool get hasSession =>
      _isGuest || (_isAuthenticated && _isEmailVerified);
  String? get userEmail => _userEmail;
  SyncErrorKind? get syncErrorKind => _syncErrorKind;
  int get guestImportSkippedCount => _guestImportSkippedCount;

  // ---- Entries ----
  List<EntryModel> _allEntries = const [];
  List<EntryModel> get allEntries => UnmodifiableListView<EntryModel>(_allEntries);

  StreamSubscription<User?>? _authSub;
  StreamSubscription<List<EntryModel>>? _entriesSub;

  // ---- Filters ----
  String _activeType = 'word'; // 'word' | 'grammar' | 'sentence'
  String get activeType => _activeType;

  final Set<String> _activeTags = <String>{};
  Set<String> get activeTags => UnmodifiableSetView<String>(_activeTags);

  String _query = '';
  String get query => _query;

  // ---- Date filter state ----
  DateFilterMode _dateFilterMode = DateFilterMode.none;
  DateTime? _primaryDate; // normalized to DateTime(year, month, day)
  DateTime? _secondaryDate; // used only for range

  DateFilterMode get dateFilterMode => _dateFilterMode;
  DateTime? get primaryDate => _primaryDate;
  DateTime? get secondaryDate => _secondaryDate;

  // ---- Study Language ('de' | 'en' | 'es') ----
  String _language = 'de';
  String get language => _language;

  // ---- App UI Language ('tr' | 'en') ----
  String _uiLocale = 'tr';
  String get uiLocale => _uiLocale;
  Locale get materialLocale =>
      _uiLocale == 'en' ? const Locale('en', 'US') : const Locale('tr', 'TR');

  // ---- Theme ----
  bool _themeDark = false;
  bool get themeDark => _themeDark;
  ThemeData get theme => _themeDark ? _darkTheme : _lightTheme;

  // ---- Memoized Derived Caches ----
  List<EntryModel>? _cachedFiltered;
  List<String>? _cachedActiveTabTags;
  EntryStats? _cachedStats;

  void _invalidateFilterCache() {
    _cachedFiltered = null;
  }

  void _invalidateAllCaches() {
    _cachedFiltered = null;
    _cachedActiveTabTags = null;
    _cachedStats = null;
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  /// Lightweight summary counts across languages and active categories.
  EntryStats get stats {
    if (_cachedStats != null) return _cachedStats!;

    final now = DateTime.now();
    final todayYear = now.year;
    final todayMonth = now.month;
    final todayDay = now.day;

    var totalWordsAll = 0;
    var totalDe = 0;
    var totalEn = 0;
    var totalEs = 0;
    var activeWords = 0;
    var activeGrammar = 0;
    var activeSentences = 0;
    var todayCount = 0;

    for (final e in _allEntries) {
      if (e.type == 'word') totalWordsAll++;

      if (e.language == 'de') {
        totalDe++;
      } else if (e.language == 'es') {
        totalEs++;
      } else {
        totalEn++;
      }

      if (e.createdAt.year == todayYear &&
          e.createdAt.month == todayMonth &&
          e.createdAt.day == todayDay) {
        todayCount++;
      }

      if (e.language == _language) {
        switch (e.type) {
          case 'grammar':
            activeGrammar++;
            break;
          case 'sentence':
            activeSentences++;
            break;
          default:
            activeWords++;
            break;
        }
      }
    }

    _cachedStats = EntryStats(
      totalAll: _allEntries.length,
      totalWordsAll: totalWordsAll,
      totalDe: totalDe,
      totalEn: totalEn,
      totalEs: totalEs,
      activeLanguageTotal: activeWords + activeGrammar + activeSentences,
      activeWords: activeWords,
      activeGrammar: activeGrammar,
      activeSentences: activeSentences,
      todayCount: todayCount,
    );
    return _cachedStats!;
  }

  /// Derived filtered list respecting language, category, tags, search, and date.
  List<EntryModel> get filteredEntries {
    if (_cachedFiltered != null) return _cachedFiltered!;

    final normalizedQuery = _query.trim().isNotEmpty
        ? TextNormalizer.normalize(_query.trim())
        : '';

    DateTime? lo;
    DateTime? hi;
    final hasDateFilter = _dateFilterMode != DateFilterMode.none && _primaryDate != null;
    if (hasDateFilter) {
      final p = _primaryDate!;
      final end = _secondaryDate ?? p;
      lo = p.isBefore(end) ? p : end;
      hi = end.isAfter(p) ? end : p;
    }

    final result = <EntryModel>[];
    for (final e in _allEntries) {
      if (e.language != _language || e.type != _activeType) continue;

      // Multi-tag AND filtering
      if (_activeTags.isNotEmpty && !_activeTags.every(e.tags.contains)) {
        continue;
      }

      // Accent/umlaut-insensitive search against pre-normalized searchKey and tags
      if (normalizedQuery.isNotEmpty) {
        final inKey = e.searchKey.contains(normalizedQuery);
        final inTags = !inKey &&
            e.tags.any((t) => TextNormalizer.normalize(t).contains(normalizedQuery));
        if (!inKey && !inTags) continue;
      }

      // Calendar date filter
      if (hasDateFilter) {
        final p = _primaryDate!;
        final entryDay = DateTime(e.createdAt.year, e.createdAt.month, e.createdAt.day);
        bool matchesDate;
        switch (_dateFilterMode) {
          case DateFilterMode.none:
            matchesDate = true;
            break;
          case DateFilterMode.onDay:
            matchesDate = entryDay == p;
            break;
          case DateFilterMode.before:
            matchesDate = !entryDay.isAfter(p);
            break;
          case DateFilterMode.after:
            matchesDate = !entryDay.isBefore(p);
            break;
          case DateFilterMode.range:
            matchesDate = !entryDay.isBefore(lo!) && !entryDay.isAfter(hi!);
            break;
        }
        if (!matchesDate) continue;
      }

      result.add(e);
    }

    _cachedFiltered = List<EntryModel>.unmodifiable(result);
    return _cachedFiltered!;
  }

  /// All unique tags across entries of the active language + category.
  List<String> get activeTabTags {
    if (_cachedActiveTabTags != null) return _cachedActiveTabTags!;
    final tags = <String>{};
    for (final e in _allEntries) {
      if (e.language == _language && e.type == _activeType) {
        tags.addAll(e.tags);
      }
    }
    final sorted = tags.toList()..sort();
    _cachedActiveTabTags = List<String>.unmodifiable(sorted);
    return _cachedActiveTabTags!;
  }

  bool get hasActiveFilters =>
      _query.trim().isNotEmpty ||
      _activeTags.isNotEmpty ||
      _dateFilterMode != DateFilterMode.none;

  Future<void> _init() async {
    var savedGuestMode = false;
    try {
      _prefs = await SharedPreferences.getInstance();
      _themeDark = _prefs?.getBool('theme_dark') ?? false;
      final savedLang = _prefs?.getString('app_language');
      _language = EntryModel.sanitizeLanguage(savedLang);
      final savedUiLocale = _prefs?.getString('ui_locale');
      _uiLocale = (savedUiLocale == 'en') ? 'en' : 'tr';
      savedGuestMode = await _guestStorage.isGuestModeActive(_prefs);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Wortloom: SharedPreferences unavailable: $e');
      }
    }

    if (_disposed) return;

    // If user previously entered Guest mode, restore immediately without touching Firestore.
    if (savedGuestMode && _firebase.currentUser == null) {
      _isGuest = true;
      _isAuthenticated = false;
      _isEmailVerified = false;
      _userEmail = null;
      _syncErrorKind = null;
      _allEntries = _guestStorage.loadEntries(_prefs);
      _invalidateAllCaches();
      _isLoading = false;
      _safeNotify();
    }

    _authSub = _firebase.authStateChanges.listen(
      (user) async {
        if (user != null) {
          // Real Firebase sign-in supersedes guest mode.
          if (_isGuest) {
            _isGuest = false;
            await _guestStorage.setGuestModeActive(_prefs, false);
          }

          _isAuthenticated = true;
          _isEmailVerified = user.emailVerified;
          _userEmail = user.email;
          _syncErrorKind = null;

          if (_isEmailVerified) {
            await _firebase.ensureFirestoreSettings();
            if (_disposed) return;
            _listenEntries();
            unawaited(_importGuestEntriesIfAny());
          } else {
            await _entriesSub?.cancel();
            _entriesSub = null;
            _allEntries = const [];
            _invalidateAllCaches();
          }

          _isLoading = false;
          _safeNotify();
        } else {
          await _entriesSub?.cancel();
          _entriesSub = null;
          _isAuthenticated = false;
          _isEmailVerified = false;
          _userEmail = null;
          _syncErrorKind = null;
          _guestImportSkippedCount = 0;

          if (_isGuest) {
            _allEntries = _guestStorage.loadEntries(_prefs);
          } else {
            _allEntries = const [];
          }
          _invalidateAllCaches();
          _isLoading = false;
          _safeNotify();
        }
      },
      onError: (Object error) {
        if (kDebugMode) {
          debugPrint('Wortloom: authStateChanges error: $error');
        }
        _isAuthenticated = false;
        _isEmailVerified = false;
        _isLoading = false;
        if (!_isGuest) {
          _syncErrorKind = SyncErrorKind.authVerifyFailed;
        }
        _safeNotify();
      },
    );
  }

  void _listenEntries() {
    if (_isGuest || !_isEmailVerified) return;
    _entriesSub?.cancel();
    _entriesSub = _firebase.entriesStream().listen(
      (entries) {
        _allEntries = entries;
        _syncErrorKind = null;
        _invalidateAllCaches();
        _safeNotify();
      },
      onError: (Object error) {
        if (kDebugMode) {
          debugPrint('Wortloom: entriesStream error: $error');
        }
        _syncErrorKind = SyncErrorKind.offlineCache;
        _safeNotify();
      },
    );
  }

  // ---- Auth & Guest Actions ----

  Future<void> signIn(String email, String password) async {
    if (_isGuest) {
      _isGuest = false;
      await _guestStorage.setGuestModeActive(_prefs, false);
    }
    await _firebase.signIn(email, password);
  }

  Future<void> signUp(String email, String password) async {
    if (_isGuest) {
      _isGuest = false;
      await _guestStorage.setGuestModeActive(_prefs, false);
    }
    await _firebase.signUp(email, password);
  }

  /// Resends the Firebase email verification link to the current user.
  Future<void> sendVerificationEmail() async {
    await _firebase.sendVerificationEmail();
  }

  /// Reloads the Firebase user and activates the workspace if email is verified.
  Future<bool> checkEmailVerified() async {
    final verified = await _firebase.reloadUser();
    if (_disposed) return verified;

    if (verified) {
      await _firebase.ensureFirestoreSettings();
      if (_disposed) return true;
      _isEmailVerified = true;
      _userEmail = _firebase.currentUser?.email ?? _userEmail;
      _syncErrorKind = null;
      _listenEntries();
      unawaited(_importGuestEntriesIfAny());
      _safeNotify();
    }
    return verified;
  }

  bool _guestImportRunning = false;

  /// Moves entries created in guest mode into the verified account.
  ///
  /// Local guest entries are removed only after Firestore has acknowledged the
  /// batch containing them; anything that fails (or is skipped) stays local and
  /// is retried on the next verified sign-in. Deterministic document IDs make
  /// retries idempotent, so no duplicate entries are created.
  Future<void> _importGuestEntriesIfAny() async {
    if (_guestImportRunning || _isGuest || !_isEmailVerified) return;
    final uid = _firebase.currentUser?.uid;
    if (uid == null || uid.isEmpty) return;
    final pending = _guestStorage.loadEntries(_prefs);
    if (pending.isEmpty) return;

    _guestImportRunning = true;
    try {
      final skipped = await _firebase.importGuestEntries(
        pending,
        shouldContinue: () =>
            !_disposed &&
            !_isGuest &&
            _isEmailVerified &&
            _firebase.currentUser?.uid == uid,
        onBatchCommitted: (importedIds) async {
          final remaining = _guestStorage
              .loadEntries(_prefs)
              .where((e) => !importedIds.contains(e.id))
              .toList();
          await _guestStorage.persistEntries(_prefs, remaining);
          if (!_disposed && _isGuest) {
            _allEntries = remaining;
            _invalidateAllCaches();
            _safeNotify();
          }
        },
      );
      if (!_disposed && _firebase.currentUser?.uid == uid && !_isGuest) {
        if (_guestImportSkippedCount != skipped) {
          _guestImportSkippedCount = skipped;
          _safeNotify();
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Wortloom: guest entry import failed (${e.runtimeType}); local copies kept.');
      }
    } finally {
      _guestImportRunning = false;
    }
  }

  /// Sends a password reset email to [email].
  Future<void> sendPasswordResetEmail(String email) async {
    await _firebase.sendPasswordResetEmail(email);
  }

  /// Re-authenticates with [password], then permanently deletes all user
  /// entries in Firestore and removes the Firebase Auth account. Propagates
  /// [FirebaseAuthException] (e.g. `wrong-password`, `invalid-credential`).
  Future<void> deleteAccount(String password) async {
    if (_isGuest || !_isAuthenticated) return;
    await _entriesSub?.cancel();
    _entriesSub = null;
    try {
      await _firebase.deleteAccount(password);
      _isAuthenticated = false;
      _isEmailVerified = false;
      _userEmail = null;
      _syncErrorKind = null;
      _guestImportSkippedCount = 0;
      _allEntries = const [];
      clearAllFilters();
      _invalidateAllCaches();
      _safeNotify();
    } catch (_) {
      if (!_disposed && _firebase.currentUser != null && _isEmailVerified) {
        _listenEntries();
      }
      rethrow;
    }
  }

  /// Enters offline Guest mode backed purely by local device JSON storage.
  /// Makes zero Firestore requests.
  Future<void> enterGuestMode() async {
    await _entriesSub?.cancel();
    _entriesSub = null;
    _isGuest = true;
    _isAuthenticated = false;
    _isEmailVerified = false;
    _userEmail = null;
    _syncErrorKind = null;
    _guestImportSkippedCount = 0;
    clearAllFilters();
    _allEntries = _guestStorage.loadEntries(_prefs);
    _invalidateAllCaches();
    await _guestStorage.setGuestModeActive(_prefs, true);
    _safeNotify();
  }

  Future<void> signOut() async {
    _isLoading = true;
    _safeNotify();
    try {
      await _entriesSub?.cancel();
      _entriesSub = null;

      if (_isGuest) {
        _isGuest = false;
        await _guestStorage.setGuestModeActive(_prefs, false);
        _allEntries = const [];
        clearAllFilters();
        _invalidateAllCaches();
      } else {
        await _firebase.signOut();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Wortloom: signOut error: $e');
      }
      rethrow;
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  // ---- Preferences ----

  /// Toggle UI localization between Turkish ('tr') and English ('en').
  Future<void> toggleUiLocale() async {
    await setUiLocale(_uiLocale == 'tr' ? 'en' : 'tr');
  }

  Future<void> setUiLocale(String code) async {
    if (_uiLocale == code || (code != 'tr' && code != 'en')) return;
    _uiLocale = code;
    _safeNotify();
    try {
      await _prefs?.setString('ui_locale', code);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Wortloom: failed saving ui_locale: $e');
      }
    }
  }

  /// Persist the selected study language ('de' | 'en' | 'es') and refresh the workspace.
  void setLanguage(String lang) {
    if (_language == lang || !EntryModel.supportedLanguages.contains(lang)) return;
    _language = lang;
    _activeTags.clear();
    _prefs?.setString('app_language', lang);
    _invalidateAllCaches();
    _safeNotify();
  }

  void setType(String type) {
    if (_activeType == type) return;
    if (type != 'word' && type != 'grammar' && type != 'sentence') return;
    _activeType = type;
    _activeTags.clear();
    _cachedFiltered = null;
    _cachedActiveTabTags = null;
    _safeNotify();
  }

  void toggleTag(String tag) {
    if (_activeTags.contains(tag)) {
      _activeTags.remove(tag);
    } else {
      _activeTags.add(tag);
    }
    _invalidateFilterCache();
    _safeNotify();
  }

  void clearTags() {
    if (_activeTags.isEmpty) return;
    _activeTags.clear();
    _invalidateFilterCache();
    _safeNotify();
  }

  void setQuery(String q) {
    if (_query == q) return;
    _query = q;
    _invalidateFilterCache();
    _safeNotify();
  }

  void clearAllFilters() {
    var changed = false;
    if (_query.isNotEmpty) {
      _query = '';
      changed = true;
    }
    if (_activeTags.isNotEmpty) {
      _activeTags.clear();
      changed = true;
    }
    if (_dateFilterMode != DateFilterMode.none ||
        _primaryDate != null ||
        _secondaryDate != null) {
      _dateFilterMode = DateFilterMode.none;
      _primaryDate = null;
      _secondaryDate = null;
      changed = true;
    }
    if (changed) {
      _invalidateFilterCache();
      _safeNotify();
    }
  }

  DateTime _normalizeDate(DateTime date) => DateTime(date.year, date.month, date.day);

  void setSingleDateFilter(DateTime date, DateFilterMode mode) {
    _dateFilterMode = mode;
    _primaryDate = _normalizeDate(date);
    _secondaryDate = null;
    _invalidateFilterCache();
    _safeNotify();
  }

  void setDateRangeFilter(DateTime first, DateTime second) {
    _dateFilterMode = DateFilterMode.range;
    _primaryDate = _normalizeDate(first);
    _secondaryDate = _normalizeDate(second);
    _invalidateFilterCache();
    _safeNotify();
  }

  void clearDateFilter() {
    if (_dateFilterMode == DateFilterMode.none &&
        _primaryDate == null &&
        _secondaryDate == null) {
      return;
    }
    _dateFilterMode = DateFilterMode.none;
    _primaryDate = null;
    _secondaryDate = null;
    _invalidateFilterCache();
    _safeNotify();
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
      setSingleDateFilter(
        _primaryDate!.subtract(const Duration(days: 1)),
        DateFilterMode.onDay,
      );
    }
  }

  void stepDayNext() {
    if (_dateFilterMode == DateFilterMode.none || _primaryDate == null) return;
    if (!_primaryDate!.isBefore(_today())) {
      clearDateFilter();
      return;
    }
    setSingleDateFilter(
      _primaryDate!.add(const Duration(days: 1)),
      DateFilterMode.onDay,
    );
  }

  Future<void> toggleTheme() async {
    _themeDark = !_themeDark;
    _safeNotify();
    try {
      await _prefs?.setBool('theme_dark', _themeDark);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Wortloom: failed saving theme preference: $e');
      }
    }
  }

  // ---- Entry CRUD (Firestore vs Local Guest) ----

  Future<void> saveEntry(EntryModel entry) async {
    if (_isGuest) {
      final isUpdate = entry.id.trim().isNotEmpty;
      final normalized = entry.copyWith(
        id: isUpdate ? entry.id : _guestStorage.nextLocalId(),
        language: EntryModel.sanitizeLanguage(entry.language),
        searchKey: EntryModel.buildSearchKey(entry.mainText, entry.subText),
        createdAt: isUpdate ? entry.createdAt : DateTime.now(),
      );

      final updated = List<EntryModel>.from(_allEntries);
      if (isUpdate) {
        final idx = updated.indexWhere((e) => e.id == normalized.id);
        if (idx >= 0) {
          updated[idx] = normalized;
        } else {
          updated.insert(0, normalized);
        }
      } else {
        updated.insert(0, normalized);
      }

      updated.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _allEntries = updated;
      _invalidateAllCaches();
      _safeNotify();
      await _guestStorage.persistEntries(_prefs, updated);
      return;
    }

    await _firebase.saveEntry(entry);
  }

  Future<void> deleteEntry(String id) async {
    if (_isGuest) {
      final updated = _allEntries.where((e) => e.id != id).toList();
      _allEntries = updated;
      _invalidateAllCaches();
      _safeNotify();
      await _guestStorage.persistEntries(_prefs, updated);
      return;
    }

    await _firebase.deleteEntry(id);
  }

  @override
  void dispose() {
    _disposed = true;
    _authSub?.cancel();
    _entriesSub?.cancel();
    super.dispose();
  }
}

/// Convenience non-listening provider accessor.
AppProvider appProviderOf(BuildContext context) =>
    Provider.of<AppProvider>(context, listen: false);
