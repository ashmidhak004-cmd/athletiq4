"""Scientific knowledge base for AthletiQ Fitness Assessments.

Grounded strictly in the faculty-provided PDF references inspected for this
project. Does not fabricate normative tables or invent testing standards.
"""

from typing import Any

STRENGTH_EXERCISES: list[dict[str, Any]] = [
    {
        "id": "bench_press",
        "muscle_group": "Chest",
        "name": "Bench Press",
        "summary": "Upper-body horizontal pressing strength test commonly used for throwing-event athletes.",
        "equipment": [
            "Flat bench with rack",
            "Barbell, weight plates, and safety collars",
            "Trained spotter (required for heavy attempts)",
        ],
        "camera_placement": "Side view (90° perpendicular to the barbell path) at bench height, capturing shoulders, elbows, wrists, and hips.",
        "starting_position": "Supine on bench with feet flat, neutral spine, shoulder blades retracted, and elbows extended over the shoulders.",
        "ending_position": "Bar lowered under control to chest level (elbow angle ~75–90°) and pressed back to full controlled elbow extension.",
        "steps": [
            "Warm up with 5–10 light repetitions and rest 1 minute.",
            "Perform 2–5 repetitions at a moderate warm-up load and rest 2 minutes.",
            "Keep spotter positioned at the head end of the bench.",
            "Select a controlled submaximal load (recommended 3–10 reps) to estimate 1RM with Epley.",
            "Lower smoothly, press to lockout without bouncing off the chest.",
        ],
        "safety_precautions": [
            "Always use a trained spotter (NSCA 3rd Ed., p. 254).",
            "Do not use a false/thumbless grip.",
            "Avoid maximal 1RM attempts for novice or youth athletes; use a submaximal rep set (e.g., up to 10RM).",
            "Stop immediately if shoulder, elbow, or chest pain occurs.",
        ],
        "source_references": [
            "NSCA Essentials of Strength Training and Conditioning (3rd Ed.), pp. 254, 342–343, 396",
        ],
        "supports_rep_counting": True,
        "joint_angle_targets": {
            "elbow_bottom_deg": [65, 105],
            "elbow_top_deg": [155, 180],
        },
    },
    {
        "id": "biceps_curl",
        "muscle_group": "Biceps",
        "name": "Biceps Curl",
        "summary": "Elbow-flexor assistance strength evaluation supporting upper-limb control in throwing and blocking.",
        "equipment": [
            "Dumbbells or EZ/straight barbell with collars",
            "Non-slip standing surface",
        ],
        "camera_placement": "Side-oblique view (perpendicular to elbow flexion plane), showing shoulder, elbow, wrist, hip, and knee.",
        "starting_position": "Standing tall with feet shoulder-width apart, neutral spine, elbows close to torso, and arms extended downward.",
        "ending_position": "Forearms curled upward until elbows are fully flexed (~35–60°) without excessive trunk lean.",
        "steps": [
            "Perform a light warm-up set of 5–10 controlled repetitions.",
            "Keep upper arms pinned close to the ribcage throughout the movement.",
            "Curl smoothly without swinging the lower back or shrugging shoulders.",
            "Lower slowly back to full elbow extension before starting the next rep.",
            "Enter the load lifted and completed clean repetitions for Epley 1RM estimation.",
        ],
        "safety_precautions": [
            "Use submaximal loads (6–10 reps) rather than single-rep maximal curls to protect the elbow tendons.",
            "Avoid lumbar hyperextension or momentum swinging.",
            "Stop if sharp wrist, elbow, or anterior shoulder discomfort appears.",
        ],
        "source_references": [
            "NSCA Essentials of Strength Training and Conditioning (3rd Ed.), p. 396 (submaximal 10RM estimation guidance)",
            "Introduction to Sports Biomechanics (2nd Ed.), Figure 1.3 (elbow flexion in sagittal plane)",
        ],
        "supports_rep_counting": True,
        "joint_angle_targets": {
            "elbow_bottom_deg": [150, 180],
            "elbow_top_deg": [30, 70],
        },
    },
    {
        "id": "triceps_pushdown",
        "muscle_group": "Triceps",
        "name": "Triceps Pushdown",
        "summary": "Elbow-extensor strength evaluation relevant to explosive push-off and implement release.",
        "equipment": [
            "High cable pulley with straight bar or rope attachment",
            "Non-slip standing surface",
        ],
        "camera_placement": "Side view (perpendicular to elbow extension plane), showing shoulder, elbow, wrist, and hip.",
        "starting_position": "Standing tall with slight hip hinge, elbows tucked beside the torso and flexed (~80–100°).",
        "ending_position": "Arms extended smoothly downward to ~160–180° elbow angle without drifting shoulders forward.",
        "steps": [
            "Warm up with 5–10 light repetitions.",
            "Anchor elbows beside the torso and brace the trunk.",
            "Extend forearms downward under control until arms are straight.",
            "Return smoothly to ~90° elbow flexion without letting the stack slam.",
            "Enter the resistance used and clean reps for Epley 1RM estimation.",
        ],
        "safety_precautions": [
            "Use controlled submaximal sets (6–12 reps); avoid true 1RM isolation testing on cables.",
            "Avoid locking elbows violently or leaning body weight over the bar.",
            "Maintain neutral wrists throughout the press.",
        ],
        "source_references": [
            "NSCA Essentials of Strength Training and Conditioning (3rd Ed.), p. 396 (submaximal estimation principle)",
            "Introduction to Sports Biomechanics (2nd Ed.), Figure 1.3 (elbow plane tracking)",
        ],
        "supports_rep_counting": True,
        "joint_angle_targets": {
            "elbow_top_deg": [70, 110],
            "elbow_bottom_deg": [155, 180],
        },
    },
    {
        "id": "squat",
        "muscle_group": "Legs",
        "name": "Squat",
        "summary": "Core lower-body maximal/submaximal strength assessment directly tied to jumping and throwing drive.",
        "equipment": [
            "Squat rack with adjustable safety bars",
            "Barbell, weight plates, and collars (or bodyweight/goblet alternative for novices)",
            "Two trained spotters for heavy barbell attempts",
            "Flat, solid non-slip floor",
        ],
        "camera_placement": "Side view (90° to movement plane) showing head, shoulders, hips, knees, and ankles in frame.",
        "starting_position": "Standing upright, feet shoulder-width apart, toes slightly out, neutral spine, hips and knees extended.",
        "ending_position": "Controlled descent until thighs reach near parallel (or pain-free depth) with heels flat, then drive up to standing.",
        "steps": [
            "Complete a general warm-up plus 5–10 light squat repetitions and rest 1 minute.",
            "Complete progressive warm-up sets (3–5 reps, rest 2 min; 2–3 reps, rest 2–4 min).",
            "Maintain a braced neutral trunk and keep knees tracking over the toes.",
            "For safety, prefer a supervised submaximal set (e.g., 3–10 reps) for Epley 1RM estimation.",
            "Record weight lifted and clean full-depth repetitions.",
        ],
        "safety_precautions": [
            "NSCA recommends two spotters or adjustable safety bars for barbell back squat tests (p. 254).",
            "Never round the lumbar spine or allow heels to lift under load.",
            "Avoid true 1RM testing without established technique and supervision (NSCA p. 396; LTAD p. 52).",
            "Stop immediately if knee, hip, or lower-back pain occurs.",
        ],
        "source_references": [
            "NSCA Essentials of Strength Training and Conditioning (3rd Ed.), pp. 254, 350–351, 396",
            "Long Term Athlete Development, p. 52 (developmental progression)",
        ],
        "supports_rep_counting": True,
        "joint_angle_targets": {
            "knee_bottom_deg": [70, 115],
            "knee_top_deg": [158, 180],
            "hip_bottom_deg": [65, 115],
        },
    },
    {
        "id": "calf_raise",
        "muscle_group": "Calf",
        "name": "Calf Raise",
        "summary": "Ankle plantar-flexion strength assessment supporting take-off stiffness and push-off in jumping.",
        "equipment": [
            "Flat floor or sturdy low step",
            "Optional dumbbells/barbell/machine load with secure footing",
        ],
        "camera_placement": "Side view capturing hips, knees, ankles, and feet against a contrasting background.",
        "starting_position": "Standing tall with knees nearly straight (~165–180°), weight balanced across both forefeet.",
        "ending_position": "Controlled rise onto the balls of the feet to peak plantar flexion, pause briefly, and lower smoothly.",
        "steps": [
            "Warm up ankles with light bounces and unloaded raises.",
            "Stand tall with core braced and hold support lightly if needed for balance.",
            "Press upward through the balls of the feet without bending the knees.",
            "Lower under control until heels lightly touch the floor or neutral depth.",
            "Enter the added load (or bodyweight + load) and clean repetitions completed.",
        ],
        "safety_precautions": [
            "Use submaximal sets (8–12 reps); avoid true 1RM ankle-loading tests.",
            "Use a stable non-slip surface and avoid bouncing at the bottom to protect the Achilles tendon.",
            "Stop if Achilles, calf, or plantar foot pain occurs.",
        ],
        "source_references": [
            "NSCA Essentials of Strength Training and Conditioning (3rd Ed.), p. 396 (submaximal estimation principle)",
            "Introduction to Sports Biomechanics (2nd Ed.), p. 46 (synchronized plantar flexion in jumping)",
        ],
        "supports_rep_counting": True,
        "joint_angle_targets": {
            "knee_deg": [155, 180],
        },
    },
    {
        "id": "deadlift",
        "muscle_group": "Back",
        "name": "Deadlift",
        "summary": "Posterior-chain and hip-hinge strength assessment supporting triple extension in throws and jumps.",
        "equipment": [
            "Barbell, bumper/weight plates, and safety collars",
            "Flat lifting platform or solid non-slip floor",
        ],
        "camera_placement": "Side view (90° to barbell plane) capturing shoulders, hips, knees, ankles, and spine line.",
        "starting_position": "Bar over midfoot, feet hip-width apart, hips hinged back, flat neutral spine, shoulders slightly ahead of the bar.",
        "ending_position": "Drive through the floor extending hips and knees together to tall standing lockout without leaning back.",
        "steps": [
            "Warm up with hip-hinge drills and 5–10 light repetitions.",
            "Set bar close to shins, flatten the back, and engage lats before lifting.",
            "Lift smoothly keeping the bar close to the body throughout ascent.",
            "Reach full hip/knee lockout, then hinge hips back to lower under control.",
            "Use a supervised submaximal rep set (e.g., 3–8 reps) to calculate estimated 1RM via Epley.",
        ],
        "safety_precautions": [
            "Never pull with a rounded lumbar spine or jerk the bar off the floor.",
            "Avoid hyperextending the lower back at lockout.",
            "Use submaximal estimation if the athlete lacks mature deadlift technique (NSCA p. 396).",
            "Keep bystanders clear of the lifting platform.",
        ],
        "source_references": [
            "NSCA Essentials of Strength Training and Conditioning (3rd Ed.), pp. 342–343, 396",
            "IAAF Introduction to Coaching (strength/deadlift technique references)",
        ],
        "supports_rep_counting": True,
        "joint_angle_targets": {
            "hip_start_deg": [50, 105],
            "hip_top_deg": [160, 180],
            "knee_top_deg": [160, 180],
        },
    },
]

