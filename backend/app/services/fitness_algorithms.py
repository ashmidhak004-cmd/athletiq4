"""Pure mathematical and biomechanical algorithms for AthletiQ fitness tests.

All functions strictly validate inputs and never fabricate physical
measurements when calibration references are missing.
"""

import math
from typing import Any, Optional

GRAVITY_M_S2 = 9.80665


def calculate_angle_2d(
    a: tuple[float, float],
    b: tuple[float, float],
    c: tuple[float, float],
) -> float:
    """Computes the interior angle (degrees, 0..180) at vertex B from points A, B, C."""
    bax, bay = a[0] - b[0], a[1] - b[1]
    bcx, bcy = c[0] - b[0], c[1] - b[1]

    mag_ba = math.hypot(bax, bay)
    mag_bc = math.hypot(bcx, bcy)
    if mag_ba == 0.0 or mag_bc == 0.0:
        return 0.0

    cos_theta = (bax * bcx + bay * bcy) / (mag_ba * mag_bc)
    cos_theta = max(-1.0, min(1.0, cos_theta))
    return round(math.degrees(math.acos(cos_theta)), 1)


def calculate_epley_1rm(weight_kg: float, reps: int) -> dict[str, Any]:
    """Calculates estimated 1RM using the Epley formula.

    Epley: 1RM = weight * (1 + reps / 30) for reps > 1; equals weight for reps == 1.
    """
    if weight_kg <= 0:
        raise ValueError("Weight lifted must be greater than 0 kg.")
    if reps < 1 or reps > 30:
        raise ValueError("Repetitions must be between 1 and 30.")

    if reps == 1:
        estimated = weight_kg
    else:
        estimated = weight_kg * (1.0 + (reps / 30.0))

    estimated = round(estimated, 2)
    note = (
        "Direct 1RM attempt entered. Ensure trained supervision and safety bars."
        if reps == 1
        else (
            "Submaximal estimate using the Epley formula."
            if reps <= 10
            else "Note: Epley estimates are most accurate at 10 repetitions or fewer."
        )
    )
    return {
        "formula": "Epley",
        "weight_kg": round(weight_kg, 2),
        "reps": reps,
        "estimated_1rm_kg": estimated,
        "accuracy_note": note,
        "is_submaximal": reps > 1,
    }


def calculate_vertical_jump_height(
    standing_reach_y_px: float,
    peak_reach_y_px: float,
    px_per_cm: Optional[float] = None,
) -> dict[str, Any]:
    """Calculates vertical jump height from overhead reach pixels.

    In image coordinates Y decreases upward, so displacement = standing - peak.
    Never returns cm unless a valid positive px_per_cm calibration is supplied.
    """
    pixel_delta = round(standing_reach_y_px - peak_reach_y_px, 2)
    if pixel_delta < 0:
        pixel_delta = 0.0

    if px_per_cm is not None and px_per_cm > 0:
        height_cm = round(pixel_delta / px_per_cm, 1)
        return {
            "calibrated": True,
            "jump_height_cm": height_cm,
            "pixel_displacement": pixel_delta,
            "unit": "cm",
            "message": "Calculated using calibrated vertical scale.",
        }

    return {
        "calibrated": False,
        "jump_height_cm": None,
        "pixel_displacement": pixel_delta,
        "unit": "px",
        "message": (
            "No calibration scale supplied. Provide px_per_cm (or a measured "
            "reference height in cm) for accurate centimetre output."
        ),
    }


def calculate_sit_and_reach(
    zero_line_x_px: float,
    fingertip_x_px: float,
    px_per_cm: Optional[float] = None,
    heel_reference_cm: float = 38.0,
) -> dict[str, Any]:
    """Calculates sit-and-reach distance relative to the NSCA 38 cm heel line."""
    pixel_delta = round(fingertip_x_px - zero_line_x_px, 2)

    if px_per_cm is not None and px_per_cm > 0:
        reach_cm = round(heel_reference_cm + (pixel_delta / px_per_cm), 1)
        return {
            "calibrated": True,
            "reach_cm": reach_cm,
            "pixel_displacement": pixel_delta,
            "heel_reference_cm": heel_reference_cm,
            "unit": "cm",
            "message": "Calculated relative to the 38 cm heel-line reference (NSCA p. 267).",
        }

    return {
        "calibrated": False,
        "reach_cm": None,
        "pixel_displacement": pixel_delta,
        "heel_reference_cm": heel_reference_cm,
        "unit": "px",
        "message": (
            "No calibration scale supplied. Provide px_per_cm along the floor "
            "stick/box for accurate centimetre output."
        ),
    }


