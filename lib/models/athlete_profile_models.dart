import 'package:cloud_firestore/cloud_firestore.dart';

// Models for Athlete Profile Modules, Completion Tracking, and Dashboard.

class ProfileCompletionSummary {
  const ProfileCompletionSummary({
    this.anthropometricPercentage = 0,
    this.anthropometricStatus = 'Not Started',
    this.fitnessPercentage = 0,
    this.fitnessStatus = 'Not Started',
    this.performancePercentage = 0,
    this.performanceStatus = 'Not Started',
    this.overallPercentage = 0,
  });

  final int anthropometricPercentage;
  final String anthropometricStatus;
  final int fitnessPercentage;
  final String fitnessStatus;
  final int performancePercentage;
  final String performanceStatus;
  final int overallPercentage;

  factory ProfileCompletionSummary.fromJson(Map<String, dynamic> json) {
    return ProfileCompletionSummary(
      anthropometricPercentage:
          (json['anthropometric_percentage'] as num?)?.round() ?? 0,
      anthropometricStatus:
          (json['anthropometric_status'] as String?) ?? 'Not Started',
      fitnessPercentage: (json['fitness_percentage'] as num?)?.round() ?? 0,
      fitnessStatus: (json['fitness_status'] as String?) ?? 'Not Started',
      performancePercentage:
          (json['performance_percentage'] as num?)?.round() ?? 0,
      performanceStatus:
          (json['performance_status'] as String?) ?? 'Not Started',
      overallPercentage: (json['overall_percentage'] as num?)?.round() ?? 0,
    );
  }
}

class AnthropometricProfile {
  const AnthropometricProfile({
    this.id = '',
    required this.uid,
    this.athleteName = '',
    this.age = 0,
    this.gender = 'Prefer not to say',
    required this.heightCm,
    required this.weightKg,
    required this.bmi,
    required this.sittingHeightCm,
    required this.armSpanCm,
    required this.armLengthCm,
    required this.legLengthCm,
    this.chestCircumferenceCm,
    this.waistCircumferenceCm,
    this.hipCircumferenceCm,
    this.thighCircumferenceCm,
    this.calfCircumferenceCm,
    this.bicepsCircumferenceCm,
    this.forearmCircumferenceCm,
    this.isDraft = false,
    this.updatedAt,
  });

  final String id;
  final String uid;
  final String athleteName;
  final int age;
  final String gender;
  final double heightCm;
  final double weightKg;
  final double bmi;
  final double sittingHeightCm;
  final double armSpanCm;
  final double armLengthCm;
  final double legLengthCm;
  final double? chestCircumferenceCm;
  final double? waistCircumferenceCm;
  final double? hipCircumferenceCm;
  final double? thighCircumferenceCm;
  final double? calfCircumferenceCm;
  final double? bicepsCircumferenceCm;
  final double? forearmCircumferenceCm;
  final bool isDraft;
  final DateTime? updatedAt;

  static double calculateBmi(double weightKg, double heightCm) {
    final heightM = heightCm / 100.0;
    if (heightM <= 0) return 0;
    return double.parse((weightKg / (heightM * heightM)).toStringAsFixed(2));
  }

  Map<String, dynamic> toJson() => {
    'athlete_name': athleteName,
    'age': age,
    'gender': gender,
    'height_cm': heightCm,
    'weight_kg': weightKg,
    'sitting_height_cm': sittingHeightCm,
    'arm_span_cm': armSpanCm,
    'arm_length_cm': armLengthCm,
    'leg_length_cm': legLengthCm,
    'chest_circumference_cm': chestCircumferenceCm,
    'waist_circumference_cm': waistCircumferenceCm,
    'hip_circumference_cm': hipCircumferenceCm,
    'thigh_circumference_cm': thighCircumferenceCm,
    'calf_circumference_cm': calfCircumferenceCm,
    'biceps_circumference_cm': bicepsCircumferenceCm,
    'forearm_circumference_cm': forearmCircumferenceCm,
    'is_draft': isDraft,
  };

