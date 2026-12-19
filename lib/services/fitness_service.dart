import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/athlete_profile_models.dart';
import 'auth_service.dart';

class FitnessService {
  FitnessService({AuthService? authService, FirebaseFirestore? firestore})
    : _auth = authService ?? AuthService(),
      _db = firestore ?? FirebaseFirestore.instance;

  final AuthService _auth;
  final FirebaseFirestore _db;

  static const String _athletesCollection = 'athletes';
  static const String _fitnessCollection = 'fitness_assessments';

  String _requireUid(String requestedUid) {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseException(
        plugin: 'firebase_auth',
        code: 'unauthenticated',
        message: 'Please sign in again to access fitness assessments.',
      );
    }
    if (requestedUid.trim().isEmpty || requestedUid.trim() != user.uid) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
        message: 'You can only access your own fitness assessments.',
      );
    }
    return user.uid;
  }

  CollectionReference<Map<String, dynamic>> _nestedCollection(String uid) {
    return _db
        .collection(_athletesCollection)
        .doc(uid)
        .collection(_fitnessCollection);
  }

  String _categoryDocumentId(String category) {
    return category
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }

  Future<FitnessAssessmentRecord> saveAssessment(
    FitnessAssessmentRecord record,
  ) async {
    final uid = _requireUid(record.uid);
    final id = record.id.isNotEmpty
        ? record.id
        : _categoryDocumentId(record.category);
    if (id.isEmpty) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'invalid-argument',
        message: 'A fitness assessment category is required.',
      );
    }

    final docRef = _nestedCollection(uid).doc(id);
    await docRef.set({
      'uid': uid,
      'category': record.category,
      'test_name': record.testName,
      'result_value': record.resultValue,
      'unit': record.unit,
      'notes': record.notes,
      'status': 'completed',
      'is_draft': false,
      'assessed_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    final saved = await docRef.get();
    if (!saved.exists) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'data-loss',
        message: 'The fitness assessment could not be verified after saving.',
      );
    }

    return FitnessAssessmentRecord.fromJson({'id': saved.id, ...saved.data()!});
  }

  Future<List<FitnessAssessmentRecord>> getAssessments(String uid) async {
    final currentUid = _requireUid(uid);
    final nested = await _nestedCollection(currentUid).get();

    final records = nested.docs
        .map(
          (doc) =>
              FitnessAssessmentRecord.fromJson({'id': doc.id, ...doc.data()}),
        )
        .toList();

    if (records.isNotEmpty) return records;

    // Backward compatibility: read legacy records without deleting or duplicating them.
    final legacy = await _db
        .collection('fitness_assessments')
        .where('uid', isEqualTo: currentUid)
        .get();
    return legacy.docs
        .map(
          (doc) =>
              FitnessAssessmentRecord.fromJson({'id': doc.id, ...doc.data()}),
        )
        .toList();
  }
}
