import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:wortloom/l10n/app_strings.dart';
import 'package:wortloom/models/entry_model.dart';
import 'package:wortloom/models/language_model.dart';

/// Thin wrapper over Firebase Auth + Cloud Firestore for Wortloom.
///
/// All Firestore reads and writes are strictly scoped under `users/{uid}/entries`
/// so every authenticated user's notebook is completely isolated.
class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _settingsApplied = false;

  /// Ensure Firestore settings enable persistent cache so Windows and Android
  /// both store unlimited offline data (non-blocking local writes).
  Future<void> ensureFirestoreSettings() async {
    if (_settingsApplied) return;
    _settingsApplied = true;
    try {
      _firestore.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
    } catch (_) {
      // Platforms that reject persistence settings fail safely.
    }
  }

  /// Sign in with email/password.
  Future<UserCredential> signIn(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Create a new account with email/password and immediately send a verification email.
  Future<UserCredential> signUp(String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    try {
      await credential.user?.sendEmailVerification();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Wortloom: initial sendEmailVerification failed: $e');
      }
    }
    return credential;
  }

  /// Sends a verification email to the currently signed-in user.
  Future<void> sendVerificationEmail() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(code: 'user-not-found');
    }
    await user.sendEmailVerification();
  }

  /// Reloads the currently signed-in user from Firebase Auth and returns
  /// whether their email address has been verified.
  ///
  /// When verified, forces an ID token refresh so Cloud Firestore security rules
  /// immediately observe `request.auth.token.email_verified == true`.
  Future<bool> reloadUser() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    await user.reload();
    final refreshed = _auth.currentUser;
    if (refreshed != null && refreshed.emailVerified) {
      await refreshed.getIdToken(true);
      return true;
    }
    return refreshed?.emailVerified ?? false;
  }

  /// Sends a password reset email to [email].
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  /// Re-authenticates the current user with [password], then permanently
  /// deletes all entries under `users/{uid}/entries` (in Firestore batches) and
  /// finally deletes the Firebase Auth account.
  ///
  /// Re-authentication happens BEFORE any data is touched, so a wrong password,
  /// `requires-recent-login`, or a network failure never leaves the user with
  /// an existing account but deleted data.
  Future<void> deleteAccount(String password) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(code: 'user-not-found');
    }
    final email = user.email;
    if (email == null || email.isEmpty) {
      throw FirebaseAuthException(code: 'requires-recent-login');
    }

    // 1) Fresh credential check. Throws (wrong-password / invalid-credential /
    //    too-many-requests / network-request-failed ...) without side effects.
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: email, password: password),
    );

    final uid = user.uid;
    final entriesCol =
        _firestore.collection('users').doc(uid).collection('entries');
    final languagesCol =
        _firestore.collection('users').doc(uid).collection('languages');

    // 2) Batch-delete all documents under users/{uid}/entries and
    //    users/{uid}/languages (max 450 ops per batch to stay safely under
    //    Firestore's 500-write batch limit). Read from the server so items
    //    missing from the local cache are included.
    final entriesSnapshot =
        await entriesCol.get(const GetOptions(source: Source.server));
    final languagesSnapshot =
        await languagesCol.get(const GetOptions(source: Source.server));
    final allRefs = <DocumentReference<Map<String, dynamic>>>[
      for (final d in entriesSnapshot.docs) d.reference,
      for (final d in languagesSnapshot.docs) d.reference,
    ];
    const chunkSize = 450;
    for (var i = 0; i < allRefs.length; i += chunkSize) {
      final end = (i + chunkSize < allRefs.length) ? i + chunkSize : allRefs.length;
      final batch = _firestore.batch();
      for (var j = i; j < end; j++) {
        batch.delete(allRefs[j]);
      }
      await batch.commit();
    }

    // 3) Delete the Firebase Auth user account. (The app never writes a
    //    `users/{uid}` profile document, so there is nothing else to remove.)
    await user.delete();
  }

  /// Copies local guest entries into `users/{uid}/entries` of the currently
  /// signed-in user using server-only transactions.
  ///
  /// Because transactions never queue writes in Firestore's offline cache,
  /// offline calls fail cleanly without touching local guest data or letting
  /// unacknowledged entries be edited/deleted before local cleanup. Existing
  /// server documents are never overwritten, so retries never create duplicates
  /// or clobber edits.
  ///
  /// [onBatchCommitted] is invoked with the IDs of each chunk only after its
  /// transaction commits on the server. Returns the number of entries skipped
  /// because they exceed cloud limits or have an invalid document ID.
  Future<int> importGuestEntries(
    List<EntryModel> entries, {
    required Future<void> Function(Set<String> importedIds) onBatchCommitted,
    bool Function()? shouldContinue,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw StateError('Cannot import guest entries without an authenticated user.');
    }
    final collection = _firestore.collection('users').doc(uid).collection('entries');

    final importable = <EntryModel>[];
    var skippedCount = 0;
    for (final e in entries) {
      if (EntryModel.isValidCloudDocId(e.id) && e.fitsCloudLimits) {
        importable.add(e);
      } else {
        skippedCount++;
      }
    }

    const chunkSize = 50;
    for (var i = 0; i < importable.length; i += chunkSize) {
      if (_auth.currentUser?.uid != uid) break;
      if (shouldContinue != null && !shouldContinue()) break;

      final end = (i + chunkSize < importable.length) ? i + chunkSize : importable.length;
      final chunk = importable.sublist(i, end);

      final committedIds = await _firestore.runTransaction<Set<String>>(
        (tx) async {
          // Firestore requires all reads before any writes in a transaction.
          final missing = <EntryModel>[];
          for (final e in chunk) {
            final snap = await tx.get(collection.doc(e.id));
            if (!snap.exists) {
              missing.add(e);
            }
          }
          for (final e in missing) {
            final data = e
                .copyWith(searchKey: EntryModel.buildSearchKey(e.mainText, e.subText))
                .toFirestore(isUpdate: true);
            data['createdAt'] = Timestamp.fromDate(e.createdAt);
            tx.set(collection.doc(e.id), data);
          }
          return chunk.map((e) => e.id).toSet();
        },
        timeout: const Duration(seconds: 15),
      );
      await onBatchCommitted(committedIds);
    }

    return skippedCount;
  }

  /// Maps FirebaseAuthException codes to localized, user-friendly messages.
  static String formatAuthError(Object error, AppStrings s) {
    if (error is FirebaseAuthException) {
      return s.authError(error.code);
    }
    return s.authUnexpectedError;
  }

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> signOut() async => await _auth.signOut();

  /// Returns the authenticated user's isolated entries collection: `users/{uid}/entries`.
  CollectionReference<Map<String, dynamic>>? _userEntriesCollection() {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) return null;
    return _firestore.collection('users').doc(uid).collection('entries');
  }

  /// Returns the authenticated user's isolated languages collection: `users/{uid}/languages`.
  CollectionReference<Map<String, dynamic>>? _userLanguagesCollection() {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) return null;
    return _firestore.collection('users').doc(uid).collection('languages');
  }

  /// Stream of all configured study languages (`users/{uid}/languages`),
  /// ordered by [StudyLanguage.sortOrder] ascending.
  Stream<List<StudyLanguage>> languagesStream() {
    final collection = _userLanguagesCollection();
    if (collection == null) {
      return Stream<List<StudyLanguage>>.value(const <StudyLanguage>[]);
    }
    return collection
        .orderBy('sortOrder')
        .snapshots()
        .map((snapshot) {
          final languages = <StudyLanguage>[];
          for (final doc in snapshot.docs) {
            try {
              languages.add(StudyLanguage.fromFirestore(doc.id, doc.data()));
            } catch (e) {
              if (kDebugMode) {
                debugPrint('Wortloom: skipped malformed language ${doc.id}: $e');
              }
            }
          }
          return languages;
        });
  }

  /// Creates or updates a user-configured language notebook.
  Future<void> saveLanguage(StudyLanguage language) async {
    final collection = _userLanguagesCollection();
    if (collection == null) {
      throw StateError('Cannot save language to Firestore without an authenticated user.');
    }
    final writeFuture = collection
        .doc(language.code)
        .set(language.toFirestore(), SetOptions(merge: true));
    try {
      await writeFuture.timeout(const Duration(seconds: 4));
    } on TimeoutException {
      unawaited(
        writeFuture.catchError((Object e) {
          if (kDebugMode) {
            debugPrint('Wortloom: deferred saveLanguage sync failed: $e');
          }
        }),
      );
    }
  }

  /// Deletes a language notebook and, when [deleteEntries] is true, deletes all
  /// entries belonging to [code] in Firestore batches.
  Future<void> deleteLanguage(String code, {bool deleteEntries = false}) async {
    final langCol = _userLanguagesCollection();
    final entriesCol = _userEntriesCollection();
    if (langCol == null || entriesCol == null) return;

    final clean = code.trim().toLowerCase();
    if (clean.isEmpty) return;

    if (deleteEntries) {
      final snap = await entriesCol.where('language', isEqualTo: clean).get();
      final docs = snap.docs;
      const chunkSize = 450;
      for (var i = 0; i < docs.length; i += chunkSize) {
        final end = (i + chunkSize < docs.length) ? i + chunkSize : docs.length;
        final batch = _firestore.batch();
        for (var j = i; j < end; j++) {
          batch.delete(docs[j].reference);
        }
        await batch.commit();
      }
    }

    final deleteFuture = langCol.doc(clean).delete();
    try {
      await deleteFuture.timeout(const Duration(seconds: 4));
    } on TimeoutException {
      unawaited(
        deleteFuture.catchError((Object e) {
          if (kDebugMode) {
            debugPrint('Wortloom: deferred deleteLanguage sync failed: $e');
          }
        }),
      );
    }
  }

  /// Copies local guest language notebooks into `users/{uid}/languages` without
  /// overwriting existing cloud configurations.
  Future<void> importGuestLanguages(List<StudyLanguage> languages) async {
    final collection = _userLanguagesCollection();
    if (collection == null || languages.isEmpty) return;

    for (final lang in languages) {
      if (!lang.fitsCloudLimits) continue;
      final docRef = collection.doc(lang.code);
      try {
        await _firestore.runTransaction<void>(
          (tx) async {
            final snap = await tx.get(docRef);
            if (!snap.exists) {
              tx.set(docRef, lang.toFirestore());
            }
          },
          timeout: const Duration(seconds: 10),
        );
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Wortloom: skipped guest language import (${lang.code}): $e');
        }
      }
    }
  }

  /// Stream of all entries for the authenticated user (`users/{uid}/entries`),
  /// ordered by createdAt desc. All filtering happens in-memory in [AppProvider].
  Stream<List<EntryModel>> entriesStream() {
    final collection = _userEntriesCollection();
    if (collection == null) {
      return Stream<List<EntryModel>>.value(const <EntryModel>[]);
    }
    return collection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          final entries = <EntryModel>[];
          for (final doc in snapshot.docs) {
            try {
              entries.add(EntryModel.fromFirestore(doc.id, doc.data()));
            } catch (e) {
              if (kDebugMode) {
                debugPrint('Wortloom: skipped malformed entry ${doc.id}: $e');
              }
            }
          }
          return entries;
        });
  }

  /// Create or update an entry under `users/{uid}/entries`. [entry.id] empty => create.
  ///
  /// Uses a bounded server-ack wait so offline writes persist immediately in
  /// Firestore's local cache without blocking the UI indefinitely.
  Future<void> saveEntry(EntryModel entry) async {
    final collection = _userEntriesCollection();
    if (collection == null) {
      throw StateError('Cannot save entry to Firestore without an authenticated user.');
    }

    final isUpdate = entry.id.trim().isNotEmpty;
    final doc = isUpdate ? collection.doc(entry.id) : collection.doc();

    final normalized = entry.copyWith(
      id: doc.id,
      searchKey: EntryModel.buildSearchKey(entry.mainText, entry.subText),
    );

    final writeFuture = doc.set(
      normalized.toFirestore(isUpdate: isUpdate),
      SetOptions(merge: true),
    );

    try {
      await writeFuture.timeout(const Duration(seconds: 4));
    } on TimeoutException {
      // Write is queued in Firestore's persistent offline cache and will sync
      // automatically when connectivity resumes.
      unawaited(
        writeFuture.catchError((Object e) {
          if (kDebugMode) {
            debugPrint('Wortloom: deferred saveEntry sync failed: $e');
          }
        }),
      );
    }
  }

  /// Delete an entry by id under `users/{uid}/entries`.
  Future<void> deleteEntry(String id) async {
    final collection = _userEntriesCollection();
    if (collection == null) return;

    final trimmed = id.trim();
    if (trimmed.isEmpty) return;

    final deleteFuture = collection.doc(trimmed).delete();
    try {
      await deleteFuture.timeout(const Duration(seconds: 4));
    } on TimeoutException {
      unawaited(
        deleteFuture.catchError((Object e) {
          if (kDebugMode) {
            debugPrint('Wortloom: deferred deleteEntry sync failed: $e');
          }
        }),
      );
    }
  }
}
