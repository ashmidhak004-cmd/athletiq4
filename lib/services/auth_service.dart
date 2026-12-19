import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Starter service for Firebase Authentication in AthletiQ.
///
/// Prepared for user registration, login, password reset, and sign-out
/// without altering the current UI flow yet.
class AuthService {
  AuthService({FirebaseAuth? auth}) : _authOverride = auth;

  final FirebaseAuth? _authOverride;

  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;

  /// Stream of authentication state changes (signed-in or signed-out user).
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Returns the currently signed-in [User], or `null` if signed out.
  User? get currentUser => _auth.currentUser;

  /// Creates a new athlete account with [email] and [password].
  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
  }) {
    return _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Creates a new athlete account, optionally sets the display name,
  /// and returns the new Firebase Authentication UID.
  Future<String> createAccountWithEmail({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-creation-failed',
        message: 'Unable to retrieve user details after registration.',
      );
    }

    final trimmedName = fullName?.trim() ?? '';
    if (trimmedName.isNotEmpty) {
      try {
        await user.updateDisplayName(trimmedName);
      } catch (_) {
        // Non-fatal: fullName is also stored in Cloud Firestore.
      }
    }

    return user.uid;
  }

  /// Signs in an existing athlete with [email] and [password].
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Signs in an existing athlete with [email] and [password] and returns UID.
  Future<String> signInAndGetUid({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'Unable to retrieve signed-in user details.',
      );
    }
    return user.uid;
  }

  /// Returns the current authenticated user's display name, if available.
  String? get currentUserDisplayName => _auth.currentUser?.displayName;

  /// Returns the current authenticated user's email, if available.
  String? get currentUserEmail => _auth.currentUser?.email;

  /// Returns the current authenticated user's Firebase ID token, if signed in.
  Future<String?> getIdToken({bool forceRefresh = false}) async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return user.getIdToken(forceRefresh);
  }

  /// Sends a password reset link to [email].
  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  /// Signs out the current user.
  Future<void> signOut() {
    return _auth.signOut();
  }

  bool get isAuthenticated => currentUser != null;

  /// Configures persistent browser sessions. Android/iOS use Firebase's
  /// platform-native persistent session behavior automatically.
  Future<void> ensurePersistentSession() async {
    if (kIsWeb) {
      await _auth.setPersistence(Persistence.LOCAL);
    }
  }
}
