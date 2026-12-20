import 'package:material_ui/material_ui.dart';

/// Specification for one of the six 1RM Strength exercises.
class StrengthExerciseSpec {
  const StrengthExerciseSpec({
    required this.id,
    required this.muscleGroup,
    required this.name,
    required this.summary,
    required this.equipment,
    required this.cameraPlacement,
    required this.startingPosition,
    required this.endingPosition,
    required this.steps,
    required this.safetyPrecautions,
    required this.references,
  });

  final String id;
  final String muscleGroup;
  final String name;
  final String summary;
  final List<String> equipment;
  final String cameraPlacement;
  final String startingPosition;
  final String endingPosition;
  final List<String> steps;
  final List<String> safetyPrecautions;
  final List<String> references;
}

/// Specification for one of the six AthletiQ Fitness Assessments.
class FitnessTestSpec {
  const FitnessTestSpec({
    required this.id,
    required this.category,
    required this.name,
    required this.shortName,
    required this.unit,
    required this.icon,
    required this.requiresCalibration,
    required this.summary,
    required this.equipment,
    required this.cameraPlacement,
    required this.startingPosition,
    required this.endingPosition,
    required this.steps,
    required this.safetyPrecautions,
    required this.biomechanics,
    required this.scoringMethod,
    required this.calibrationNote,
    required this.references,
  });

  final String id;
  final String category;
  final String name;
  final String shortName;
  final String unit;
  final IconData icon;
  final bool requiresCalibration;
  final String summary;
  final List<String> equipment;
  final String cameraPlacement;
  final String startingPosition;
  final String endingPosition;
  final List<String> steps;
  final List<String> safetyPrecautions;
  final String biomechanics;
  final String scoringMethod;
  final String calibrationNote;
  final List<String> references;
}

/// PDF-grounded reference catalog mirroring `backend/app/services/fitness_knowledge.py`.
class FitnessKnowledgeData {
  FitnessKnowledgeData._();

