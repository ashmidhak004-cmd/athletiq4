import 'package:cloud_firestore/cloud_firestore.dart';

/// Holds all athlete onboarding answers and profile fields across steps.
class AthleteOnboardingData {
  AthleteOnboardingData({
    required this.uid,
    this.fullName = '',
    this.email = '',
    this.dateOfBirth,
    this.gender,
    this.age,
    this.phoneNumber = '',
    this.weightKg = 65.0,
    this.heightCm = 170,
    List<String>? athleticGoals,
    this.mainGoal = '',
    this.onboardingStatus = 'not_started',
    this.hasProfileCreatedAt = false,
  }) : athleticGoals = List<String>.from(athleticGoals ?? const []);

  final String uid;
  String fullName;
  final String email;
  DateTime? dateOfBirth;
  String? gender;
  int? age;
  String phoneNumber;
  double weightKg;
  int heightCm;
  List<String> athleticGoals;
  String mainGoal;
  String onboardingStatus;
  final bool hasProfileCreatedAt;

  static const int totalSteps = 6;

  /// Builds an [AthleteOnboardingData] instance from a Firestore `athletes` document.
  factory AthleteOnboardingData.fromFirestore(
    Map<String, dynamic>? data, {
    required String fallbackUid,
    String? fallbackName,
    String? fallbackEmail,
  }) {
    final map = data ?? const <String, dynamic>{};

    DateTime? parsedDob;
    final rawDob = map['dateOfBirth'];
    if (rawDob is Timestamp) {
      parsedDob = rawDob.toDate();
    } else if (rawDob is DateTime) {
      parsedDob = rawDob;
    } else if (rawDob is String) {
      parsedDob = DateTime.tryParse(rawDob);
    }

    final rawWeight = map['weightKg'];
    final parsedWeight = rawWeight is num ? rawWeight.toDouble() : 65.0;

    final rawHeight = map['heightCm'];
    final parsedHeight = rawHeight is num ? rawHeight.round() : 170;

    final rawGoals = map['athleticGoals'];
    final parsedGoals = rawGoals is Iterable
        ? rawGoals.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : <String>[];

    final rawAge = map['age'];
    int? parsedAge = rawAge is num ? rawAge.round() : null;
    if (parsedAge == null && parsedDob != null) {
      final now = DateTime.now();
      parsedAge = now.year - parsedDob.year;
      if (now.month < parsedDob.month ||
          (now.month == parsedDob.month && now.day < parsedDob.day)) {
        parsedAge = parsedAge - 1;
      }
    }

    final rawPhone = map['phoneNumber'] ?? map['phone_number'];
    final parsedPhone = (rawPhone as String?)?.trim() ?? '';

    final firestoreName = (map['fullName'] as String?)?.trim() ?? '';
    final effectiveName = firestoreName.isNotEmpty
        ? firestoreName
        : (fallbackName?.trim() ?? '');

    final firestoreEmail = (map['email'] as String?)?.trim() ?? '';
    final effectiveEmail = firestoreEmail.isNotEmpty
        ? firestoreEmail
        : (fallbackEmail?.trim() ?? '');

    return AthleteOnboardingData(
      uid: (map['uid'] as String?)?.trim().isNotEmpty == true
          ? (map['uid'] as String).trim()
          : fallbackUid,
      fullName: effectiveName,
      email: effectiveEmail,
      dateOfBirth: parsedDob,
      gender: map['gender'] as String?,
      age: parsedAge,
      phoneNumber: parsedPhone,
      weightKg: parsedWeight.clamp(30.0, 180.0),
      heightCm: parsedHeight.clamp(120, 230),
      athleticGoals: parsedGoals,
      mainGoal: (map['mainGoal'] as String?) ?? '',
      onboardingStatus: (map['onboardingStatus'] as String?) ?? 'not_started',
      hasProfileCreatedAt: map['profileCreatedAt'] != null,
    );
  }

  /// Whether any onboarding fields have already been filled beyond registration.
  bool get hasStartedOnboarding {
    return onboardingStatus == 'in_progress' ||
        dateOfBirth != null ||
        gender != null ||
        athleticGoals.isNotEmpty ||
        mainGoal.trim().isNotEmpty;
  }

  /// Whether the athlete has completed the full onboarding flow.
  bool get isCompleted => onboardingStatus == 'completed';

  /// Returns the zero-based step index where an incomplete profile should resume.
  int get resumeStepIndex {
    if (fullName.trim().length < 2) return 0;
    if (dateOfBirth == null) return 1;
    if (gender == null || gender!.isEmpty) return 2;
    // Steps 4 & 5 (weightKg, heightCm) always hold valid numeric defaults,
    // so resume at the final optional Goals step (index 5).
    return 5;
  }

  /// Converts onboarding fields into a Firestore-ready payload.
  Map<String, dynamic> toFirestorePayload({
    required String status,
    required bool includeCreatedAt,
  }) {
    return {
      'uid': uid,
      'fullName': fullName.trim(),
      if (email.trim().isNotEmpty) 'email': email.trim(),
      'dateOfBirth': dateOfBirth != null
          ? Timestamp.fromDate(dateOfBirth!)
          : null,
      'gender': gender,
      'age': age,
      'phoneNumber': phoneNumber.trim(),
      'weightKg': double.parse(weightKg.toStringAsFixed(1)),
      'heightCm': heightCm,
      'athleticGoals': List<String>.from(athleticGoals),
      'mainGoal': mainGoal.trim(),
      'onboardingStatus': status,
      if (includeCreatedAt) 'profileCreatedAt': FieldValue.serverTimestamp(),
      'profileUpdatedAt': FieldValue.serverTimestamp(),
    };
  }
}
