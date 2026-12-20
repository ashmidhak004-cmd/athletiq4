import re

from fastapi import APIRouter, Depends, HTTPException, status
from firebase_admin import firestore

from app.routers.auth import get_db
from app.schemas.fitness import (
    AnalyzeSessionRequest,
    Calculate1RMRequest,
    FitnessAssessmentCreateRequest,
    FitnessAssessmentUpdateRequest,
    VerifyFrameRequest,
)
from app.services.auth_service import AuthenticatedUser, get_current_firebase_user
from app.services.fitness_algorithms import (
    build_feedback,
    calculate_epley_1rm,
    calculate_ruler_drop_reaction_time,
    calculate_sit_and_reach,
    calculate_vertical_jump_height,
    calculate_y_balance_score,
    evaluate_posture_for_test,
)
from app.services.fitness_knowledge import get_catalog, get_exercise_by_id
from app.services.vision_service import (
    analyze_ruler_drop_frames,
    analyze_wall_toss_frames,
    check_frame_quality,
    decode_base64_image,
    detect_blazepose_landmarks,
)

router = APIRouter(prefix="/api/fitness-assessment", tags=["Fitness Assessment"])

COLLECTION = "fitness_assessments"
HISTORY_SUBCOLLECTION = "history"


def _fitness_collection(db, uid: str):
    return db.collection("athletes").document(uid).collection(COLLECTION)


def _doc_id_for_assessment(category: str, exercise_id: str | None = None) -> str:
    base = re.sub(r"[^a-z0-9]+", "_", category.strip().lower()).strip("_")
    if exercise_id:
        ex = re.sub(r"[^a-z0-9]+", "_", exercise_id.strip().lower()).strip("_")
        if ex:
            return f"{base}_{ex}"
    return base


def _serialize_doc(doc_id: str, data: dict) -> dict:
    return {
        "id": doc_id,
        "uid": data.get("uid", ""),
        "category": data.get("category", ""),
        "test_name": data.get("test_name", ""),
        "result_value": data.get("result_value"),
        "unit": data.get("unit", ""),
        "notes": data.get("notes"),
        "exercise_id": data.get("exercise_id"),
        "calibration_used": data.get("calibration_used"),
        "secondary_metrics": data.get("secondary_metrics"),
        "feedback": data.get("feedback"),
        "assessment_source": data.get("assessment_source"),
        "assessed_at": str(data.get("assessed_at")) if data.get("assessed_at") else None,
    }


@router.get("/catalog")
def get_assessment_catalog():
    """Returns the PDF-grounded catalog of 6 assessments and 6 1RM exercises."""
    return {"success": True, "data": get_catalog()}


@router.post("/calculate-1rm")
def calculate_one_rm(payload: Calculate1RMRequest):
    """Calculates estimated 1RM via the Epley formula for one of the 6 exercises."""
    exercise = get_exercise_by_id(payload.exercise_id)
    if exercise is None:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Unknown strength exercise ID.",
        )
    try:
        result = calculate_epley_1rm(payload.weight_kg, payload.reps)
    except ValueError as exc:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(exc),
        ) from exc

    return {
        "success": True,
        "data": {
            "exercise_id": exercise["id"],
            "exercise_name": exercise["name"],
            "muscle_group": exercise["muscle_group"],
            **result,
            "feedback": build_feedback(
                "one_rm",
                result["estimated_1rm_kg"],
                "kg",
                exercise_id=exercise["id"],
                calibrated=True,
            ),
        },
    }