  static const List<StrengthExerciseSpec> strengthExercises = [
    StrengthExerciseSpec(
      id: 'bench_press',
      muscleGroup: 'Chest',
      name: 'Bench Press',
      summary:
          'Upper-body horizontal pressing strength test commonly used for throwing-event athletes.',
      equipment: [
        'Flat bench with sturdy rack',
        'Barbell, weight plates, and safety collars',
        'Trained spotter (required for heavy attempts)',
      ],
      cameraPlacement:
          'Side view (90° perpendicular to the barbell path) at bench height showing shoulders, elbows, wrists, and hips.',
      startingPosition:
          'Supine on bench, feet flat, neutral spine, shoulder blades retracted, elbows extended.',
      endingPosition:
          'Bar lowered under control to chest level (~75–90° elbow angle) and pressed back to controlled lockout.',
      steps: [
        'Warm up with 5–10 light repetitions and rest 1 minute.',
        'Complete 2–5 moderate warm-up reps and rest 2 minutes.',
        'Keep the spotter positioned at the head end of the bench.',
        'Perform a supervised submaximal set (recommended 3–10 reps) for Epley 1RM estimation.',
        'Lower smoothly and press to lockout without bouncing off the chest.',
      ],
      safetyPrecautions: [
        'Always use a trained spotter (NSCA 3rd Ed., p. 254).',
        'Use a full closed grip (never thumbless).',
        'Prefer submaximal sets (up to 10RM) over true 1RM for novices or youth athletes.',
        'Stop immediately if shoulder, elbow, or chest pain occurs.',
      ],
      references: [
        'NSCA Essentials of Strength Training & Conditioning (3rd Ed.), pp. 254, 342–343, 396',
      ],
    ),
    StrengthExerciseSpec(
      id: 'biceps_curl',
      muscleGroup: 'Biceps',
      name: 'Biceps Curl',
      summary:
          'Elbow-flexor strength evaluation supporting upper-limb control in throwing and blocking.',
      equipment: [
        'Dumbbells or EZ/straight barbell with collars',
        'Non-slip standing surface',
      ],
      cameraPlacement:
          'Side-oblique view (perpendicular to elbow flexion plane) showing shoulder, elbow, wrist, and hip.',
      startingPosition:
          'Standing tall, feet shoulder-width apart, neutral spine, elbows close to torso.',
      endingPosition:
          'Forearms curled upward cleanly (~35–60° elbow angle) without trunk swing.',
      steps: [
        'Warm up with 5–10 light controlled repetitions.',
        'Keep upper arms pinned close to the ribcage.',
        'Curl smoothly without swinging the lower back.',
        'Lower slowly to full elbow extension between reps.',
        'Enter load lifted (kg) and clean reps for Epley 1RM estimation.',
      ],
      safetyPrecautions: [
        'Use submaximal sets (6–10 reps) rather than single-rep maximal curls.',
        'Avoid lumbar hyperextension or momentum swinging.',
        'Stop if wrist, elbow, or shoulder discomfort appears.',
      ],
      references: [
        'NSCA Essentials of Strength Training & Conditioning (3rd Ed.), p. 396',
        'Introduction to Sports Biomechanics (2nd Ed.), Figure 1.3',
      ],
    ),
    StrengthExerciseSpec(
      id: 'triceps_pushdown',
      muscleGroup: 'Triceps',
      name: 'Triceps Pushdown',
      summary:
          'Elbow-extensor strength evaluation relevant to explosive push-off and implement release.',
      equipment: [
        'High cable pulley with straight bar or rope attachment',
        'Non-slip standing surface',
      ],
      cameraPlacement:
          'Side view (perpendicular to elbow extension plane) showing shoulder, elbow, wrist, and hip.',
      startingPosition:
          'Standing tall with slight hip hinge, elbows tucked beside torso flexed at ~80–100°.',
      endingPosition:
          'Arms extended smoothly downward (~160–180° elbow angle) without shoulder drift.',
      steps: [
        'Warm up with 5–10 light repetitions.',
        'Keep elbows tucked beside the ribcage and brace the core.',
        'Extend forearms downward under control until straight.',
        'Return smoothly to ~90° elbow flexion without slamming the weight stack.',
        'Enter resistance (kg) and clean reps for Epley 1RM estimation.',
      ],
      safetyPrecautions: [
        'Use controlled submaximal sets (6–12 reps); avoid true 1RM cable isolation attempts.',
        'Avoid leaning body weight onto the attachment.',
        'Keep wrists neutral throughout the movement.',
      ],
      references: [
        'NSCA Essentials of Strength Training & Conditioning (3rd Ed.), p. 396',
        'Introduction to Sports Biomechanics (2nd Ed.), Figure 1.3',
      ],
    ),
    StrengthExerciseSpec(
      id: 'squat',
      muscleGroup: 'Legs',
      name: 'Squat',
      summary:
          'Core lower-body strength test directly supporting jumping and throwing triple extension.',
      equipment: [
        'Squat rack with adjustable safety bars',
        'Barbell, weight plates, and collars (or goblet/bodyweight alternative)',
        'Two trained spotters for heavy barbell attempts',
      ],
      cameraPlacement:
          'Side view (90° to movement plane) capturing head, shoulders, hips, knees, and ankles.',
      startingPosition:
          'Standing upright, feet shoulder-width apart, toes slightly out, neutral braced spine.',
      endingPosition:
          'Controlled descent to near-parallel (or pain-free depth) with heels flat, then drive up to standing.',
      steps: [
        'Complete a general warm-up plus 5–10 light squats and rest 1 minute.',
        'Perform progressive warm-up sets (3–5 reps, rest 2 min; 2–3 reps, rest 2–4 min).',
        'Maintain a neutral spine and track knees over toes.',
        'Prefer a supervised submaximal set (3–10 reps) for safe Epley 1RM estimation.',
        'Record weight lifted (kg) and clean full-depth repetitions.',
      ],
      safetyPrecautions: [
        'Use two spotters or adjustable safety bars for barbell back squats (NSCA 3rd Ed., p. 254).',
        'Never round the lumbar spine or lift heels under load.',
        'Avoid maximal 1RM testing without mature technique and supervision (NSCA p. 396; LTAD p. 52).',
        'Stop immediately if knee, hip, or lower-back pain occurs.',
      ],
      references: [
        'NSCA Essentials of Strength Training & Conditioning (3rd Ed.), pp. 254, 350–351, 396',
        'Long Term Athlete Development, p. 52',
      ],
    ),
    StrengthExerciseSpec(
      id: 'calf_raise',
      muscleGroup: 'Calf',
      name: 'Calf Raise',
      summary:
          'Ankle plantar-flexion strength test supporting take-off stiffness and jump push-off.',
      equipment: [
        'Flat non-slip floor or sturdy low step',
        'Optional dumbbells/barbell/machine resistance',
      ],
      cameraPlacement:
          'Side view capturing hips, knees, ankles, and feet against a contrasting background.',
      startingPosition:
          'Standing tall with knees nearly straight (~165–180°), balanced across both forefeet.',
      endingPosition:
          'Controlled rise to peak plantar flexion, brief pause, and smooth lower to neutral.',
      steps: [
        'Warm up ankles with light bounces and unloaded raises.',
        'Keep knees straight and torso upright throughout the rep.',
        'Press upward smoothly through the balls of the feet.',
        'Lower under control without bouncing at the bottom.',
        'Enter resistance (kg) and clean reps for Epley 1RM estimation.',
      ],
      safetyPrecautions: [
        'Use submaximal sets (8–12 reps); avoid true 1RM ankle-loading tests.',
        'Use a stable non-slip surface to protect the Achilles tendon.',
        'Stop if Achilles, calf, or plantar foot pain occurs.',
      ],
      references: [
        'NSCA Essentials of Strength Training & Conditioning (3rd Ed.), p. 396',
        'Introduction to Sports Biomechanics (2nd Ed.), p. 46',
      ],
    ),
    StrengthExerciseSpec(
      id: 'deadlift',
      muscleGroup: 'Back',
      name: 'Deadlift',
      summary:
          'Posterior-chain hip-hinge strength test supporting explosive drive in throws and jumps.',
      equipment: [
        'Barbell, bumper/weight plates, and safety collars',
        'Flat lifting platform or solid non-slip floor',
      ],
      cameraPlacement:
          'Side view (90° to barbell plane) capturing shoulders, hips, knees, ankles, and spine line.',
      startingPosition:
          'Bar over midfoot, feet hip-width apart, hips hinged back, flat neutral spine.',
      endingPosition:
          'Hips and knees extend together to tall standing lockout without leaning backward.',
      steps: [
        'Warm up with hip-hinge drills and 5–10 light repetitions.',
        'Keep the bar close to the shins, flatten the back, and engage lats.',
        'Drive smoothly through the floor while keeping the bar close to the body.',
        'Lock out upright, then hinge hips back to lower under control.',
        'Use a supervised submaximal set (3–8 reps) for Epley 1RM estimation.',
      ],
      safetyPrecautions: [
        'Never lift with a rounded lumbar spine or jerk the bar off the floor.',
        'Avoid hyperextending the lower back at lockout.',
        'Keep bystanders clear of the lifting platform.',
      ],
      references: [
        'NSCA Essentials of Strength Training & Conditioning (3rd Ed.), pp. 342–343, 396',
        'IAAF Introduction to Coaching',
      ],
    ),
  ];

