"""Computer Vision processing using OpenCV and optional MediaPipe BlazePose.

Honesty policy:
- Never fabricates pose landmarks, ruler drops, or ball catches.
- Explicitly reports when MediaPipe or model weights are unavailable.
- Performs real OpenCV lighting/blur checks and motion/contour tracking when cv2 is installed.
"""

import base64
import os
from typing import Any, Optional

import numpy as np

try:
    import cv2  # type: ignore

    CV2_AVAILABLE = True
except ImportError:  # pragma: no cover
    cv2 = None
    CV2_AVAILABLE = False

try:
    import mediapipe as mp  # type: ignore

    MEDIAPIPE_AVAILABLE = True
except ImportError:  # pragma: no cover
    mp = None
    MEDIAPIPE_AVAILABLE = False

# Landmark indices matching MediaPipe BlazePose 33-point topology.
_BLAZEPOSE_INDEX_TO_NAME = {
    11: "left_shoulder",
    12: "right_shoulder",
    13: "left_elbow",
    14: "right_elbow",
    15: "left_wrist",
    16: "right_wrist",
    23: "left_hip",
    24: "right_hip",
    25: "left_knee",
    26: "right_knee",
    27: "left_ankle",
    28: "right_ankle",
}


def decode_base64_image(image_base64: str) -> Optional[np.ndarray]:
    """Decodes a base64 JPEG/PNG string into an OpenCV BGR image array."""
    if not CV2_AVAILABLE:
        return None
    raw = image_base64.strip()
    if "," in raw:
        raw = raw.split(",", 1)[1]
    try:
        data = base64.b64decode(raw, validate=True)
    except Exception:
        return None
    arr = np.frombuffer(data, dtype=np.uint8)
    if arr.size == 0:
        return None
    return cv2.imdecode(arr, cv2.IMREAD_COLOR)


def check_frame_quality(frame: np.ndarray) -> dict[str, Any]:
    """Evaluates lighting brightness and focus sharpness using OpenCV."""
    if not CV2_AVAILABLE or frame is None or frame.size == 0:
        return {"ok": False, "brightness": 0.0, "sharpness": 0.0, "issues": ["Invalid frame."]}

    gray = cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY)
    brightness = float(np.mean(gray))
    sharpness = float(cv2.Laplacian(gray, cv2.CV_64F).var())
    issues: list[str] = []
    if brightness < 45.0:
        issues.append("Lighting is too dim. Move to a brighter area.")
    elif brightness > 225.0:
        issues.append("Image is overexposed. Avoid pointing directly at a bright light.")
    if sharpness < 25.0:
        issues.append("Image appears blurry. Hold the camera steady.")
    return {
        "ok": len(issues) == 0,
        "brightness": round(brightness, 1),
        "sharpness": round(sharpness, 1),
        "issues": issues,
    }


def detect_blazepose_landmarks(frame: np.ndarray) -> dict[str, Any]:
    """Runs MediaPipe BlazePose if available and configured.

    Supports both legacy `mp.solutions.pose` and MediaPipe Tasks when
    `MEDIAPIPE_POSE_MODEL_PATH` points to a `.task` bundle.
    """
    if not CV2_AVAILABLE:
        return {
            "detector": "unavailable",
            "landmarks": {},
            "message": "OpenCV is not installed on the backend server.",
        }
    if not MEDIAPIPE_AVAILABLE:
        return {
            "detector": "unavailable",
            "landmarks": {},
            "message": (
                "MediaPipe is not installed on the backend server. "
                "Install `mediapipe` and configure `MEDIAPIPE_POSE_MODEL_PATH` to enable BlazePose detection."
            ),
        }

    rgb = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)

    # Legacy solutions API (mediapipe <= 0.10.x).
    solutions = getattr(mp, "solutions", None)
    if solutions is not None and hasattr(solutions, "pose"):
        with solutions.pose.Pose(
            static_image_mode=True,
            model_complexity=1,
            min_detection_confidence=0.5,
        ) as pose:
            result = pose.process(rgb)
        if not result.pose_landmarks:
            return {"detector": "mediapipe_blazepose", "landmarks": {}, "message": "No athlete detected."}
        landmarks: dict[str, dict[str, float]] = {}
        for idx, name in _BLAZEPOSE_INDEX_TO_NAME.items():
            lm = result.pose_landmarks.landmark[idx]
            landmarks[name] = {
                "x": round(float(lm.x), 4),
                "y": round(float(lm.y), 4),
                "z": round(float(lm.z), 4),
                "visibility": round(float(lm.visibility), 4),
            }
        return {"detector": "mediapipe_blazepose", "landmarks": landmarks, "message": "ok"}

    # MediaPipe Tasks API (requires a pretrained pose_landmarker `.task` model).
    model_path = os.getenv("MEDIAPIPE_POSE_MODEL_PATH", "").strip()
    if model_path and os.path.isfile(model_path):
        from mediapipe.tasks import python as mp_python  # type: ignore
        from mediapipe.tasks.python import vision  # type: ignore

        base_options = mp_python.BaseOptions(model_asset_path=model_path)
        options = vision.PoseLandmarkerOptions(
            base_options=base_options,
            running_mode=vision.RunningMode.IMAGE,
        )
        with vision.PoseLandmarker.create_from_options(options) as detector:
            mp_image = mp.Image(image_format=mp.ImageFormat.SRGB, data=rgb)
            detection = detector.detect(mp_image)
        if not detection.pose_landmarks:
            return {"detector": "mediapipe_tasks_blazepose", "landmarks": {}, "message": "No athlete detected."}
        first = detection.pose_landmarks[0]
        landmarks = {}
        for idx, name in _BLAZEPOSE_INDEX_TO_NAME.items():
            lm = first[idx]
            landmarks[name] = {
                "x": round(float(lm.x), 4),
                "y": round(float(lm.y), 4),
                "z": round(float(lm.z), 4),
                "visibility": round(float(getattr(lm, "visibility", 1.0)), 4),
            }
        return {"detector": "mediapipe_tasks_blazepose", "landmarks": landmarks, "message": "ok"}

    return {
        "detector": "model_not_configured",
        "landmarks": {},
        "message": (
            "MediaPipe is installed, but `MEDIAPIPE_POSE_MODEL_PATH` is not configured "
            "with a pretrained BlazePose `.task` model file."
        ),
    }