  factory AnthropometricProfile.fromJson(Map<String, dynamic> json) {
    final height = (json['height_cm'] as num?)?.toDouble() ?? 0;
    final weight = (json['weight_kg'] as num?)?.toDouble() ?? 0;
    final bmi =
        (json['bmi'] as num?)?.toDouble() ?? calculateBmi(weight, height);
    return AnthropometricProfile(
      id: (json['id'] as String?) ?? '',
      uid: (json['uid'] as String?) ?? '',
      athleteName: (json['athlete_name'] as String?) ?? '',
      age: (json['age'] as num?)?.round() ?? 0,
      gender: (json['gender'] as String?) ?? 'Prefer not to say',
      heightCm: height,
      weightKg: weight,
      bmi: bmi,
      sittingHeightCm: (json['sitting_height_cm'] as num?)?.toDouble() ?? 0,
      armSpanCm: (json['arm_span_cm'] as num?)?.toDouble() ?? 0,
      armLengthCm: (json['arm_length_cm'] as num?)?.toDouble() ?? 0,
      legLengthCm: (json['leg_length_cm'] as num?)?.toDouble() ?? 0,
      chestCircumferenceCm: (json['chest_circumference_cm'] as num?)
          ?.toDouble(),
      waistCircumferenceCm: (json['waist_circumference_cm'] as num?)
          ?.toDouble(),
      hipCircumferenceCm: (json['hip_circumference_cm'] as num?)?.toDouble(),
      thighCircumferenceCm: (json['thigh_circumference_cm'] as num?)
          ?.toDouble(),
      calfCircumferenceCm: (json['calf_circumference_cm'] as num?)?.toDouble(),
      bicepsCircumferenceCm: (json['biceps_circumference_cm'] as num?)
          ?.toDouble(),
      forearmCircumferenceCm: (json['forearm_circumference_cm'] as num?)
          ?.toDouble(),
      isDraft: json['is_draft'] == true,
      updatedAt: json['updated_at'] is Timestamp
          ? (json['updated_at'] as Timestamp).toDate()
          : json['updated_at'] is DateTime
          ? json['updated_at'] as DateTime
          : json['updated_at'] is String
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }
}

class FitnessAssessmentRecord {
  const FitnessAssessmentRecord({
    this.id = '',
    required this.uid,
    required this.category,
    required this.testName,
    required this.resultValue,
    required this.unit,
    this.notes,
    this.exerciseId,
    this.calibrationUsed,
    this.secondaryMetrics,
    this.feedback,
    this.assessmentSource,
    this.assessedAt,
  });

  final String id;
  final String uid;
  final String category;
  final String testName;
  final double resultValue;
  final String unit;
  final String? notes;
  final String? exerciseId;
  final bool? calibrationUsed;
  final Map<String, dynamic>? secondaryMetrics;
  final List<String>? feedback;
  final String? assessmentSource;
  final DateTime? assessedAt;

  Map<String, dynamic> toJson() => {
    'category': category,
    'test_name': testName,
    'result_value': resultValue,
    'unit': unit,
    if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
    if (exerciseId != null && exerciseId!.trim().isNotEmpty)
      'exercise_id': exerciseId!.trim(),
    if (calibrationUsed != null) 'calibration_used': calibrationUsed,
    if (secondaryMetrics != null) 'secondary_metrics': secondaryMetrics,
    if (feedback != null) 'feedback': feedback,
    if (assessmentSource != null && assessmentSource!.trim().isNotEmpty)
      'assessment_source': assessmentSource!.trim(),
  };