  static const List<FitnessTestSpec> assessments = [
    FitnessTestSpec(
      id: 'vertical_jump',
      category: 'Explosive Power',
      name: 'Vertical Jump Test',
      shortName: 'Vertical Jump',
      unit: 'cm',
      icon: Icons.arrow_upward_rounded,
      requiresCalibration: true,
      summary:
          'Measures lower-body explosive power as the vertical distance between standing reach and peak jump reach.',
      equipment: [
        'Smooth wall or commercial jump device (e.g., Vertec)',
        'Flat non-slip floor with good traction',
        'Measuring tape or visible vertical calibration reference',
        'Optional chalk of contrasting color',
      ],
      cameraPlacement:
          'Place the camera 2.5–3.5 m away, perpendicular (90°) to the jump plane at waist-to-chest height so feet and peak outstretched hand stay visible.',
      startingPosition:
          'Side-on stance (~15 cm from wall if using wall-and-chalk), both feet flat, dominant arm extended fully overhead.',
      endingPosition:
          'Countermovement jump (no stutter step) to maximum overhead reach, landing softly on both feet.',
      steps: [
        'Complete a 5-minute dynamic lower-body warm-up.',
        'Record standing reach with both feet flat and arm extended overhead.',
        'Ensure a known vertical calibration reference (cm) is in the same plane.',
        'Perform a smooth countermovement jump without a stutter step.',
        'Best of 3 trials is typically recorded to the nearest 1.0 cm (NSCA p. 256).',
      ],
      safetyPrecautions: [
        'Use a dry, flat, non-slip landing surface and adequate ceiling clearance.',
        'Land softly with bent knees and hips.',
        'Do not test when fatigued or with acute ankle, knee, or back pain.',
      ],
      biomechanics:
          'Ballistic countermovement jump phases: preparation (eccentric lowering storing elastic energy), action (synchronized hip, knee, and ankle extension), and recovery/landing (Bartlett, 2nd Ed., p. 46). Keep the camera perpendicular to avoid parallax error (p. 124–129).',
      scoringMethod:
          'Jump Height (cm) = Peak Reach − Standing Reach (calibrated via reference height or direct wall tape reading).',
      calibrationNote:
          'Accurate centimetre output requires a calibrated physical reference (tape/wall mark) in the same plane as the athlete.',
      references: [
        'NSCA Essentials of Strength Training & Conditioning (3rd Ed.), p. 256 (Fig. 12.1)',
        'Introduction to Sports Biomechanics (2nd Ed.), pp. 46, 124–129',
      ],
    ),
    FitnessTestSpec(
      id: 'one_rm',
      category: 'Strength',
      name: 'One Repetition Maximum (1RM)',
      shortName: '1RM Strength',
      unit: 'kg',
      icon: Icons.fitness_center_rounded,
      requiresCalibration: false,
      summary:
          'Assesses maximal strength across six exercises using supervised submaximal sets and the Epley formula.',
      equipment: [
        'Exercise-specific equipment (barbell, dumbbells, cable, rack)',
        'Safety collars and adjustable safety bars',
        'Trained spotter(s) for barbell compound lifts',
      ],
      cameraPlacement:
          'Perpendicular (90°) side view keeping working joints (shoulders, elbows/hips, knees, ankles) visible for posture verification.',
      startingPosition:
          'Balanced, neutral-spine setup posture specific to the selected exercise.',
      endingPosition:
          'Controlled completion of clean repetitions and full return to starting posture.',
      steps: [
        'Select one of the 6 strength exercises below.',
        'Complete light warm-up sets with 1–2 min rest before testing.',
        'Verify starting posture using the live camera check.',
        'Perform a clean supervised submaximal set (recommended 1–10 reps).',
        'Enter weight lifted (kg) and clean reps to calculate Epley estimated 1RM.',
      ],
      safetyPrecautions: [
        'Use spotters: 1 for Bench Press, 2 (or safety bars) for Back Squat (NSCA p. 254).',
        'Prefer submaximal estimation (up to 10RM) over true 1RM for novices or youth (NSCA p. 396; LTAD p. 52).',
        'Stop immediately if technique breaks down or joint pain occurs.',
      ],
      biomechanics:
          'Vector dot-product joint angles across BlazePose landmarks verify alignment and controlled range of motion during lowering and lifting phases.',
      scoringMethod:
          'Epley Formula: Estimated 1RM = Weight × (1 + Reps ÷ 30) for Reps > 1 (or Weight when Reps = 1).',
      calibrationNote:
          'No visual pixel-to-cm calibration needed; enter exact resistance (kg) and clean repetitions.',
      references: [
        'NSCA Essentials of Strength Training & Conditioning (3rd Ed.), pp. 254, 342–351, 396',
        'Long Term Athlete Development, p. 52',
      ],
    ),
    FitnessTestSpec(
      id: 'sit_and_reach',
      category: 'Flexibility',
      name: 'Sit and Reach Test',
      shortName: 'Sit & Reach',
      unit: 'cm',
      icon: Icons.accessibility_new_rounded,
      requiresCalibration: true,
      summary:
          'Evaluates lower-back and hamstring flexibility through a slow, controlled forward reach.',
      equipment: [
        'Measuring stick/tape taped to floor with cross-tape at 38 cm (15 in), OR standard box',
        'Flat floor mat',
      ],
      cameraPlacement:
          'Side view (90° perpendicular) at seated hip height showing head, shoulders, arms, hips, knees, and feet/scale.',
      startingPosition:
          'Seated shoeless, legs straight (knees extended), feet ~30 cm apart, heels touching the 38 cm mark.',
      endingPosition:
          'Slowly exhale and reach forward smoothly with adjacent hands, holding momentarily.',
      steps: [
        'Perform 3–5 minutes of nonballistic hamstring and lower-back warm-up.',
        'Keep the same test method (stick/tape vs. box) across retests (NSCA p. 267).',
        'Sit shoeless with straight knees and heels at the 38 cm (15 in) line.',
        'Keep hands side-by-side and reach slowly forward while exhaling.',
        'Best of 3 trials is recorded to the nearest 1 cm.',
      ],
      safetyPrecautions: [
        'Never bounce or use ballistic jerking motions.',
        'Stop immediately if sharp lower-back or hamstring pain occurs.',
        'Keep knees extended without forcing painful hyperextension.',
      ],
      biomechanics:
          'Combines hip flexion (hamstring extensibility) with lumbar-thoracic flexion. BlazePose verifies knee extension angle (~160–180°) during the reach.',
      scoringMethod:
          'Reach (cm) relative to the 38 cm heel-line reference. Scores below 38 cm indicate fingertips did not reach the soles of the feet (NSCA p. 267).',
      calibrationNote:
          'Enter your verified stick/box reading (cm) or calibrate camera scale along the measuring stick.',
      references: [
        'NSCA Essentials of Strength Training & Conditioning (3rd Ed.), p. 267 (Fig. 12.10)',
      ],
    ),
    FitnessTestSpec(
      id: 'ruler_drop',
      category: 'Reaction Time',
      name: 'Ruler Drop Test',
      shortName: 'Ruler Drop',
      unit: 'ms',
      icon: Icons.bolt_rounded,
      requiresCalibration: true,
      summary:
          'Measures simple visual reaction time from ruler release to catching movement.',
      equipment: [
        '30 cm (or 50 cm) rigid ruler with clear markings',
        'Assistant to drop the ruler unpredictably',
        'Chair/table for forearm support',
      ],
      cameraPlacement:
          'Close side view against a plain background keeping both the full ruler and catching hand visible under even lighting.',
      startingPosition:
          'Forearm supported with thumb and index finger 1–2 cm beside the 0 cm mark.',
      endingPosition:
          'Fingers pinch and stop the falling ruler as quickly as possible.',
      steps: [
        'Align camera perpendicular to the drop path with uniform lighting.',
        'Place fingers open beside the 0 cm end without touching the ruler.',
        'Drop unpredictably with no countdown.',
        'Capture release/catch via OpenCV frame timing OR enter exact catch distance (cm).',
        'Perform 3–5 trials to assess consistency.',
      ],
      safetyPrecautions: [
        'Use a lightweight ruler without sharp edges.',
        'Keep the floor area clear below the ruler.',
      ],
      biomechanics:
          'Free-fall kinematics: d = ½ · g · t² → reaction time t = √(2d / g) where g = 9.80665 m/s². Standard 30 fps phones have ~±17 ms frame quantization.',
      scoringMethod:
          'Reaction time (ms) = √(2 × drop_distance_m ÷ 9.80665) × 1000, or (catch_frame − release_frame) ÷ fps × 1000.',
      calibrationNote:
          'Provide the exact ruler catch mark (cm) or frame timing + FPS for accurate millisecond output.',
      references: [
        'Physics free-fall kinematics (standard Ruler Drop protocol)',
        'Introduction to Sports Biomechanics (2nd Ed.), p. 129 (frame rate / aliasing)',
      ],
    ),
    FitnessTestSpec(
      id: 'y_balance',
      category: 'Balance',
      name: 'Y-Balance Test',
      shortName: 'Y-Balance',
      unit: '% LL',
      icon: Icons.balance_rounded,
      requiresCalibration: true,
      summary:
          'Evaluates dynamic single-leg balance across Anterior, Posteromedial, and Posterolateral directions.',
      equipment: [
        'Three floor tape strips arranged in a Y (ANT, PM 135°, PL 135°)',
        'Measuring tape for reach lines and stance limb length',
        'Flat non-slip surface',
      ],
      cameraPlacement:
          'Elevated front-diagonal view capturing the floor Y-grid, stance foot, hips, torso, and reaching foot.',
      startingPosition:
          'Single-leg stance at Y center, hands on hips, knee slightly bent for stability.',
      endingPosition:
          'Controlled reach tap along ANT, PM, and PL lines returning smoothly to center.',
      steps: [
        'Measure stance limb length (ASIS to medial malleolus) in cm.',
        'Perform brief practice reaches in all 3 directions.',
        'Keep hands on hips and stance heel flat during each reach.',
        'Record valid reach distances (cm) for Anterior, Posteromedial, and Posterolateral.',
        'Repeat on the opposite leg to monitor symmetry.',
      ],
      safetyPrecautions: [
        'Test on a flat, clear, non-slip surface.',
        'Stop if dizziness, ankle instability, or joint pain occurs.',
        'Do not lean body weight onto the reaching foot.',
      ],
      biomechanics:
          'Integrates ankle, knee, hip, and trunk stability to keep the center of mass over a single-leg base of support while reaching.',
      scoringMethod:
          'Composite Score (% LL) = ((ANT + PM + PL) ÷ (3 × Limb Length)) × 100.',
      calibrationNote:
          'Requires measured reach distances (cm) from the floor tape plus athlete limb length (cm).',
      references: [
        'Standard Y-Balance / Star Excursion protocol (supplemented alongside balance references in Corrective Exercise & Solberg)',
        'Introduction to Sports Biomechanics (2nd Ed.), pp. 124–129',
      ],
    ),
    FitnessTestSpec(
      id: 'wall_toss',
      category: 'Coordination',
      name: 'Alternate-Hand Wall Toss Test',
      shortName: 'Wall Toss',
      unit: 'catches',
      icon: Icons.sports_baseball_outlined,
      requiresCalibration: false,
      summary:
          'Evaluates hand-eye coordination and bilateral timing by counting alternating catches against a wall in 30 seconds.',
      equipment: [
        'Tennis ball (or high-contrast soft ball)',
        'Smooth unobstructed wall',
        'Floor line taped 2 m from the wall',
        '30-second timer',
      ],
      cameraPlacement:
          'Diagonal side view showing the wall bounce zone, ball path, athlete torso, and both hands against a plain background.',
      startingPosition:
          'Standing behind the 2 m line facing the wall, holding the ball in one hand with both hands ready.',
      endingPosition:
          'Continuous alternating underarm throws and opposite-hand catches until the 30 s timer finishes.',
      steps: [
        'Mark a throwing line 2 m from a flat, plain wall.',
        'Verify athlete, both hands, and ball are visible in camera frame.',
        'Throw underarm with one hand and catch with the opposite hand.',
        'Immediately throw back with the catching hand and alternate.',
        'Count only clean alternating catches completed in 30 seconds.',
      ],
      safetyPrecautions: [
        'Use a tennis ball or soft ball away from fragile items and bystanders.',
        'Keep stable, non-slip footing behind the 2 m line.',
        'Stop if shoulder or wrist discomfort occurs.',
      ],
      biomechanics:
          'Assesses visuomotor reaction, spatial trajectory estimation, and alternating bilateral upper-limb coordination using OpenCV ball motion tracking.',
      scoringMethod: 'Total clean alternating catches within 30 seconds.',
      calibrationNote:
          'No spatial cm scale required. Good lighting and wall-to-ball contrast improve OpenCV tracking.',
      references: [
        'Standard Alternate-Hand Wall Toss protocol (supplemented alongside coordination references in Therapeutic Exercise & Solberg)',
      ],
    ),
  ];

  static FitnessTestSpec byId(String id) =>
      assessments.firstWhere((e) => e.id == id);

  static StrengthExerciseSpec exerciseById(String id) =>
      strengthExercises.firstWhere((e) => e.id == id);
}
