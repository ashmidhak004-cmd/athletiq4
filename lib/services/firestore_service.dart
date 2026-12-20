import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/athlete_onboarding_data.dart';
import '../models/athlete_registration.dart';
import 'auth_service.dart';

/// Organised Cloud Firestore service for AthletiQ.
///
/// Stores every athlete's private data strictly under `athletes/{uid}/`:
/// - `athlete_profile/current`
/// - `anthropometric_profiles/current` (managed by AnthropometricService)
/// - `fitness_assessments/{assessmentId}` (managed by FitnessService)
/// - `event_performance/current` (managed by PerformanceService)
/// - `training_plans/{planId}`
/// - `injury_recovery/{recordId}`
class FirestoreService {
  FirestoreService({
    FirebaseFirestore? firestore,
    AuthService? authService,
  }) : _firestoreOverride = firestore,
       _authOverride = authService;

  final FirebaseFirestore? _firestoreOverride;
  final AuthService? _authOverride;

  FirebaseFirestore get _db => _firestoreOverride ?? FirebaseFirestore.instance;
  AuthService get _auth => _authOverride ?? AuthService();

  static const String athletesCollection = 'athletes';
  static const String athleteProfileCollection = 'athlete_profile';
  static const String anthropometricProfilesCollection =
      'anthropometric_profiles';
  static const String fitnessAssessmentsCollection = 'fitness_assessments';
  static const String eventPerformanceCollection = 'event_performance';
  static const String trainingPlansCollection = 'training_plans';
  static const String injuryRecoveryCollection = 'injury_recovery';
  static const String performanceRecordsCollection = 'performance_records';
  static const String currentDocument = 'current';

  CollectionReference<Map<String, dynamic>> get _athletes =>
      _db.collection(athletesCollection);

  CollectionReference<Map<String, dynamic>> _athleteSubcollection(
    String userId,
    String subcollection,
  ) {
    return _athletes.doc(userId).collection(subcollection);
  }

  DocumentReference<Map<String, dynamic>> _athleteProfileDocRef(String uid) {
    return _athleteSubcollection(
      uid,
      athleteProfileCollection,
    ).doc(currentDocument);
  }

