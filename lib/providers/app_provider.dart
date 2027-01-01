import 'dart:async';
import 'dart:collection';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:wortloom/l10n/app_strings.dart';
import 'package:wortloom/models/entry_model.dart';
import 'package:wortloom/models/language_model.dart';
import 'package:wortloom/services/firebase_service.dart';
import 'package:wortloom/services/guest_storage_service.dart';
import 'package:wortloom/theme/app_theme.dart';
import 'package:wortloom/utils/date_locale_loader.dart';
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
  final Map<String, int> countsByLanguage;
  final int activeLanguageTotal;
  final int activeWords;
  final int activeGrammar;
  final int activeSentences;
  final int todayCount;

  const EntryStats({
    this.totalAll = 0,
    this.totalWordsAll = 0,
    this.countsByLanguage = const {},
    this.activeLanguageTotal = 0,
    this.activeWords = 0,
    this.activeGrammar = 0,
    this.activeSentences = 0,
    this.todayCount = 0,
  });

  int countForLanguage(String code) => countsByLanguage[code] ?? 0;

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
/// - **Authenticated (Firebase)**: streams `users/{uid}/entries` and
///   `users/{uid}/languages` from Cloud Firestore.
/// - **Guest mode (Local)**: stores entries and language notebooks as JSON in
///   [SharedPreferences] with zero Firestore calls.
///
/// All language / category / tag / search / date filtering is performed in-memory
/// with memoized caches so switching is instantaneous.
class AppProvider extends ChangeNotifier {
  AppProvider(
    this._firebase, {
    GuestStorageService? guestStorage,
    SharedPreferences? initialPrefs,
  })  : _guestStorage = guestStorage ?? GuestStorageService.instance,
        _prefs = initialPrefs {
    _hydratePrefsSync();
    _init();
  }

  final FirebaseService _firebase;
  final GuestStorageService _guestStorage;

  SharedPreferences? _prefs;
  bool _disposed = false;
  String? _activeUid;

  // Lazily constructed & cached ThemeData instances so startup only builds
  // the active theme and non-theme notifyListeners() never rebuilds ThemeData.
  ThemeData? _lightTheme;
  ThemeData? _darkTheme;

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

  // ---- Entries & Languages ----
  List<EntryModel> _allEntries = const [];
  List<EntryModel> get allEntries => UnmodifiableListView<EntryModel>(_allEntries);

  List<StudyLanguage> _configuredLanguages = const [];
  List<StudyLanguage>? _cachedLanguages;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<List<EntryModel>>? _entriesSub;
  StreamSubscription<List<StudyLanguage>>? _languagesSub;

  // ---- Filters ----
  String _activeType = 'word'; // 'word' | 'grammar' | 'sentence'
  String get activeType => _activeType;

  final Set<String> _activeTags = <String>{};
  Set<String> _activeTagsSnapshot = const <String>{};
  Set<String> get activeTags => _activeTagsSnapshot;

  void _refreshActiveTagsSnapshot() {
    _activeTagsSnapshot = _activeTags.isEmpty
        ? const <String>{}
        : Set<String>.unmodifiable(_activeTags);
  }

  String _query = '';
  String get query => _query;

  // ---- Date filter state ----
  DateFilterMode _dateFilterMode = DateFilterMode.none;
  DateTime? _primaryDate; // normalized to DateTime(year, month, day)
  DateTime? _secondaryDate; // used only for range

  DateFilterMode get dateFilterMode => _dateFilterMode;
  DateTime? get primaryDate => _primaryDate;
  DateTime? get secondaryDate => _secondaryDate;

  // ---- Active Study Language ('' when user has not added any language yet) ----
  String _language = '';
  String? _preferredLanguageCode;
  String get language => _language;

  // ---- App UI Language (10 supported locales via AppLocale) ----
  String _uiLocale = 'tr';
  String get uiLocale => _uiLocale;
  Locale get materialLocale => AppLocale.fromCode(_uiLocale).materialLocale;

