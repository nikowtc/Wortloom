import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:palabra/models/entry_model.dart';

/// Thin wrapper over Firebase Auth + Cloud Firestore for Palabra.
class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Ensure Firestore settings enable persistent cache so Windows and Android
  /// both store unlimited offline data (non-blocking local writes).
  Future<void> ensureFirestoreSettings() async {
    try {
      _firestore.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
    } catch (_) {
      // Platforms that reject persistence settings fail safely.
    }
  }

  /// Sign in with email/password (login only, no sign-up).
  Future<UserCredential> signIn(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> signOut() async => await _auth.signOut();

  /// Stream of all entries for the authenticated user, ordered by createdAt desc.
  /// All filtering (type / tag / search / date) happens in-memory in AppProvider.
  Stream<List<EntryModel>> entriesStream() {
    return _firestore
        .collection('entries')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => EntryModel.fromFirestore(doc.id, doc.data()))
              .toList();
        });
  }

  /// Create or update an entry. [entry.id] empty => create.
  Future<void> saveEntry(EntryModel entry) async {
    final doc = entry.id.isEmpty
        ? _firestore.collection('entries').doc()
        : _firestore.collection('entries').doc(entry.id);
    await doc.set(entry.copyWith(id: doc.id).toFirestore(), SetOptions(merge: true));
  }

  /// Delete an entry by id.
  Future<void> deleteEntry(String id) async {
    await _firestore.collection('entries').doc(id).delete();
  }
}