  /// Ensures client-side calls only read/write the signed-in user's own UID.
  ///
  /// When a custom [_firestoreOverride] is injected without an auth override
  /// (e.g. isolated unit tests), falls back to the validated [requestedUid].
  String _requireOwnedUid(String requestedUid) {
    final trimmedUid = requestedUid.trim();
    if (trimmedUid.isEmpty) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'invalid-argument',
        message: 'A valid athlete UID is required.',
      );
    }

    final user = _authOverride != null
        ? _authOverride.currentUser
        : (_firestoreOverride == null ? _auth.currentUser : null);

    if (_authOverride != null || _firestoreOverride == null) {
      if (user == null) {
        throw FirebaseException(
          plugin: 'firebase_auth',
          code: 'unauthenticated',
          message: 'Please sign in to access your athlete data.',
        );
      }
      if (user.uid != trimmedUid) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
          message: 'You can only access data belonging to your own account.',
        );
      }
      return user.uid;
    }

    return trimmedUid;
  }

  /// Creates the initial athlete account root doc and `athlete_profile/current`.
  Future<void> createAthleteProfile({
    required String uid,
    required String fullName,
    required String email,
  }) async {
    final ownedUid = _requireOwnedUid(uid);
    final rootRef = _athletes.doc(ownedUid);
    final profileRef = _athleteProfileDocRef(ownedUid);

    final batch = _db.batch();
    batch.set(rootRef, {
      'uid': ownedUid,
      'onboardingStatus': 'not_started',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.set(profileRef, {
      'uid': ownedUid,
      'fullName': fullName.trim(),
      'email': email.trim(),
      'onboardingStatus': 'not_started',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  /// Registers and verifies the athlete's profile under
  /// `athletes/{uid}/athlete_profile/current` with lightweight root metadata.
  ///
  /// Preserves existing athlete documents without duplicating personal data.
  Future<AthleteRegistrationResponse> registerAthleteProfile({
    required String uid,
    required String fullName,
    required String email,
    required DateTime dateOfBirth,
    String? gender,
  }) async {
    final trimmedUid = _requireOwnedUid(uid);
    final trimmedName = fullName.trim();
    final trimmedEmail = email.trim();
    final trimmedGender = gender?.trim();
    final normalizedGender = (trimmedGender != null && trimmedGender.isNotEmpty)
        ? trimmedGender
        : null;
    final normalizedDob = DateTime(
      dateOfBirth.year,
      dateOfBirth.month,
      dateOfBirth.day,
    );

    final rootRef = _athletes.doc(trimmedUid);
    final profileRef = _athleteProfileDocRef(trimmedUid);

    final snapshots = await Future.wait([rootRef.get(), profileRef.get()]);
    final rootSnapshot = snapshots[0];
    final profileSnapshot = snapshots[1];

    if (profileSnapshot.exists || rootSnapshot.exists) {
      final existingData = <String, dynamic>{
        ...rootSnapshot.data() ?? const <String, dynamic>{},
        ...profileSnapshot.data() ?? const <String, dynamic>{},
      };
      final existingEmail =
          (existingData['email'] as String?)?.trim().toLowerCase() ?? '';
      if (existingEmail.isNotEmpty &&
          existingEmail != trimmedEmail.toLowerCase()) {
        throw FirebaseException(
          plugin: 'cloud_firestore',
          code: 'already-exists',
          message:
              'Conflicting athlete profile already exists for this account.',
        );
      }

      DateTime parsedDob = normalizedDob;
      final rawDob = existingData['dateOfBirth'];
      if (rawDob is Timestamp) {
        parsedDob = rawDob.toDate();
      } else if (rawDob is DateTime) {
        parsedDob = rawDob;
      } else if (rawDob is String) {
        parsedDob = DateTime.tryParse(rawDob) ?? normalizedDob;
      }

      return AthleteRegistrationResponse(
        uid: (existingData['uid'] as String?)?.trim().isNotEmpty == true
            ? (existingData['uid'] as String).trim()
            : trimmedUid,
        fullName:
            (existingData['fullName'] as String?)?.trim().isNotEmpty == true
            ? (existingData['fullName'] as String).trim()
            : trimmedName,
        email: (existingData['email'] as String?)?.trim().isNotEmpty == true
            ? (existingData['email'] as String).trim()
            : trimmedEmail,
        dateOfBirth: parsedDob,
        gender: (existingData['gender'] as String?) ?? normalizedGender,
        message: 'Athlete profile already exists',
      );
    }

    final batch = _db.batch();
    batch.set(rootRef, {
      'uid': trimmedUid,
      'onboardingStatus': 'not_started',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.set(profileRef, {
      'uid': trimmedUid,
      'fullName': trimmedName,
      'email': trimmedEmail,
      'dateOfBirth': Timestamp.fromDate(normalizedDob),
      'gender': normalizedGender,
      'onboardingStatus': 'not_started',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();

    final verifiedSnapshot = await profileRef.get();
    final verifiedData = verifiedSnapshot.data();
    if (!verifiedSnapshot.exists ||
        verifiedData == null ||
        verifiedData['uid'] != trimmedUid) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'data-loss',
        message: 'Profile write could not be verified in Firestore.',
      );
    }

    return AthleteRegistrationResponse(
      uid: trimmedUid,
      fullName: trimmedName,
      email: trimmedEmail,
      dateOfBirth: normalizedDob,
      gender: normalizedGender,
      message: 'Athlete profile created successfully',
    );
  }

  /// Saves partial onboarding answers under `athletes/{uid}/athlete_profile/current`.
  Future<void> savePartialOnboardingProgress(AthleteOnboardingData data) async {
    final ownedUid = _requireOwnedUid(data.uid);
    final rootRef = _athletes.doc(ownedUid);
    final profileRef = _athleteProfileDocRef(ownedUid);

    final batch = _db.batch();
    batch.set(rootRef, {
      'uid': ownedUid,
      'onboardingStatus': 'in_progress',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    batch.set(
      profileRef,
      data.toFirestorePayload(
        status: 'in_progress',
        includeCreatedAt: !data.hasProfileCreatedAt,
      ),
      SetOptions(merge: true),
    );
    await batch.commit();
  }

  /// Saves the completed athlete profile under `athletes/{uid}/athlete_profile/current`.
  Future<void> saveCompleteOnboardingProfile(AthleteOnboardingData data) async {
    final ownedUid = _requireOwnedUid(data.uid);
    final rootRef = _athletes.doc(ownedUid);
    final profileRef = _athleteProfileDocRef(ownedUid);

    final batch = _db.batch();
    batch.set(rootRef, {
      'uid': ownedUid,
      'onboardingStatus': 'completed',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    batch.set(
      profileRef,
      data.toFirestorePayload(
        status: 'completed',
        includeCreatedAt: !data.hasProfileCreatedAt,
      ),
      SetOptions(merge: true),
    );
    await batch.commit();
  }

  /// Fetches the athlete profile map from `athletes/{uid}/athlete_profile/current`,
  /// falling back to legacy fields on `athletes/{uid}` to preserve existing data.
  Future<Map<String, dynamic>?> getAthleteProfileData(String uid) async {
    final ownedUid = _requireOwnedUid(uid);
    final profileSnapshot = await _athleteProfileDocRef(ownedUid).get();
    final rootSnapshot = await _athletes.doc(ownedUid).get();

    if (!profileSnapshot.exists && !rootSnapshot.exists) {
      return null;
    }

    return <String, dynamic>{
      ...rootSnapshot.data() ?? const <String, dynamic>{},
      ...profileSnapshot.data() ?? const <String, dynamic>{},
    };
  }

  /// Creates or updates personal athlete profile data in `athletes/{uid}/athlete_profile/current`.
  Future<void> saveAthleteProfile({
    required String userId,
    required Map<String, dynamic> profileData,
  }) async {
    final ownedUid = _requireOwnedUid(userId);
    final profileRef = _athleteProfileDocRef(ownedUid);
    final existing = await profileRef.get();
    await profileRef.set({
      ...profileData,
      'uid': ownedUid,
      if (!existing.exists) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Fetches the athlete profile document from `athletes/{uid}/athlete_profile/current`.
  Future<DocumentSnapshot<Map<String, dynamic>>> getAthleteProfile(
    String userId,
  ) {
    final ownedUid = _requireOwnedUid(userId);
    return _athleteProfileDocRef(ownedUid).get();
  }

  /// Adds a fitness assessment entry under `athletes/{uid}/fitness_assessments`.
  Future<DocumentReference<Map<String, dynamic>>> addFitnessAssessment({
    required String userId,
    required Map<String, dynamic> assessmentData,
  }) {
    final ownedUid = _requireOwnedUid(userId);
    return _athleteSubcollection(ownedUid, fitnessAssessmentsCollection).add({
      ...assessmentData,
      'uid': ownedUid,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Streams fitness assessments for [userId], newest first.
  Stream<QuerySnapshot<Map<String, dynamic>>> watchFitnessAssessments(
    String userId,
  ) {
    final ownedUid = _requireOwnedUid(userId);
    return _athleteSubcollection(
      ownedUid,
      fitnessAssessmentsCollection,
    ).orderBy('createdAt', descending: true).snapshots();
  }

  /// Adds a training plan entry under `athletes/{uid}/training_plans`.
  Future<DocumentReference<Map<String, dynamic>>> addTrainingPlan({
    required String userId,
    required Map<String, dynamic> planData,
  }) {
    final ownedUid = _requireOwnedUid(userId);
    return _athleteSubcollection(ownedUid, trainingPlansCollection).add({
      ...planData,
      'uid': ownedUid,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Streams training plans for [userId], newest first.
  Stream<QuerySnapshot<Map<String, dynamic>>> watchTrainingPlans(
    String userId,
  ) {
    final ownedUid = _requireOwnedUid(userId);
    return _athleteSubcollection(
      ownedUid,
      trainingPlansCollection,
    ).orderBy('createdAt', descending: true).snapshots();
  }

  /// Adds an injury & recovery record under `athletes/{uid}/injury_recovery`.
  Future<DocumentReference<Map<String, dynamic>>> addInjuryRecoveryRecord({
    required String userId,
    required Map<String, dynamic> recordData,
  }) {
    final ownedUid = _requireOwnedUid(userId);
    return _athleteSubcollection(ownedUid, injuryRecoveryCollection).add({
      ...recordData,
      'uid': ownedUid,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Streams injury & recovery records for [userId], newest first.
  Stream<QuerySnapshot<Map<String, dynamic>>> watchInjuryRecoveryRecords(
    String userId,
  ) {
    final ownedUid = _requireOwnedUid(userId);
    return _athleteSubcollection(
      ownedUid,
      injuryRecoveryCollection,
    ).orderBy('createdAt', descending: true).snapshots();
  }

  /// Adds a performance record entry under `athletes/{uid}/performance_records`.
  Future<DocumentReference<Map<String, dynamic>>> addPerformanceRecord({
    required String userId,
    required Map<String, dynamic> recordData,
  }) {
    final ownedUid = _requireOwnedUid(userId);
    return _athleteSubcollection(ownedUid, performanceRecordsCollection).add({
      ...recordData,
      'uid': ownedUid,
      'recordedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Streams performance records for [userId], newest first.
  Stream<QuerySnapshot<Map<String, dynamic>>> watchPerformanceRecords(
    String userId,
  ) {
    final ownedUid = _requireOwnedUid(userId);
    return _athleteSubcollection(
      ownedUid,
      performanceRecordsCollection,
    ).orderBy('recordedAt', descending: true).snapshots();
  }

  /// Updates personal athlete profile information in
  /// `athletes/{uid}/athlete_profile/current`.
  ///
  /// Preserves legacy data on `athletes/{uid}` without writing duplicates.
  Future<void> updatePersonalAthleteProfile({
    required String uid,
    required String fullName,
    required int age,
    required String gender,
    required String phoneNumber,
  }) async {
    final trimmedUid = _requireOwnedUid(uid);
    final profileRef = _athleteProfileDocRef(trimmedUid);
    final existing = await profileRef.get();

    await profileRef.set({
      'uid': trimmedUid,
      'fullName': fullName.trim(),
      'age': age,
      'gender': gender,
      'phoneNumber': phoneNumber.trim(),
      if (!existing.exists) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    final verified = await profileRef.get();
    final data = verified.data();
    if (!verified.exists || data == null || data['uid'] != trimmedUid) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'data-loss',
        message: 'Personal profile update could not be verified in Firestore.',
      );
    }
  }
}
