import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/athlete_profile_models.dart';
import 'auth_service.dart';

class PerformanceService {
  PerformanceService({AuthService? authService, FirebaseFirestore? firestore})
    : _auth = authService ?? AuthService(),
      _firestoreOverride = firestore;

  final AuthService _auth;
  final FirebaseFirestore? _firestoreOverride;

  FirebaseFirestore get _db => _firestoreOverride ?? FirebaseFirestore.instance;

  static const String _athletesCollection = 'athletes';
  static const String _eventPerformanceCollection = 'event_performance';
  static const String _legacyEventProfilesCollection = 'event_profiles';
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
        .collection(_eventPerformanceCollection)
        .doc(_currentDocument);
  }

  DocumentReference<Map<String, dynamic>> _legacyNestedRef(String uid) {
    return _db
        .collection(_athletesCollection)
        .doc(uid)
        .collection(_legacyEventProfilesCollection)
        .doc(_currentDocument);
  }

  Future<EventPerformanceProfile> savePerformance(
    EventPerformanceProfile profile,
  ) async {
    final uid = _requireUid(profile.uid);
    await _auth.getIdToken(forceRefresh: false);

    final docRef = _currentRef(uid);
    DocumentSnapshot<Map<String, dynamic>>? existingBefore;
    try {
      existingBefore = await docRef.get();
    } catch (error) {
      debugPrint('Could not pre-read event profile before save: $error');
    }

    await docRef.set({
      'uid': uid,
      ...profile.toJson(),
      'status': 'completed',
      'is_draft': false,
      if (existingBefore != null && !existingBefore.exists)
        'created_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    final existing = await docRef.get();
    if (!existing.exists || existing.data() == null) {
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
    await _auth.getIdToken(forceRefresh: false);

    final primary = await _currentRef(currentUid).get();
    if (primary.exists && primary.data() != null) {
      return EventPerformanceProfile.fromJson({
        'id': _currentDocument,
        ...primary.data()!,
      });
    }

    // Backward-compatible read of previous nested `event_profiles/current`.
    try {
      final previousNested = await _legacyNestedRef(currentUid).get();
      if (previousNested.exists && previousNested.data() != null) {
        return EventPerformanceProfile.fromJson({
          'id': _currentDocument,
          ...previousNested.data()!,
        });
      }
    } catch (error) {
      debugPrint('Legacy nested event_profiles read skipped: $error');
    }

    // Backward-compatible read of existing top-level records.
    try {
      final legacy = await _db
          .collection('event_performance')
          .where('uid', isEqualTo: currentUid)
          .limit(1)
          .get();
      if (legacy.docs.isNotEmpty) {
        final doc = legacy.docs.first;
        return EventPerformanceProfile.fromJson({'id': doc.id, ...doc.data()});
      }
    } catch (error) {
      debugPrint('Legacy top-level event_performance read skipped: $error');
    }

    return null;
  }
}