def calculate_ruler_drop_reaction_time(
    *,
    drop_distance_cm: Optional[float] = None,
    release_frame: Optional[int] = None,
    catch_frame: Optional[int] = None,
    fps: Optional[float] = None,
) -> dict[str, Any]:
    """Calculates simple reaction time in ms via free-fall physics or frame timestamps."""
    if release_frame is not None and catch_frame is not None and fps is not None:
        if fps <= 0:
            raise ValueError("Camera FPS must be positive.")
        if catch_frame <= release_frame:
            raise ValueError("Catch frame must occur after release frame.")
        dt_seconds = (catch_frame - release_frame) / fps
        return {
            "method": "opencv_frame_timing",
            "reaction_time_ms": round(dt_seconds * 1000.0, 1),
            "frames_elapsed": catch_frame - release_frame,
            "fps": fps,
            "unit": "ms",
            "calibrated": True,
            "note": f"Frame quantization uncertainty is approximately ±{round(500.0 / fps, 1)} ms.",
        }

    if drop_distance_cm is not None:
        if drop_distance_cm <= 0 or drop_distance_cm > 100:
            raise ValueError("Drop distance must be between 0 and 100 cm.")
        distance_m = drop_distance_cm / 100.0
        time_s = math.sqrt((2.0 * distance_m) / GRAVITY_M_S2)
        return {
            "method": "free_fall_physics",
            "drop_distance_cm": round(drop_distance_cm, 1),
            "reaction_time_ms": round(time_s * 1000.0, 1),
            "unit": "ms",
            "calibrated": True,
            "note": "Computed using t = sqrt(2d / g) with g = 9.80665 m/s².",
        }

    raise ValueError(
        "Provide either drop_distance_cm or (release_frame, catch_frame, fps)."
    )


def calculate_y_balance_score(
    *,
    anterior_cm: float,
    posteromedial_cm: float,
    posterolateral_cm: float,
    limb_length_cm: float,
) -> dict[str, Any]:
    """Calculates Y-Balance composite reach score normalized to stance limb length."""
    if limb_length_cm <= 0:
        raise ValueError("Limb length must be greater than 0 cm.")
    if anterior_cm < 0 or posteromedial_cm < 0 or posterolateral_cm < 0:
        raise ValueError("Reach distances cannot be negative.")

    total_reach = anterior_cm + posteromedial_cm + posterolateral_cm
    composite_pct = round((total_reach / (3.0 * limb_length_cm)) * 100.0, 1)
    return {
        "anterior_cm": round(anterior_cm, 1),
        "posteromedial_cm": round(posteromedial_cm, 1),
        "posterolateral_cm": round(posterolateral_cm, 1),
        "limb_length_cm": round(limb_length_cm, 1),
        "composite_score_pct": composite_pct,
        "unit": "% LL",
        "calibrated": True,
        "note": "Composite Score = ((ANT + PM + PL) / (3 × Limb Length)) × 100.",
    }


def _pt(landmarks: dict[str, dict[str, float]], name: str) -> Optional[tuple[float, float]]:
    lm = landmarks.get(name)
    if not lm:
        return None
    if lm.get("visibility", 0.0) < 0.5:
        return None
    return (float(lm["x"]), float(lm["y"]))


def _pick_visible_side(
    landmarks: dict[str, dict[str, float]],
    left_name: str,
    right_name: str,
) -> tuple[str, Optional[tuple[float, float]]]:
    left = landmarks.get(left_name)
    right = landmarks.get(right_name)
    l_vis = float(left.get("visibility", 0.0)) if left else 0.0
    r_vis = float(right.get("visibility", 0.0)) if right else 0.0
    if r_vis >= l_vis and r_vis >= 0.5 and right:
        return "right", (float(right["x"]), float(right["y"]))
    if l_vis >= 0.5 and left:
        return "left", (float(left["x"]), float(left["y"]))
    return "none", None