@router.post("/verify-frame")
def verify_assessment_frame(payload: VerifyFrameRequest):
    """Verifies athlete visibility, lighting, and starting posture on a live frame."""
    quality: dict = {"ok": True, "issues": []}
    detector = "client_landmarks"
    detector_message = "ok"
    landmarks = payload.landmarks or {}

    if payload.image_base64:
        frame = decode_base64_image(payload.image_base64)
        if frame is None:
            return {
                "success": True,
                "data": {
                    "detector": "opencv",
                    "athlete_detected": False,
                    "positioning_passed": False,
                    "frame_quality": {
                        "ok": False,
                        "issues": ["Could not decode camera frame."],
                    },
                    "visibility_checks": {},
                    "angles": {},
                    "guidance": [
                        "Camera frame could not be read. Please keep the camera steady and retry."
                    ],
                },
            }
        quality = check_frame_quality(frame)
        if not landmarks:
            detection = detect_blazepose_landmarks(frame)
            detector = detection["detector"]
            detector_message = detection["message"]
            landmarks = detection["landmarks"]

    posture = evaluate_posture_for_test(
        payload.test_id,
        landmarks,
        exercise_id=payload.exercise_id,
    )

    guidance = list(quality.get("issues", []))
    if not landmarks and detector in ("unavailable", "model_not_configured"):
        guidance = [detector_message, *guidance]
    else:
        guidance.extend(posture["guidance"])

    passed = bool(quality.get("ok", True) and posture["positioning_passed"])
    return {
        "success": True,
        "data": {
            "detector": detector,
            "detector_message": detector_message,
            "frame_quality": quality,
            "athlete_detected": posture["athlete_detected"],
            "positioning_passed": passed,
            "visibility_checks": posture["visibility_checks"],
            "angles": posture["angles"],
            "guidance": guidance,
        },
    }