  factory FitnessAssessmentRecord.fromJson(Map<String, dynamic> json) {
    final rawAssessed = json['assessed_at'];
    DateTime? parsedAssessed;
    if (rawAssessed is Timestamp) {
      parsedAssessed = rawAssessed.toDate();
    } else if (rawAssessed is DateTime) {
      parsedAssessed = rawAssessed;
    } else if (rawAssessed is String) {
      parsedAssessed = DateTime.tryParse(rawAssessed);
    }

    final rawFeedback = json['feedback'];
    final parsedFeedback = rawFeedback is Iterable
        ? rawFeedback.map((e) => e.toString()).toList()
        : null;

    final rawMetrics = json['secondary_metrics'];
    final parsedMetrics = rawMetrics is Map
        ? Map<String, dynamic>.from(rawMetrics)
        : null;

    return FitnessAssessmentRecord(
      id: (json['id'] as String?) ?? '',
      uid: (json['uid'] as String?) ?? '',
      category: (json['category'] as String?) ?? '',
      testName: (json['test_name'] as String?) ?? '',
      resultValue: (json['result_value'] as num?)?.toDouble() ?? 0,
      unit: (json['unit'] as String?) ?? '',
      notes: json['notes'] as String?,
      exerciseId: json['exercise_id'] as String?,
      calibrationUsed: json['calibration_used'] as bool?,
      secondaryMetrics: parsedMetrics,
      feedback: parsedFeedback,
      assessmentSource: json['assessment_source'] as String?,
      assessedAt: parsedAssessed,
    );
  }
}

class CompetitionRecord {
  const CompetitionRecord({
    required this.competitionName,
    required this.eventName,
    required this.competitionDate,
    required this.achievedResult,
    required this.unit,
    this.rank,
  });

  final String competitionName;
  final String eventName;
  final DateTime competitionDate;
  final double achievedResult;
  final String unit;
  final String? rank;

  Map<String, dynamic> toJson() => {
    'competition_name': competitionName,
    'event_name': eventName,
    'competition_date': competitionDate.toIso8601String().split('T').first,
    'achieved_result': achievedResult,
    'unit': unit,
    if (rank != null && rank!.trim().isNotEmpty) 'rank': rank!.trim(),
  };

  factory CompetitionRecord.fromJson(Map<String, dynamic> json) {
    return CompetitionRecord(
      competitionName: (json['competition_name'] as String?) ?? '',
      eventName: (json['event_name'] as String?) ?? '',
      competitionDate:
          DateTime.tryParse((json['competition_date'] as String?) ?? '') ??
          DateTime.now(),
      achievedResult: (json['achieved_result'] as num?)?.toDouble() ?? 0,
      unit: (json['unit'] as String?) ?? 'm',
      rank: json['rank'] as String?,
    );
  }
}

class EventPerformanceProfile {
  const EventPerformanceProfile({
    this.id = '',
    required this.uid,
    required this.primaryEvent,
    this.secondaryEvents = const [],
    this.personalBest,
    this.latestPerformance,
    this.targetPerformance,
    this.unit = 'm',
    this.trainingExperience,
    this.competitions = const [],
  });

  final String id;
  final String uid;
  final String primaryEvent;
  final List<String> secondaryEvents;
  final double? personalBest;
  final double? latestPerformance;
  final double? targetPerformance;
  final String unit;
  final String? trainingExperience;
  final List<CompetitionRecord> competitions;

  Map<String, dynamic> toJson() => {
    'primary_event': primaryEvent,
    'secondary_events': secondaryEvents,
    'personal_best': personalBest,
    'latest_performance': latestPerformance,
    'target_performance': targetPerformance,
    'unit': unit,
    'training_experience': trainingExperience,
    'competitions': competitions.map((c) => c.toJson()).toList(),
  };

  factory EventPerformanceProfile.fromJson(Map<String, dynamic> json) {
    final rawSec = json['secondary_events'];
    final sec = rawSec is Iterable
        ? rawSec.map((e) => e.toString()).toList()
        : <String>[];
    final rawComps = json['competitions'];
    final comps = rawComps is Iterable
        ? rawComps
              .whereType<Map<String, dynamic>>()
              .map(CompetitionRecord.fromJson)
              .toList()
        : <CompetitionRecord>[];
    return EventPerformanceProfile(
      id: (json['id'] as String?) ?? '',
      uid: (json['uid'] as String?) ?? '',
      primaryEvent: (json['primary_event'] as String?) ?? '',
      secondaryEvents: sec,
      personalBest: (json['personal_best'] as num?)?.toDouble(),
      latestPerformance: (json['latest_performance'] as num?)?.toDouble(),
      targetPerformance: (json['target_performance'] as num?)?.toDouble(),
      unit: (json['unit'] as String?) ?? 'm',
      trainingExperience: json['training_experience'] as String?,
      competitions: comps,
    );
  }
}