ASSESSMENTS_CATALOG: list[dict[str, Any]] = [
    {
        "id": "vertical_jump",
        "category": "Explosive Power",
        "name": "Vertical Jump Test",
        "short_name": "Vertical Jump",
        "unit": "cm",
        "requires_calibration": True,
        "calibration_label": "Scale (pixels per cm) or known reference height",
        "summary": "Measures lower-body explosive power (high-speed strength) as the vertical displacement between standing reach and peak jump reach.",
        "equipment": [
            "Smooth wall or commercial jump device (e.g., Vertec)",
            "Flat non-slip floor with good traction",
            "Measuring tape/stick or visible reference scale for camera calibration",
            "Optional chalk of contrasting color (NSCA wall-and-chalk method)",
        ],
        "camera_placement": "Place camera 2.5–3.5 m away, perpendicular (90°) to the jump plane at roughly waist-to-chest height so floor, feet, and peak outstretched fingertips remain visible (minimizing parallax error).",
        "starting_position": "Stand side-on (~15 cm from wall if using wall-and-chalk), both feet flat on the floor, dominant arm extended fully overhead to record standing reach.",
        "ending_position": "After a quick countermovement (no stutter step), jump vertically reaching highest point with dominant hand, then land softly on both feet.",
        "steps": [
            "Complete a 5-minute dynamic lower-body warm-up.",
            "Stand flat-footed with full body and overhead fingertips in the camera frame to capture standing reach.",
            "Place a known vertical calibration reference (e.g., wall mark or tape) in the same plane as the jumper.",
            "Perform a smooth countermovement jump without a preparatory stutter step.",
            "Best of 3 trials is typically recorded to the nearest 1.0 cm (NSCA 3rd Ed., p. 256).",
        ],
        "safety_precautions": [
            "Ensure a dry, flat, non-slip landing surface and adequate ceiling clearance.",
            "Land with softly bent knees and hips to absorb impact.",
            "Do not test when fatigued or with acute ankle, knee, or lower-back pain.",
        ],
        "biomechanics": "Countermovement jumping is a ballistic movement with three phases: preparation (eccentric lowering storing elastic energy), action (synchronized hip, knee, and ankle extension), and recovery/landing (Bartlett, 2nd Ed., p. 46). Accurate 2D camera measurements require placing the camera perpendicular to the motion plane and calibrating scale in the same plane to avoid perspective/parallax distortion (Bartlett, p. 124–129).",
        "scoring_method": "Jump Height (cm) = Peak Reach − Standing Reach (calibrated from pixel displacement ÷ px_per_cm). Uncalibrated sessions report relative pixel displacement only.",
        "calibration_requirement": "Required for physical cm accuracy: provide a measured vertical reference height (in cm) visible in the plane of motion.",
        "source_references": [
            "NSCA Essentials of Strength Training and Conditioning (3rd Ed.), p. 256 (Figure 12.1)",
            "Introduction to Sports Biomechanics (2nd Ed.), pp. 46, 124–129",
        ],
    },
    {
        "id": "one_rm",
        "category": "Strength",
        "name": "One Repetition Maximum (1RM)",
        "short_name": "1RM Strength",
        "unit": "kg",
        "requires_calibration": False,
        "calibration_label": "No visual scale required (weight & reps inputs)",
        "summary": "Assesses maximal muscular strength across six key exercises using supervised submaximal repetition sets and the Epley estimation formula.",
        "equipment": [
            "Exercise-specific resistance equipment (barbell, dumbbells, cable pulley, rack)",
            "Safety collars and adjustable safety bars",
            "Trained spotter(s) for barbell compound lifts",
        ],
        "camera_placement": "Place camera perpendicular (90°) to the primary plane of motion so shoulders, elbows/hips, knees, and ankles stay visible for posture verification.",
        "starting_position": "Stable, balanced setup posture specific to the selected exercise with neutral spine and controlled grip.",
        "ending_position": "Full controlled return to the starting position after completing all clean repetitions without form breakdown.",
        "steps": [
            "Choose one of the six strength exercises (Bench Press, Biceps Curl, Triceps Pushdown, Squat, Calf Raise, Deadlift).",
            "Warm up with 5–10 light reps and rest 1 minute; progress with controlled warm-up sets.",
            "Verify starting posture in the live camera frame.",
            "Perform a clean, supervised submaximal set (recommended 1–10 reps) while posture/reps are tracked.",
            "Enter the exact weight lifted (kg) and clean reps completed to compute estimated 1RM via Epley.",
        ],
        "safety_precautions": [
            "Use spotters: 1 for Bench Press, 2 (or safety bars) for Back Squat (NSCA 3rd Ed., p. 254).",
            "Prefer submaximal estimation (e.g., up to 10RM) over true 1RM for novices or developing athletes (NSCA p. 396; LTAD p. 52).",
            "Never hold breath excessively against a closed glottis (avoid prolonged Valsalva strain).",
            "Stop immediately if technique breaks down or joint/spine pain occurs.",
        ],
        "biomechanics": "Strength tests rely on joint-angle control along the sagittal or pressing plane. Vector dot-product angles across BlazePose landmarks verify joint alignment and full range of motion during eccentric lowering and concentric lifting.",
        "scoring_method": "Epley Formula: Estimated 1RM = Weight × (1 + Reps ÷ 30) for Reps > 1 (or Weight for Reps = 1). Best accuracy occurs at ≤ 10 repetitions.",
        "calibration_requirement": "No spatial pixel-to-cm calibration required. User inputs exact load (kg) and clean repetitions.",
        "source_references": [
            "NSCA Essentials of Strength Training and Conditioning (3rd Ed.), pp. 254, 342–351, 396",
            "Long Term Athlete Development, p. 52",
        ],
        "exercises": STRENGTH_EXERCISES,
    },
    {
        "id": "sit_and_reach",
        "category": "Flexibility",
        "name": "Sit and Reach Test",
        "short_name": "Sit & Reach",
        "unit": "cm",
        "requires_calibration": True,
        "calibration_label": "Scale (pixels per cm) along measuring stick/box",
        "summary": "Evaluates lower-back and hamstring flexibility via a slow, controlled forward reach from a seated long-leg position.",
        "equipment": [
            "Measuring tape/stick taped to the floor with cross-tape at 38 cm (15 in), OR standard sit-and-reach box",
            "Flat floor mat",
        ],
        "camera_placement": "Place camera side-on (90° perpendicular) at seated hip height so head, shoulders, arms, hips, knees, and feet/scale are all visible.",
        "starting_position": "Seated shoeless on the floor with legs straight, knees extended (~165–180°), feet ~30 cm (12 in) apart, heels touching the 38 cm mark.",
        "ending_position": "Slowly exhale and reach forward smoothly with both hands adjacent (no jerking/bouncing), holding the farthest point momentarily.",
        "steps": [
            "Perform 3–5 minutes of nonballistic hamstring and lower-back warm-up (NSCA 3rd Ed., p. 267).",
            "Maintain the same test method (stick/tape vs. box) across retests for consistency.",
            "Sit shoeless with straight knees and heels at the 38 cm (15 in) line.",
            "Keep hands side-by-side and reach smoothly forward while exhaling.",
            "Hold the peak position briefly; best of 3 trials is recorded to the nearest 1 cm.",
        ],
        "safety_precautions": [
            "Never bounce or use ballistic jerking motions.",
            "Stop immediately if sharp lower-back, sciatic, or hamstring pain occurs.",
            "Keep knees gently extended without forcing painful hyperextension.",
        ],
        "biomechanics": "Forward reach integrates hip flexion (hamstring extensibility) and lumbar-thoracic flexion. BlazePose verifies knee extension (~165–180°) and monitors trunk/hip flexion angle smoothly during the reach.",
        "scoring_method": "Reach (cm) = 38 cm heel-line reference + calibrated horizontal displacement beyond heels (or direct box/stick reading). Scores < 38 cm indicate fingertips did not reach the soles of the feet (NSCA p. 267).",
        "calibration_requirement": "Required for camera-based cm output: calibrate px_per_cm using the visible tape/stick or box edge in the sagittal plane.",
        "source_references": [
            "NSCA Essentials of Strength Training and Conditioning (3rd Ed.), p. 267 (Figure 12.10)",
        ],
    },
    {
        "id": "ruler_drop",
        "category": "Reaction Time",
        "name": "Ruler Drop Test",
        "short_name": "Ruler Drop",
        "unit": "ms",
        "requires_calibration": True,
        "calibration_label": "Ruler length / known vertical scale (cm) & FPS",
        "summary": "Measures simple visual reaction time by tracking how quickly an athlete catches a vertically released ruler.",
        "equipment": [
            "30 cm (or 50 cm) rigid ruler with clear contrasting markings",
            "Assistant to hold and drop the ruler unpredictably",
            "Chair or table for consistent forearm support",
        ],
        "camera_placement": "Side view close enough to clearly keep both the full ruler length and the catching hand/fingers in frame with uniform lighting and high frame rate.",
        "starting_position": "Forearm supported with thumb and index finger positioned 1–2 cm on either side of the 0 cm mark at the bottom of the hanging ruler.",
        "ending_position": "Fingers pinch and stop the falling ruler as quickly as possible after release.",
        "steps": [
            "Position the camera perpendicular to the ruler drop plane against a plain contrasting background.",
            "Align thumb and index finger level with the 0 cm end of the ruler without touching it.",
            "Release the ruler without verbal countdown or predictable rhythm.",
            "Capture release and catch using high-FPS OpenCV frame analysis or record the exact catch mark (cm).",
            "Repeat 3–5 trials and review consistent reaction time (ms).",
        ],
        "safety_precautions": [
            "Use a lightweight plastic/wooden ruler without sharp edges.",
            "Ensure fingers remain open and clear of the falling path except for pinching.",
            "Keep the testing area clear below the ruler.",
        ],
        "biomechanics": "Free-fall kinematics governs vertical drop distance: d = ½ · g · t², yielding reaction time t = √(2d / g) where g = 9.80665 m/s². High-FPS OpenCV frame-diff/edge tracking detects motion onset and stop independently of BlazePose.",
        "scoring_method": "Reaction time (ms) = √(2 × drop_distance_m ÷ 9.80665) × 1000, OR (catch_frame − release_frame) ÷ fps × 1000 when exact frames are captured.",
        "calibration_requirement": "Provide either measured catch distance (cm) or frame timestamps + camera FPS. Note: standard 30 fps phones have ~33 ms frame quantization.",
        "source_references": [
            "Physics free-fall kinematics (standard Ruler Drop protocol; supplemented beyond the PDF set)",
            "Introduction to Sports Biomechanics (2nd Ed.), p. 129 (frame rate / aliasing considerations)",
        ],
    },
    {
        "id": "y_balance",
        "category": "Balance",
        "name": "Y-Balance Test",
        "short_name": "Y-Balance",
        "unit": "% LL",
        "requires_calibration": True,
        "calibration_label": "Floor tape scale (px/cm) + athlete limb length (cm)",
        "summary": "Evaluates dynamic single-leg balance and lower-extremity neuromuscular control across Anterior, Posteromedial, and Posterolateral reach directions.",
        "equipment": [
            "Three floor tape strips arranged in a Y (Anterior, Posteromedial 135°, Posterolateral 135°)",
            "Measuring tape (to measure reach lines and stance limb length)",
            "Flat non-slip surface",
        ],
        "camera_placement": "Elevated front-diagonal or clear wide view capturing the entire floor Y-grid, stance foot, hip/pelvis, torso, and reaching foot.",
        "starting_position": "Single-leg barefoot/minimal-shoe stance at the Y center with hands placed on hips, knee slightly bent for balance.",
        "ending_position": "Reaching foot lightly taps farthest controlled distance along each direction (ANT, PM, PL) without shifting weight, then returns smoothly to center.",
        "steps": [
            "Measure stance limb length (anterior superior iliac spine to medial malleolus) in cm.",
            "Allow brief familiarization reaches in all 3 directions (Anterior, Posteromedial, Posterolateral).",
            "Maintain hands on hips and stance heel flat while reaching.",
            "Record valid reaches for Anterior, Posteromedial, and Posterolateral (discard trials with loss of balance).",
            "Repeat on the opposite leg to check left-right symmetry.",
        ],
        "safety_precautions": [
            "Use a clear, flat, non-slip surface away from sharp objects.",
            "Stop if dizziness, ankle instability, or knee/hip pain occurs.",
            "Do not jump or lean heavily onto the reaching foot.",
        ],
        "biomechanics": "Requires coordinated ankle, knee, hip, and trunk stability to keep the center of mass over a single-leg base of support while extending the opposite limb. Composite score normalizes reach sum to limb length.",
        "scoring_method": "Composite Score (% Limb Length) = ((Anterior + Posteromedial + Posterolateral) ÷ (3 × Limb Length)) × 100.",
        "calibration_requirement": "Requires measured reach distances (cm) or calibrated floor grid scale plus athlete limb length (cm) for composite scoring.",
        "source_references": [
            "Standard Y-Balance / Star Excursion protocol (supplemented alongside balance/stability references in Corrective Exercise & Solberg)",
            "Introduction to Sports Biomechanics (2nd Ed.), pp. 124–129 (camera calibration & perspective)",
        ],
    },
    {
        "id": "wall_toss",
        "category": "Coordination",
        "name": "Alternate-Hand Wall Toss Test",
        "short_name": "Wall Toss",
        "unit": "catches",
        "requires_calibration": False,
        "calibration_label": "Visible ball color contrast against plain wall (no cm scale required)",
        "summary": "Evaluates hand-eye coordination and upper-limb timing by counting alternating throws and catches against a wall in 30 seconds.",
        "equipment": [
            "Tennis ball (or high-contrast soft ball for reliable OpenCV tracking)",
            "Smooth, flat unobstructed wall",
            "Floor line taped 2 m from the wall",
            "Timer (30 seconds standard duration)",
        ],
        "camera_placement": "Place camera diagonally to the side so the wall impact zone, ball flight path, athlete torso, and both hands are clearly visible against a plain background.",
        "starting_position": "Stand behind the 2 m floor line facing the wall, holding the ball in the dominant hand with both hands ready.",
        "ending_position": "Complete continuous alternating underarm throws and opposite-hand catches until the 30-second timer ends.",
        "steps": [
            "Mark a clear throwing line 2 m from a flat, plain wall.",
            "Verify athlete, both hands, and ball are clearly visible in the live camera frame.",
            "Throw underarm with one hand and catch with the opposite hand.",
            "Immediately throw back with the catching hand and catch with the first hand.",
            "Count only clean alternating catches completed within 30 seconds.",
        ],
        "safety_precautions": [
            "Use a tennis ball or soft ball away from fragile fixtures, glass, or bystanders.",
            "Ensure stable, non-slip footing behind the 2 m line.",
            "Stop if shoulder or wrist discomfort arises.",
        ],
        "biomechanics": "Tests rapid visuomotor perception, spatial trajectory estimation, and alternating bilateral upper-limb coordination. OpenCV color/motion tracking follows the ball trajectory and detects directional hand transitions independently of BlazePose.",
        "scoring_method": "Total clean alternating catches within 30 seconds.",
        "calibration_requirement": "No spatial cm calibration needed. Good lighting and color contrast between the ball and wall improve automated OpenCV ball tracking.",
        "source_references": [
            "Standard Alternate-Hand Wall Toss protocol (supplemented alongside hand–eye coordination references in Therapeutic Exercise / Solberg)",
        ],
    },
]


def get_catalog() -> dict[str, Any]:
    """Returns the complete fitness assessment catalog and 1RM exercise list."""
    return {
        "assessments": ASSESSMENTS_CATALOG,
        "strength_exercises": STRENGTH_EXERCISES,
    }


def get_assessment_by_id(test_id: str) -> dict[str, Any] | None:
    for item in ASSESSMENTS_CATALOG:
        if item["id"] == test_id:
            return item
    return None


def get_exercise_by_id(exercise_id: str) -> dict[str, Any] | None:
    for item in STRENGTH_EXERCISES:
        if item["id"] == exercise_id:
            return item
    return None