  // ---- Theme (defaults to dark Warm Charcoal to match web splash without flash) ----
  bool _themeDark = true;
  bool get themeDark => _themeDark;
  ThemeData get theme => _themeDark
      ? (_darkTheme ??= AppTheme.darkTheme())
      : (_lightTheme ??= AppTheme.lightTheme());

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
    _cachedLanguages = null;
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  /// All available study languages: explicitly configured notebooks plus any
  /// language codes discovered from existing entries (backwards compatibility).
  List<StudyLanguage> get languages {
    if (_cachedLanguages != null) return _cachedLanguages!;

    final result = List<StudyLanguage>.from(_configuredLanguages);
    result.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final knownCodes = result.map((l) => l.code).toSet();

    // Auto-discover languages from existing entries so legacy data is never lost.
    final strings = AppStrings.fromCode(_uiLocale);
    var nextOrder = result.isEmpty ? 0 : result.last.sortOrder + 1;
    final discoveredCodes = <String>{};
    for (final e in _allEntries) {
      final code = StudyLanguage.sanitizeCode(e.language);
      if (!knownCodes.contains(code) && discoveredCodes.add(code)) {
        result.add(
          LanguagePresets.fallbackForCode(
            code,
            nameOverride: strings.studyLanguageName(code),
            sortOrder: nextOrder++,
          ),
        );
      }
    }

    _cachedLanguages = List<StudyLanguage>.unmodifiable(result);
    return _cachedLanguages!;
  }

  bool get hasLanguages => languages.isNotEmpty;

  StudyLanguage? get activeLanguage {
    if (_language.isEmpty) return null;
    for (final lang in languages) {
      if (lang.code == _language) return lang;
    }
    return languages.isNotEmpty ? languages.first : null;
  }

  StudyLanguage? languageByCode(String code) {
    final lower = code.trim().toLowerCase();
    for (final lang in languages) {
      if (lang.code == lower) return lang;
    }
    return null;
  }

  void _reconcileActiveLanguage() {
    final available = languages;
    if (available.isEmpty) {
      _language = '';
      return;
    }
    final codes = available.map((l) => l.code).toSet();
    if (_language.isNotEmpty && codes.contains(_language)) {
      return;
    }
    if (_preferredLanguageCode != null &&
        codes.contains(_preferredLanguageCode)) {
      _language = _preferredLanguageCode!;
    } else {
      _language = available.first.code;
    }
  }