@router.post("/analyze-session")
def analyze_assessment_session(payload: AnalyzeSessionRequest):
    """Runs test-specific biomechanical/OpenCV calculations without fabricating values."""
    try:
        if payload.test_id == "vertical_jump":
            if (
                payload.standing_reach_y_px is None
                or payload.peak_reach_y_px is None
            ):
                raise ValueError(
                    "Standing reach and peak jump positions are required."
                )
            res = calculate_vertical_jump_height(
                payload.standing_reach_y_px,
                payload.peak_reach_y_px,
                px_per_cm=payload.px_per_cm,
            )
            value = res["jump_height_cm"]
            unit = res["unit"]
            return {
                "success": True,
                "data": {
                    "test_id": payload.test_id,
                    "result_value": value if res["calibrated"] else res["pixel_displacement"],
                    "unit": unit,
                    "calibrated": res["calibrated"],
                    "details": res,
                    "feedback": build_feedback(
                        payload.test_id, value, unit, calibrated=res["calibrated"]
                    ),
                },
            }

        if payload.test_id == "one_rm":
            if payload.weight_kg is None or payload.reps is None:
                raise ValueError("Weight (kg) and repetitions are required for 1RM.")
            res = calculate_epley_1rm(payload.weight_kg, payload.reps)
            return {
                "success": True,
                "data": {
                    "test_id": payload.test_id,
                    "exercise_id": payload.exercise_id,
                    "result_value": res["estimated_1rm_kg"],
                    "unit": "kg",
                    "calibrated": True,
                    "details": res,
                    "feedback": build_feedback(
                        payload.test_id,
                        res["estimated_1rm_kg"],
                        "kg",
                        exercise_id=payload.exercise_id,
                        calibrated=True,
                    ),
                },
            }

        if payload.test_id == "sit_and_reach":
            if payload.zero_line_x_px is None or payload.fingertip_x_px is None:
                raise ValueError(
                    "Heel/zero line and fingertip positions are required."
                )
            res = calculate_sit_and_reach(
                payload.zero_line_x_px,
                payload.fingertip_x_px,
                px_per_cm=payload.px_per_cm,
                heel_reference_cm=payload.heel_reference_cm,
            )
            value = res["reach_cm"]
            return {
                "success": True,
                "data": {
                    "test_id": payload.test_id,
                    "result_value": value if res["calibrated"] else res["pixel_displacement"],
                    "unit": res["unit"],
                    "calibrated": res["calibrated"],
                    "details": res,
                    "feedback": build_feedback(
                        payload.test_id, value, res["unit"], calibrated=res["calibrated"]
                    ),
                },
            }

        if payload.test_id == "ruler_drop":
            if payload.frames_base64 and payload.fps:
                decoded = [
                    img
                    for b64 in payload.frames_base64
                    if (img := decode_base64_image(b64)) is not None
                ]
                cv_res = analyze_ruler_drop_frames(decoded, payload.fps)
                if not cv_res.get("detected"):
                    raise ValueError(cv_res.get("reason", "Ruler drop not detected."))
                return {
                    "success": True,
                    "data": {
                        "test_id": payload.test_id,
                        "result_value": cv_res["reaction_time_ms"],
                        "unit": "ms",
                        "calibrated": True,
                        "details": cv_res,
                        "feedback": build_feedback(
                            payload.test_id, cv_res["reaction_time_ms"], "ms"
                        ),
                    },
                }

            res = calculate_ruler_drop_reaction_time(
                drop_distance_cm=payload.drop_distance_cm,
                release_frame=payload.release_frame,
                catch_frame=payload.catch_frame,
                fps=payload.fps,
            )
            return {
                "success": True,
                "data": {
                    "test_id": payload.test_id,
                    "result_value": res["reaction_time_ms"],
                    "unit": "ms",
                    "calibrated": True,
                    "details": res,
                    "feedback": build_feedback(
                        payload.test_id, res["reaction_time_ms"], "ms"
                    ),
                },
            }

        if payload.test_id == "y_balance":
            if (
                payload.anterior_cm is None
                or payload.posteromedial_cm is None
                or payload.posterolateral_cm is None
                or payload.limb_length_cm is None
            ):
                raise ValueError(
                    "Anterior, posteromedial, posterolateral reaches and limb length (cm) are required."
                )
            res = calculate_y_balance_score(
                anterior_cm=payload.anterior_cm,
                posteromedial_cm=payload.posteromedial_cm,
                posterolateral_cm=payload.posterolateral_cm,
                limb_length_cm=payload.limb_length_cm,
            )
            return {
                "success": True,
                "data": {
                    "test_id": payload.test_id,
                    "result_value": res["composite_score_pct"],
                    "unit": "% LL",
                    "calibrated": True,
                    "details": res,
                    "feedback": build_feedback(
                        payload.test_id, res["composite_score_pct"], "% LL"
                    ),
                },
            }

        if payload.test_id == "wall_toss":
            if payload.frames_base64:
                decoded = [
                    img
                    for b64 in payload.frames_base64
                    if (img := decode_base64_image(b64)) is not None
                ]
                cv_res = analyze_wall_toss_frames(decoded, payload.duration_seconds)
                if not cv_res.get("detected"):
                    raise ValueError(cv_res.get("reason", "Ball motion not detected."))
                return {
                    "success": True,
                    "data": {
                        "test_id": payload.test_id,
                        "result_value": cv_res["catches"],
                        "unit": "catches",
                        "calibrated": True,
                        "details": cv_res,
                        "feedback": build_feedback(
                            payload.test_id, float(cv_res["catches"]), "catches"
                        ),
                    },
                }

            if payload.manual_catches is None:
                raise ValueError(
                    "Provide camera frames for OpenCV tracking or enter counted catches."
                )
            return {
                "success": True,
                "data": {
                    "test_id": payload.test_id,
                    "result_value": payload.manual_catches,
                    "unit": "catches",
                    "calibrated": True,
                    "details": {
                        "catches": payload.manual_catches,
                        "duration_seconds": payload.duration_seconds,
                        "method": "manual_verified_count",
                    },
                    "feedback": build_feedback(
                        payload.test_id, float(payload.manual_catches), "catches"
                    ),
                },
            }

    except ValueError as exc:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(exc),
        ) from exc

    raise HTTPException(
        status_code=status.HTTP_400_BAD_REQUEST,
        detail="Unsupported assessment test.",
    )


