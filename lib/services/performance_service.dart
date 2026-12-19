import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/athlete_profile_models.dart';
import 'auth_service.dart';

class PerformanceService {
  PerformanceService({AuthService? authService, FirebaseFirestore? firestore})
    : _auth = authService ?? AuthService(),
      _db = firestore ?? FirebaseFirestore.instance;

  final AuthService _auth;
  final FirebaseFirestore _db;

  static const String _athletesCollection = 'athletes';
  static const String _eventProfilesCollection = 'event_profiles';
  static const String _currentDocument = 'current';

  String _requireUid(String requestedUid) {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseException(
        plugin: 'firebase_auth',
        code: 'unauthenticated',
        message: 'Please sign in again to access event and performance data.',
      );
    }
    if (requestedUid.trim().isEmpty || requestedUid.trim() != user.uid) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
        message: 'You can only access your own event profile.',
      );
    }
    return user.uid;
  }

  DocumentReference<Map<String, dynamic>> _currentRef(String uid) {
    return _db
        .collection(_athletesCollection)
        .doc(uid)
        .collection(_eventProfilesCollection)
        .doc(_currentDocument);
  }

  Future<EventPerformanceProfile> savePerformance(
    EventPerformanceProfile profile,
  ) async {
    final uid = _requireUid(profile.uid);
    final docRef = _currentRef(uid);
    await docRef.set({
      'uid': uid,
      ...profile.toJson(),
      'status': 'completed',
      'is_draft': false,
      'updated_at': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    final existing = await docRef.get();
    if (!existing.exists) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'data-loss',
        message: 'The event profile could not be verified after saving.',
      );
    }

    return EventPerformanceProfile.fromJson({
      'id': _currentDocument,
      ...existing.data()!,
    });
  }

  Future<EventPerformanceProfile?> getLatestPerformance(String uid) async {
    final currentUid = _requireUid(uid);
    final nested = await _currentRef(currentUid).get();
    if (nested.exists) {
      return EventPerformanceProfile.fromJson({
        'id': _currentDocument,
        ...nested.data()!,
      });
    }

    // Backward-compatible read of existing top-level records.
    final legacy = await _db
        .collection('event_performance')
        .where('uid', isEqualTo: currentUid)
        .limit(1)
        .get();
    if (legacy.docs.isEmpty) return null;
    final doc = legacy.docs.first;
    return EventPerformanceProfile.fromJson({'id': doc.id, ...doc.data()});
  }
}