def evaluate_posture_for_test(
    test_id: str,
    landmarks: dict[str, dict[str, float]],
    exercise_id: Optional[str] = None,
) -> dict[str, Any]:
    """Rule-based visibility & joint-angle posture verification on BlazePose landmarks."""
    if not landmarks:
        return {
            "athlete_detected": False,
            "positioning_passed": False,
            "visibility_checks": {},
            "angles": {},
            "guidance": [
                "No athlete detected in frame. Ensure good lighting and step back so your body fits fully inside the frame."
            ],
        }

    side, shoulder = _pick_visible_side(landmarks, "left_shoulder", "right_shoulder")
    elbow = _pt(landmarks, f"{side}_elbow") if side != "none" else None
    wrist = _pt(landmarks, f"{side}_wrist") if side != "none" else None
    hip = _pt(landmarks, f"{side}_hip") if side != "none" else None
    knee = _pt(landmarks, f"{side}_knee") if side != "none" else None
    ankle = _pt(landmarks, f"{side}_ankle") if side != "none" else None

    visibility = {
        "shoulder": shoulder is not None,
        "elbow": elbow is not None,
        "wrist": wrist is not None,
        "hip": hip is not None,
        "knee": knee is not None,
        "ankle": ankle is not None,
    }
    angles: dict[str, float] = {}
    if shoulder and elbow and wrist:
        angles["elbow_deg"] = calculate_angle_2d(shoulder, elbow, wrist)
    if shoulder and hip and knee:
        angles["hip_deg"] = calculate_angle_2d(shoulder, hip, knee)
    if hip and knee and ankle:
        angles["knee_deg"] = calculate_angle_2d(hip, knee, ankle)

    guidance: list[str] = []
    passed = True

    if test_id == "vertical_jump":
        for part in ("shoulder", "hip", "knee", "ankle", "wrist"):
            if not visibility[part]:
                passed = False
                guidance.append(f"Keep your {part} visible in the camera frame.")
        if passed and "knee_deg" in angles and angles["knee_deg"] < 150:
            guidance.append("Stand tall with legs straight before recording standing reach.")
            passed = False

    elif test_id == "one_rm":
        if exercise_id in ("bench_press", "biceps_curl", "triceps_pushdown"):
            for part in ("shoulder", "elbow", "wrist"):
                if not visibility[part]:
                    passed = False
                    guidance.append(f"Position camera so your {part} is clearly visible.")
        else:
            for part in ("shoulder", "hip", "knee", "ankle"):
                if not visibility[part]:
                    passed = False
                    guidance.append(f"Position camera side-on so your {part} is visible.")

    elif test_id == "sit_and_reach":
        for part in ("shoulder", "hip", "knee", "ankle", "wrist"):
            if not visibility[part]:
                passed = False
                guidance.append(f"Keep your {part} visible in side view.")
        if passed and "knee_deg" in angles and angles["knee_deg"] < 160:
            passed = False
            guidance.append(
                f"Keep your knees fully extended (current knee angle: {angles['knee_deg']}°)."
            )

    elif test_id == "y_balance":
        for part in ("hip", "knee", "ankle"):
            if not visibility[part]:
                passed = False
                guidance.append(f"Step back so your stance {part} and floor grid are visible.")
        l_ankle = _pt(landmarks, "left_ankle")
        r_ankle = _pt(landmarks, "right_ankle")
        if passed and l_ankle and r_ankle:
            vertical_sep = abs(l_ankle[1] - r_ankle[1])
            if vertical_sep < 0.02:
                guidance.append("Begin in a controlled single-leg stance when ready.")

    elif test_id == "ruler_drop":
        if not visibility["wrist"] and not visibility["elbow"]:
            passed = False
            guidance.append("Keep your catching hand and the full ruler clearly in view.")

    elif test_id == "wall_toss":
        l_wrist = _pt(landmarks, "left_wrist")
        r_wrist = _pt(landmarks, "right_wrist")
        if l_wrist is None and r_wrist is None:
            passed = False
            guidance.append("Ensure both hands and the ball are visible in the frame.")
        elif l_wrist is None or r_wrist is None:
            passed = False
            guidance.append("Step back slightly so BOTH hands stay inside the camera view.")

    if passed and not guidance:
        guidance.append("Starting position verified. You are ready to begin.")

    return {
        "athlete_detected": True,
        "positioning_passed": passed,
        "visibility_checks": visibility,
        "angles": angles,
        "guidance": guidance,
    }


def build_feedback(
    test_id: str,
    result_value: Optional[float],
    unit: str,
    *,
    exercise_id: Optional[str] = None,
    calibrated: bool = True,
) -> list[str]:
    """Generates transparent, rule-based feedback without inventing clinical norms."""
    feedback: list[str] = []
    if not calibrated:
        feedback.append(
            "Measurement is uncalibrated; add a physical reference scale before comparing across sessions."
        )
        return feedback

    if result_value is None:
        return ["Complete the assessment inputs to generate your summary."]

    if test_id == "vertical_jump":
        feedback.append(f"Recorded vertical jump height: {result_value:.1f} {unit}.")
        feedback.append(
            "Retest under identical footwear, floor surface, and warm-up conditions (NSCA 3rd Ed., p. 253)."
        )
    elif test_id == "one_rm":
        label = (exercise_id or "strength").replace("_", " ").title()
        feedback.append(f"Estimated 1RM for {label}: {result_value:.1f} {unit}.")
        feedback.append(
            "Use this estimate to guide progressive training loads safely under supervision."
        )
    elif test_id == "sit_and_reach":
        feedback.append(f"Recorded reach score: {result_value:.1f} {unit}.")
        if result_value < 38.0:
            feedback.append(
                "Score is below the 38 cm (15 in) heel-line reference; consistent nonballistic hamstring mobility work is recommended."
            )
        else:
            feedback.append(
                "Reached at or beyond the 38 cm heel-line reference. Maintain the same test device on retests."
            )
    elif test_id == "ruler_drop":
        feedback.append(f"Estimated visual reaction time: {result_value:.1f} {unit}.")
        feedback.append(
            "Average 3–5 randomized drops for reliable tracking; phone frame rate limits frame-timing precision."
        )
    elif test_id == "y_balance":
        feedback.append(f"Y-Balance composite score: {result_value:.1f}{unit}.")
        feedback.append(
            "Compare left vs. right stance scores during training to monitor dynamic balance symmetry."
        )
    elif test_id == "wall_toss":
        feedback.append(f"Recorded alternating catches: {int(round(result_value))} {unit}.")
        feedback.append(
            "Use the same wall distance (2 m), ball type, and 30 s duration on future sessions."
        )
    return feedback