@router.post("", status_code=status.HTTP_201_CREATED)
def create_fitness_assessment(
    payload: FitnessAssessmentCreateRequest,
    current_user: AuthenticatedUser = Depends(get_current_firebase_user),
    db=Depends(get_db),
):
    doc_id = _doc_id_for_assessment(payload.category, payload.exercise_id)
    doc_data = {
        "uid": current_user.uid,
        "category": payload.category,
        "test_name": payload.test_name.strip(),
        "result_value": payload.result_value,
        "unit": payload.unit.strip(),
        "notes": payload.notes.strip() if payload.notes else None,
        "exercise_id": payload.exercise_id,
        "calibration_used": payload.calibration_used,
        "secondary_metrics": payload.secondary_metrics,
        "feedback": payload.feedback,
        "assessment_source": payload.assessment_source,
        "status": "completed",
        "is_draft": False,
        "assessed_at": firestore.SERVER_TIMESTAMP,
        "updated_at": firestore.SERVER_TIMESTAMP,
    }
    doc_ref = _fitness_collection(db, current_user.uid).document(doc_id)
    history_ref = doc_ref.collection(HISTORY_SUBCOLLECTION).document()
    batch = db.batch()
    batch.set(doc_ref, doc_data, merge=True)
    batch.set(history_ref, doc_data)
    batch.commit()
    return {
        "success": True,
        "message": "Fitness assessment saved",
        "data": _serialize_doc(doc_ref.id, doc_data),
    }


@router.get("")
def get_fitness_assessments(
    current_user: AuthenticatedUser = Depends(get_current_firebase_user),
    db=Depends(get_db),
):
    docs = list(_fitness_collection(db, current_user.uid).stream())
    if not docs:
        docs = list(
            db.collection(COLLECTION)
            .where("uid", "==", current_user.uid)
            .stream()
        )
    records = [_serialize_doc(d.id, d.to_dict() or {}) for d in docs]
    return {"success": True, "data": records}


@router.get("/history")
def get_fitness_assessment_history(
    current_user: AuthenticatedUser = Depends(get_current_firebase_user),
    db=Depends(get_db),
):
    docs = list(_fitness_collection(db, current_user.uid).stream())
    records = [_serialize_doc(d.id, d.to_dict() or {}) for d in docs]
    return {"success": True, "data": records}


@router.put("/{assessment_id}")
def update_fitness_assessment(
    assessment_id: str,
    payload: FitnessAssessmentUpdateRequest,
    current_user: AuthenticatedUser = Depends(get_current_firebase_user),
    db=Depends(get_db),
):
    doc_ref = _fitness_collection(db, current_user.uid).document(assessment_id)
    snapshot = doc_ref.get()
    if not snapshot.exists:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Fitness assessment not found.",
        )
    existing = snapshot.to_dict() or {}
    if existing.get("uid") != current_user.uid:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Not authorized to update this assessment.",
        )
    updates = {k: v for k, v in payload.model_dump().items() if v is not None}
    updates["updated_at"] = firestore.SERVER_TIMESTAMP
    doc_ref.set(updates, merge=True)
    return {
        "success": True,
        "message": "Fitness assessment updated",
        "data": _serialize_doc(assessment_id, {**existing, **updates}),
    }


@router.delete("/{assessment_id}")
def delete_fitness_assessment(
    assessment_id: str,
    current_user: AuthenticatedUser = Depends(get_current_firebase_user),
    db=Depends(get_db),
):
    doc_ref = _fitness_collection(db, current_user.uid).document(assessment_id)
    snapshot = doc_ref.get()
    if not snapshot.exists:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Fitness assessment not found.",
        )
    existing = snapshot.to_dict() or {}
    if existing.get("uid") != current_user.uid:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Not authorized to delete this assessment.",
        )
    doc_ref.delete()
    return {"success": True, "message": "Fitness assessment deleted"}
