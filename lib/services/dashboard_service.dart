import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/athlete_profile_models.dart';
import 'auth_service.dart';

class DashboardService {
  DashboardService({AuthService? authService, FirebaseFirestore? firestore})
    : _auth = authService ?? AuthService(),
      _firestoreOverride = firestore;

  final AuthService _auth;
  final FirebaseFirestore? _firestoreOverride;

  FirebaseFirestore get _db => _firestoreOverride ?? FirebaseFirestore.instance;

  Future<ProfileCompletionSummary> getProfileCompletion(String uid) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseException(
        plugin: 'firebase_auth',
        code: 'unauthenticated',
        message: 'Please sign in again to load onboarding progress.',
      );
    }

    final currentUid = uid.trim();
    if (currentUid.isEmpty || currentUid != user.uid) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
        message: 'You can only view your own onboarding progress.',
      );
    }

    var anthroPct = 0;
    try {
      final anthroSnap = await _db
          .collection('athletes')
          .doc(currentUid)
          .collection('anthropometric_profiles')
          .doc('current')
          .get();

      final anthroData = anthroSnap.data();
      final anthropometricDraft =
          anthroSnap.exists &&
          (anthroData?['is_draft'] == true ||
              anthroData?['status'] == 'draft' ||
              anthroData?['status'] == 'in_progress');

      final hasCompleteAnthropometricMeasurements =
          anthroSnap.exists &&
          (anthroData?['height_cm'] is num) &&
          (anthroData?['weight_kg'] is num) &&
          (anthroData?['sitting_height_cm'] is num) &&
          (anthroData?['arm_span_cm'] is num) &&
          (anthroData?['leg_length_cm'] is num);

      final anthropometricCompleted =
          anthroSnap.exists &&
          !anthropometricDraft &&
          (anthroData?['status'] == 'completed' ||
              anthroData?['is_draft'] == false ||
              hasCompleteAnthropometricMeasurements);

      anthroPct = anthropometricCompleted
          ? 100
          : anthropometricDraft
          ? 50
          : anthroSnap.exists
          ? 50
          : 0;
    } catch (error, stackTrace) {
      debugPrint('Dashboard anthropometric progress query failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }

    var fitnessDocs = <QueryDocumentSnapshot<Map<String, dynamic>>>[];
    try {
      final fitnessNested = await _db
          .collection('athletes')
          .doc(currentUid)
          .collection('fitness_assessments')
          .get();
      fitnessDocs = fitnessNested.docs;

      if (fitnessDocs.isEmpty) {
        final legacyFitness = await _db
            .collection('fitness_assessments')
            .where('uid', isEqualTo: currentUid)
            .get();
        fitnessDocs = legacyFitness.docs;
      }
    } catch (error, stackTrace) {
      debugPrint('Dashboard fitness progress query failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }

    final categories = fitnessDocs
        .where((d) => d.data()['is_draft'] != true)
        .map((d) => d.data()['category'] as String?)
        .whereType<String>()
        .map((category) => category.trim())
        .where((category) => category.isNotEmpty)
        .toSet();
    final fitnessPct = fitnessDocs.isEmpty
        ? 0
        : categories.isEmpty
        ? 20
        : categories.length >= 6
        ? 100
        : ((categories.length / 6) * 100).round().clamp(1, 99);

    Map<String, dynamic>? performanceData;
    var perfPct = 0;
    try {
      final perfPrimary = await _db
          .collection('athletes')
          .doc(currentUid)
          .collection('event_performance')
          .doc('current')
          .get();

      performanceData = perfPrimary.data();
      if (!perfPrimary.exists) {
        final perfPreviousNested = await _db
            .collection('athletes')
            .doc(currentUid)
            .collection('event_profiles')
            .doc('current')
            .get();
        performanceData = perfPreviousNested.data();
      }
      if (performanceData == null) {
        final legacyPerf = await _db
            .collection('event_performance')
            .where('uid', isEqualTo: currentUid)
            .limit(1)
            .get();
        performanceData = legacyPerf.docs.isEmpty
            ? null
            : legacyPerf.docs.first.data();
      }

      final performanceDraft =
          performanceData != null &&
          (performanceData['is_draft'] == true ||
              performanceData['status'] == 'draft' ||
              performanceData['status'] == 'in_progress');
      final performanceCompleted =
          performanceData != null &&
          !performanceDraft &&
          (performanceData['status'] == 'completed' ||
              ((performanceData['primary_event'] as String?)
                      ?.trim()
                      .isNotEmpty ==
                  true));
      perfPct = performanceCompleted
          ? 100
          : performanceDraft
          ? 50
          : performanceData != null
          ? 50
          : 0;
    } catch (error, stackTrace) {
      debugPrint('Dashboard performance progress query failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }

    final overallPct = ((anthroPct + fitnessPct + perfPct) / 3).round().clamp(
      0,
      100,
    );

    String statusFor(int pct) {
      if (pct >= 100) return 'Completed';
      if (pct > 0) return 'In Progress';
      return 'Not Started';
    }

    return ProfileCompletionSummary(
      anthropometricPercentage: anthroPct,
      anthropometricStatus: statusFor(anthroPct),
      fitnessPercentage: fitnessPct,
      fitnessStatus: statusFor(fitnessPct),
      performancePercentage: perfPct,
      performanceStatus: statusFor(perfPct),
      overallPercentage: overallPct,
    );
  }
}
