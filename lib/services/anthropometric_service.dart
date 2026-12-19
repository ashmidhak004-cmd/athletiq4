import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/athlete_profile_models.dart';
import 'auth_service.dart';

class AnthropometricService {
  AnthropometricService({
    AuthService? authService,
    FirebaseFirestore? firestore,
  }) : _auth = authService ?? AuthService(),
       _db = firestore ?? FirebaseFirestore.instance;

  final AuthService _auth;
  final FirebaseFirestore _db;

  static const String athletesCollection = 'athletes';
  static const String anthropometricCollection = 'anthropometric_profiles';
  static const String anthropometricHistoryCollection =
      'anthropometric_history';
  static const String currentDocument = 'current';

  DocumentReference<Map<String, dynamic>> _currentProfileRef(String uid) {
    return _db
        .collection(athletesCollection)
        .doc(uid)
        .collection(anthropometricCollection)
        .doc(currentDocument);
  }

  CollectionReference<Map<String, dynamic>> _historyRef(String uid) {
    return _db
        .collection(athletesCollection)
        .doc(uid)
        .collection(anthropometricHistoryCollection);
  }

  String _requireAuthenticatedUid({String? requestedUid}) {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseException(
        plugin: 'firebase_auth',
        code: 'unauthenticated',
        message: 'You must be signed in to save or view anthropometric measurements.',
      );
    }

    if (requestedUid != null &&
        requestedUid.trim().isNotEmpty &&
        requestedUid.trim() != user.uid) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
        message: 'You can only access anthropometric measurements for your own account.',
      );
    }
    return user.uid;
  }

  Future<AnthropometricProfile> saveProfile(
    AnthropometricProfile profile,
  ) async {
    final currentUid = _requireAuthenticatedUid(requestedUid: profile.uid);
    await _auth.getIdToken(forceRefresh: false);

    final bmi = AnthropometricProfile.calculateBmi(
      profile.weightKg,
      profile.heightCm,
    );
    final docRef = _currentProfileRef(currentUid);

    final existing = await docRef.get();
    final payload = <String, dynamic>{
      'uid': currentUid,
      ...profile.toJson(),
      'status': profile.isDraft ? 'draft' : 'completed',
      'bmi': bmi,
      if (!existing.exists) 'created_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    };

    final batch = _db.batch();
    batch.set(docRef, payload, SetOptions(merge: true));

    if (!profile.isDraft) {
      batch.set(_historyRef(currentUid).doc(), {
        'uid': currentUid,
        ...profile.toJson(),
        'status': 'completed',
        'bmi': bmi,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();

    final saved = await docRef.get();
    if (!saved.exists) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'data-loss',
        message: 'The anthropometric measurements were not found after saving.',
      );
    }

    return AnthropometricProfile.fromJson({
      'id': currentDocument,
      ...saved.data()!,
    });
  }

  Future<AnthropometricProfile?> getLatestProfile(String uid) async {
    final currentUid = _requireAuthenticatedUid(requestedUid: uid);

    final nested = await _currentProfileRef(currentUid).get();
    if (nested.exists) {
      return AnthropometricProfile.fromJson({
        'id': currentDocument,
        ...nested.data()!,
      });
    }

    // Read-only compatibility for profiles already stored in the legacy collection.
    final legacy = await _db
        .collection('anthropometric_profiles')
        .where('uid', isEqualTo: currentUid)
        .limit(1)
        .get();
    if (legacy.docs.isEmpty) return null;
    final doc = legacy.docs.first;
    return AnthropometricProfile.fromJson({'id': doc.id, ...doc.data()});
  }

  Future<List<AnthropometricProfile>> getHistory(String uid) async {
    final currentUid = _requireAuthenticatedUid(requestedUid: uid);

    final snapshot = await _historyRef(currentUid)
        .orderBy('created_at', descending: true)
        .get();

    return snapshot.docs
        .map(
          (doc) =>
              AnthropometricProfile.fromJson({'id': doc.id, ...doc.data()}),
        )
        .toList();
  }
}