def analyze_ruler_drop_frames(
    frames: list[np.ndarray],
    fps: float,
    motion_threshold: float = 0.015,
) -> dict[str, Any]:
    """Detects ruler release and catch frames via OpenCV frame-to-frame motion."""
    if not CV2_AVAILABLE:
        return {"detected": False, "reason": "OpenCV is not available on the server."}
    if fps <= 0:
        return {"detected": False, "reason": "FPS must be greater than zero."}
    if len(frames) < 4:
        return {
            "detected": False,
            "reason": "At least 4 consecutive frames are required for motion analysis.",
        }

    grays = [cv2.GaussianBlur(cv2.cvtColor(f, cv2.COLOR_BGR2GRAY), (5, 5), 0) for f in frames]
    motion_scores: list[float] = []
    for i in range(1, len(grays)):
        diff = cv2.absdiff(grays[i], grays[i - 1])
        _, thresh = cv2.threshold(diff, 20, 255, cv2.THRESH_BINARY)
        ratio = float(np.count_nonzero(thresh)) / float(thresh.size)
        motion_scores.append(ratio)

    moving_indices = [i + 1 for i, s in enumerate(motion_scores) if s >= motion_threshold]
    if not moving_indices:
        return {
            "detected": False,
            "reason": "No ruler release motion detected. Ensure plain background, ruler visibility, and steady camera.",
        }

    release_frame = moving_indices[0]
    catch_frame = moving_indices[-1]
    if catch_frame <= release_frame:
        return {
            "detected": False,
            "reason": "Could not distinguish separate release and catch frames.",
        }

    reaction_ms = round(((catch_frame - release_frame) / fps) * 1000.0, 1)
    return {
        "detected": True,
        "release_frame": release_frame,
        "catch_frame": catch_frame,
        "fps": fps,
        "reaction_time_ms": reaction_ms,
        "note": f"Detected via OpenCV motion analysis (±{round(500.0 / fps, 1)} ms frame quantization).",
    }


def analyze_wall_toss_frames(
    frames: list[np.ndarray],
    duration_seconds: float,
) -> dict[str, Any]:
    """Counts alternating left/right hand-zone catches via OpenCV moving-object centroid."""
    if not CV2_AVAILABLE:
        return {"detected": False, "catches": 0, "reason": "OpenCV is not available on the server."}
    if len(frames) < 4:
        return {
            "detected": False,
            "catches": 0,
            "reason": "Insufficient frames to track ball movement and alternating catches.",
        }

    h, w = frames[0].shape[:2]
    midpoint_x = w / 2.0
    grays = [cv2.GaussianBlur(cv2.cvtColor(f, cv2.COLOR_BGR2GRAY), (7, 7), 0) for f in frames]

    last_side: Optional[str] = None
    alternations = 0
    tracked_frames = 0
    for i in range(1, len(grays)):
        diff = cv2.absdiff(grays[i], grays[i - 1])
        _, mask = cv2.threshold(diff, 25, 255, cv2.THRESH_BINARY)
        contours, _ = cv2.findContours(mask, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
        if not contours:
            continue
        largest = max(contours, key=cv2.contourArea)
        area = cv2.contourArea(largest)
        if area < (h * w) * 0.0004 or area > (h * w) * 0.25:
            continue
        moments = cv2.moments(largest)
        if moments["m00"] == 0:
            continue
        cx = moments["m10"] / moments["m00"]
        tracked_frames += 1
        side = "left" if cx < midpoint_x else "right"
        if last_side is not None and side != last_side:
            alternations += 1
        last_side = side

    if tracked_frames < 2:
        return {
            "detected": False,
            "catches": 0,
            "reason": "Ball motion was not clearly visible. Ensure strong contrast between ball and wall.",
        }

    return {
        "detected": True,
        "catches": alternations,
        "tracked_frames": tracked_frames,
        "duration_seconds": duration_seconds,
        "note": "Counted from OpenCV moving-object left/right transitions.",
    }