  /// Lightweight summary counts across all languages and active categories.
  EntryStats get stats {
    if (_cachedStats != null) return _cachedStats!;

    final now = DateTime.now();
    final todayYear = now.year;
    final todayMonth = now.month;
    final todayDay = now.day;

    var totalWordsAll = 0;
    final byLanguage = <String, int>{};
    var activeWords = 0;
    var activeGrammar = 0;
    var activeSentences = 0;
    var todayCount = 0;

    for (final e in _allEntries) {
      if (e.type == 'word') totalWordsAll++;

      final langCode = StudyLanguage.sanitizeCode(e.language);
      byLanguage[langCode] = (byLanguage[langCode] ?? 0) + 1;

      if (e.createdAt.year == todayYear &&
          e.createdAt.month == todayMonth &&
          e.createdAt.day == todayDay) {
        todayCount++;
      }

      if (langCode == _language) {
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
      countsByLanguage: Map<String, int>.unmodifiable(byLanguage),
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
    if (_language.isEmpty) {
      _cachedFiltered = const [];
      return _cachedFiltered!;
    }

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

      // Accent/umlaut-insensitive search against pre-normalized searchKey and cached normalizedTags
      if (normalizedQuery.isNotEmpty) {
        final inKey = e.searchKey.contains(normalizedQuery);
        final inTags = !inKey &&
            e.normalizedTags.any((t) => t.contains(normalizedQuery));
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
    if (_language.isEmpty) {
      _cachedActiveTabTags = const [];
      return _cachedActiveTabTags!;
    }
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

  /// Hydrates theme, UI locale, preferred language, and guest session
  /// synchronously when [SharedPreferences] was preloaded in `main()`.
  void _hydratePrefsSync() {
    final prefs = _prefs;
    if (prefs == null) return;
    _themeDark = prefs.getBool('theme_dark') ?? true;
    final savedLang = prefs.getString('app_language');
    if (savedLang != null && StudyLanguage.isValidCode(savedLang)) {
      _preferredLanguageCode = savedLang.trim().toLowerCase();
    }
    final savedUiLocale = prefs.getString('ui_locale');
    _uiLocale = AppLocale.isSupported(savedUiLocale)
        ? savedUiLocale!.trim().toLowerCase()
        : 'tr';

    final savedGuestMode = prefs.getBool('palabra_guest_mode') ?? false;
    if (savedGuestMode && _firebase.currentUser == null) {
      _isGuest = true;
      _isAuthenticated = false;
      _isEmailVerified = false;
      _userEmail = null;
      _syncErrorKind = null;
      _allEntries = _guestStorage.loadEntries(prefs);
      _configuredLanguages = _guestStorage.loadLanguages(prefs);
      _invalidateAllCaches();
      _reconcileActiveLanguage();
      _isLoading = false;
    }
  }

  /// Clears all user-scoped in-memory data, active filters, and session-bound
  /// language preference so no data leaks across sign-out or account switches.
  void _resetWorkspaceSessionState({bool clearPreferredLang = true}) {
    _allEntries = const [];
    _configuredLanguages = const [];
    _language = '';
    _activeType = 'word';
    _query = '';
    if (_activeTags.isNotEmpty) {
      _activeTags.clear();
      _refreshActiveTagsSnapshot();
    }
    _dateFilterMode = DateFilterMode.none;
    _primaryDate = null;
    _secondaryDate = null;
    _syncErrorKind = null;
    _guestImportSkippedCount = 0;
    if (clearPreferredLang) {
      _preferredLanguageCode = null;
      _prefs?.remove('app_language');
    }
    _invalidateAllCaches();
  }

  Future<void> _init() async {
    var savedGuestMode = false;
    if (_prefs == null) {
      try {
        _prefs = await SharedPreferences.getInstance();
        _themeDark = _prefs?.getBool('theme_dark') ?? true;
        final savedLang = _prefs?.getString('app_language');
        if (savedLang != null && StudyLanguage.isValidCode(savedLang)) {
          _preferredLanguageCode = savedLang.trim().toLowerCase();
        }
        final savedUiLocale = _prefs?.getString('ui_locale');
        _uiLocale = AppLocale.isSupported(savedUiLocale)
            ? savedUiLocale!.trim().toLowerCase()
            : 'tr';
        savedGuestMode = await _guestStorage.isGuestModeActive(_prefs);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Wortloom: SharedPreferences unavailable: $e');
        }
      }
    } else {
      savedGuestMode = await _guestStorage.isGuestModeActive(_prefs);
    }

    if (_disposed) return;

    // Ensure active UI locale date symbols are loaded even if AppProvider was
    // created outside main() (e.g. in tests).
    unawaited(DateLocaleLoader.ensureLoaded(AppLocale.fromCode(_uiLocale)));

    // If user previously entered Guest mode, restore immediately without touching Firestore.
    if (savedGuestMode && _firebase.currentUser == null && !_isGuest) {
      _isGuest = true;
      _isAuthenticated = false;
      _isEmailVerified = false;
      _userEmail = null;
      _syncErrorKind = null;
      _allEntries = _guestStorage.loadEntries(_prefs);
      _configuredLanguages = _guestStorage.loadLanguages(_prefs);
      _invalidateAllCaches();
      _reconcileActiveLanguage();
      _isLoading = false;
      _safeNotify();
    }

    _authSub = _firebase.authStateChanges.listen(
      (user) async {
        if (user != null) {
          final switchingAccount =
              _activeUid != null && _activeUid != user.uid;
          final leavingGuest = _isGuest;

          // Real Firebase sign-in supersedes guest mode.
          if (_isGuest) {
            _isGuest = false;
            await _guestStorage.setGuestModeActive(_prefs, false);
          }

          if (switchingAccount || leavingGuest) {
            await _cancelWorkspaceStreams();
            _resetWorkspaceSessionState(clearPreferredLang: switchingAccount);
          }

          _activeUid = user.uid;
          _isAuthenticated = true;
          _isEmailVerified = user.emailVerified;
          _userEmail = user.email;
          _syncErrorKind = null;

          if (_isEmailVerified) {
            await _firebase.ensureFirestoreSettings();
            if (_disposed) return;
            _listenWorkspace();
            unawaited(_importGuestDataIfAny());
          } else {
            await _cancelWorkspaceStreams();
            _resetWorkspaceSessionState(clearPreferredLang: false);
            _reconcileActiveLanguage();
          }

          _isLoading = false;
          _safeNotify();
        } else {
          await _cancelWorkspaceStreams();
          final hadAuthSession = _activeUid != null || _isAuthenticated;
          _activeUid = null;
          _isAuthenticated = false;
          _isEmailVerified = false;
          _userEmail = null;

          if (_isGuest) {
            _syncErrorKind = null;
            _guestImportSkippedCount = 0;
            _allEntries = _guestStorage.loadEntries(_prefs);
            _configuredLanguages = _guestStorage.loadLanguages(_prefs);
            _invalidateAllCaches();
          } else {
            _resetWorkspaceSessionState(clearPreferredLang: hadAuthSession);
          }
          _reconcileActiveLanguage();
          _isLoading = false;
          _safeNotify();
        }
      },
      onError: (Object error) {
        if (kDebugMode) {
          debugPrint('Wortloom: authStateChanges error: $error');
        }
        _activeUid = null;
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

  Future<void> _cancelWorkspaceStreams() async {
    await _entriesSub?.cancel();
    _entriesSub = null;
    await _languagesSub?.cancel();
    _languagesSub = null;
  }

  void _listenWorkspace() {
    if (_isGuest || !_isEmailVerified) return;
    _entriesSub?.cancel();
    _languagesSub?.cancel();

    _entriesSub = _firebase.entriesStream().listen(
      (entries) {
        _allEntries = entries;
        _syncErrorKind = null;
        _invalidateAllCaches();
        _reconcileActiveLanguage();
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

    _languagesSub = _firebase.languagesStream().listen(
      (langs) {
        _configuredLanguages = langs;
        _invalidateAllCaches();
        _reconcileActiveLanguage();
        _safeNotify();
      },
      onError: (Object error) {
        if (kDebugMode) {
          debugPrint('Wortloom: languagesStream error: $error');
        }
        // Keep operating gracefully with auto-discovered languages from entries
        // even if Firestore rules haven't been updated yet.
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
      _listenWorkspace();
      unawaited(_importGuestDataIfAny());
      _safeNotify();
    }
    return verified;
  }

  bool _guestImportRunning = false;

  /// Moves language notebooks and entries created in guest mode into the verified account.
  Future<void> _importGuestDataIfAny() async {
    if (_guestImportRunning || _isGuest || !_isEmailVerified) return;
    final uid = _firebase.currentUser?.uid;
    if (uid == null || uid.isEmpty) return;

    final pendingLangs = _guestStorage.loadLanguages(_prefs);
    final pendingEntries = _guestStorage.loadEntries(_prefs);
    if (pendingLangs.isEmpty && pendingEntries.isEmpty) return;

    _guestImportRunning = true;
    try {
      if (pendingLangs.isNotEmpty) {
        await _firebase.importGuestLanguages(pendingLangs);
        await _guestStorage.persistLanguages(_prefs, const []);
      }

      if (pendingEntries.isNotEmpty) {
        final skipped = await _firebase.importGuestEntries(
          pendingEntries,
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
              _reconcileActiveLanguage();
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
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Wortloom: guest import failed (${e.runtimeType}); local copies kept.');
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
  /// entries and language notebooks in Firestore and removes the Firebase Auth account.
  Future<void> deleteAccount(String password) async {
    if (_isGuest || !_isAuthenticated) return;
    await _cancelWorkspaceStreams();
    try {
      await _firebase.deleteAccount(password);
      _activeUid = null;
      _isAuthenticated = false;
      _isEmailVerified = false;
      _userEmail = null;
      _resetWorkspaceSessionState(clearPreferredLang: true);
      _safeNotify();
    } catch (_) {
      if (!_disposed && _firebase.currentUser != null && _isEmailVerified) {
        _listenWorkspace();
      }
      rethrow;
    }
  }

  /// Enters offline Guest mode backed purely by local device JSON storage.
  /// Makes zero Firestore requests.
  Future<void> enterGuestMode() async {
    await _cancelWorkspaceStreams();
    _activeUid = null;
    _isGuest = true;
    _isAuthenticated = false;
    _isEmailVerified = false;
    _userEmail = null;
    _resetWorkspaceSessionState(clearPreferredLang: false);
    _allEntries = _guestStorage.loadEntries(_prefs);
    _configuredLanguages = _guestStorage.loadLanguages(_prefs);
    _invalidateAllCaches();
    _reconcileActiveLanguage();
    await _guestStorage.setGuestModeActive(_prefs, true);
    _safeNotify();
  }

  Future<void> signOut() async {
    _isLoading = true;
    _safeNotify();
    try {
      await _cancelWorkspaceStreams();

      if (_isGuest) {
        _isGuest = false;
        await _guestStorage.setGuestModeActive(_prefs, false);
        _resetWorkspaceSessionState(clearPreferredLang: true);
      } else {
        await _firebase.signOut();
        _activeUid = null;
        _isAuthenticated = false;
        _isEmailVerified = false;
        _userEmail = null;
        _resetWorkspaceSessionState(clearPreferredLang: true);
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

  // ---- Language Notebook CRUD ----

  Future<void> addLanguage(StudyLanguage lang) async {
    final cleanCode = StudyLanguage.sanitizeCode(lang.code, fallback: StudyLanguage.slugify(lang.name));
    final current = List<StudyLanguage>.from(languages);
    final nextOrder = current.isEmpty ? 0 : current.last.sortOrder + 1;
    final normalized = lang.copyWith(
      code: cleanCode,
      name: lang.name.trim(),
      shortCode: StudyLanguage.sanitizeShortCode(lang.shortCode, cleanCode),
      sortOrder: nextOrder,
    );

    final updated = List<StudyLanguage>.from(_configuredLanguages)
      ..removeWhere((l) => l.code == normalized.code)
      ..add(normalized);
    updated.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    _configuredLanguages = updated;
    _language = normalized.code;
    _preferredLanguageCode = normalized.code;
    if (_activeTags.isNotEmpty) {
      _activeTags.clear();
      _refreshActiveTagsSnapshot();
    }
    _prefs?.setString('app_language', normalized.code);
    _invalidateAllCaches();
    _safeNotify();

    if (_isGuest) {
      await _guestStorage.persistLanguages(_prefs, updated);
    } else {
      await _firebase.saveLanguage(normalized);
    }
  }

  Future<void> updateLanguage(StudyLanguage lang) async {
    final normalized = lang.copyWith(
      name: lang.name.trim(),
      shortCode: StudyLanguage.sanitizeShortCode(lang.shortCode, lang.code),
    );

    final updated = List<StudyLanguage>.from(_configuredLanguages);
    final idx = updated.indexWhere((l) => l.code == normalized.code);
    if (idx >= 0) {
      updated[idx] = normalized;
    } else {
      // Previously auto-discovered legacy language: now explicitly persisted.
      updated.add(normalized);
    }
    updated.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    _configuredLanguages = updated;
    _invalidateAllCaches();
    _safeNotify();

    if (_isGuest) {
      await _guestStorage.persistLanguages(_prefs, updated);
    } else {
      await _firebase.saveLanguage(normalized);
    }
  }

  /// Removes language notebook [code] and permanently deletes any entries
  /// belonging to that language.
  Future<void> deleteLanguage(String code) async {
    final clean = code.trim().toLowerCase();
    if (clean.isEmpty) return;

    final hasEntries = _allEntries.any((e) => e.language == clean);

    if (_isGuest) {
      final updatedLangs =
          _configuredLanguages.where((l) => l.code != clean).toList();
      final updatedEntries =
          _allEntries.where((e) => e.language != clean).toList();
      _configuredLanguages = updatedLangs;
      _allEntries = updatedEntries;
      if (_language == clean) {
        _language = '';
        if (_activeTags.isNotEmpty) {
          _activeTags.clear();
          _refreshActiveTagsSnapshot();
        }
      }
      _invalidateAllCaches();
      _reconcileActiveLanguage();
      if (_language.isNotEmpty) {
        _preferredLanguageCode = _language;
        _prefs?.setString('app_language', _language);
      } else {
        _preferredLanguageCode = null;
        _prefs?.remove('app_language');
      }
      _safeNotify();
      await _guestStorage.persistLanguages(_prefs, updatedLangs);
      if (hasEntries) {
        await _guestStorage.persistEntries(_prefs, updatedEntries);
      }
      return;
    }

    await _firebase.deleteLanguage(clean, deleteEntries: hasEntries);
    _configuredLanguages =
        _configuredLanguages.where((l) => l.code != clean).toList();
    if (hasEntries) {
      _allEntries = _allEntries.where((e) => e.language != clean).toList();
    }
    if (_language == clean) {
      _language = '';
      if (_activeTags.isNotEmpty) {
        _activeTags.clear();
        _refreshActiveTagsSnapshot();
      }
    }
    _invalidateAllCaches();
    _reconcileActiveLanguage();
    if (_language.isNotEmpty) {
      _preferredLanguageCode = _language;
      _prefs?.setString('app_language', _language);
    } else {
      _preferredLanguageCode = null;
      _prefs?.remove('app_language');
    }
    _safeNotify();
  }

  // ---- Preferences ----

  /// Sets the UI localization to any of the 10 supported [AppLocale] codes.
  /// Lazily loads `intl` date formatting symbols before notifying listeners.
  Future<void> setUiLocale(String code) async {
    final normalized = code.trim().toLowerCase();
    if (_uiLocale == normalized || !AppLocale.isSupported(normalized)) return;
    await DateLocaleLoader.ensureLoaded(AppLocale.fromCode(normalized));
    if (_disposed) return;
    _uiLocale = normalized;
    _cachedLanguages = null; // refresh fallback localized names if any
    _safeNotify();
    try {
      await _prefs?.setString('ui_locale', normalized);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Wortloom: failed saving ui_locale: $e');
      }
    }
  }

  /// Persist the selected study language and refresh the workspace.
  void setLanguage(String lang) {
    final clean = lang.trim().toLowerCase();
    if (_language == clean || !StudyLanguage.isValidCode(clean)) return;
    if (!languages.any((l) => l.code == clean)) return;
    _language = clean;
    _preferredLanguageCode = clean;
    if (_activeTags.isNotEmpty) {
      _activeTags.clear();
      _refreshActiveTagsSnapshot();
    }
    _prefs?.setString('app_language', clean);
    _cachedFiltered = null;
    _cachedActiveTabTags = null;
    _cachedStats = null;
    _safeNotify();
  }

  void setType(String type) {
    if (_activeType == type) return;
    if (type != 'word' && type != 'grammar' && type != 'sentence') return;
    _activeType = type;
    if (_activeTags.isNotEmpty) {
      _activeTags.clear();
      _refreshActiveTagsSnapshot();
    }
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
    _refreshActiveTagsSnapshot();
    _invalidateFilterCache();
    _safeNotify();
  }

  void clearTags() {
    if (_activeTags.isEmpty) return;
    _activeTags.clear();
    _refreshActiveTagsSnapshot();
    _invalidateFilterCache();
    _safeNotify();
  }

  void setQuery(String q) {
    final bounded = q.length > 200 ? q.substring(0, 200) : q;
    if (_query == bounded) return;
    _query = bounded;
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
      _refreshActiveTagsSnapshot();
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
      _reconcileActiveLanguage();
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
    _languagesSub?.cancel();
    super.dispose();
  }
}

/// Convenience non-listening provider accessor.
AppProvider appProviderOf(BuildContext context) =>
    Provider.of<AppProvider>(context, listen: false);
