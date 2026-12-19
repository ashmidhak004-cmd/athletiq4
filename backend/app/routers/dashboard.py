from fastapi import APIRouter, Depends

from app.routers.auth import get_db
from app.services.auth_service import AuthenticatedUser, get_current_firebase_user

router = APIRouter(tags=["Dashboard & Profile Completion"])


def _compute_completion(uid: str, db) -> dict:
    anthro_ref = (
        db.collection("athletes")
        .document(uid)
        .collection("anthropometric_profiles")
        .document("current")
    )
    anthro_doc = anthro_ref.get()
    anthro_data = anthro_doc.to_dict() or {} if anthro_doc.exists else {}

    if anthro_doc.exists:
        if anthro_data.get("status") == "completed" and anthro_data.get("is_draft") is False:
            anthro_pct = 100
        elif anthro_data.get("is_draft") is True or anthro_data.get("status") == "draft":
            anthro_pct = 50
        else:
            anthro_pct = 50
    else:
        anthro_pct = 0

    nested = list(
        db.collection("athletes")
        .document(uid)
        .collection("fitness_assessments")
        .stream()
    )
    docs = nested or list(
        db.collection("fitness_assessments")
        .where("uid", "==", uid)
        .stream()
    )

    perf_snapshot = (
        db.collection("athletes")
        .document(uid)
        .collection("event_profiles")
        .document("current")
        .get()
    )
    if perf_snapshot.exists:
        perf_docs = [perf_snapshot]
    else:
        perf_docs = list(
            db.collection("event_performance")
            .where("uid", "==", uid)
            .limit(1)
            .stream()
        )

    fitness_categories = {
        str((d.to_dict() or {}).get("category", "")).strip()
        for d in docs
    }
    fitness_categories.discard("")
    if not docs:
        fitness_pct = 0
    elif len(fitness_categories) >= 4:
        fitness_pct = 100
    else:
        fitness_pct = min(99, max(1, round((len(fitness_categories) / 4) * 100)))

    performance_data = (perf_docs[0].to_dict() or {}) if perf_docs else {}
    performance_draft = (
        performance_data.get("is_draft") is True
        or performance_data.get("status") == "draft"
    )
    performance_completed = bool(perf_docs) and not performance_draft and (
        performance_data.get("status") == "completed"
        or bool(str(performance_data.get("primary_event", "")).strip())
    )
    if performance_completed:
        perf_pct = 100
    elif perf_docs:
        perf_pct = 50
    else:
        perf_pct = 0

    overall_pct = round((anthro_pct + fitness_pct + perf_pct) / 3)
    overall_pct = min(100, max(0, overall_pct))

    def _status(pct: int) -> str:
        if pct >= 100:
            return "Completed"
        if pct > 0:
            return "In Progress"
        return "Not Started"

    return {
        "anthropometric_percentage": anthro_pct,
        "anthropometric_status": _status(anthro_pct),
        "fitness_percentage": fitness_pct,
        "fitness_status": _status(fitness_pct),
        "performance_percentage": perf_pct,
        "performance_status": _status(perf_pct),
        "overall_percentage": overall_pct,
    }


@router.get("/api/profile/completion")
@router.get("/api/dashboard/profile-completion")
def get_profile_completion(
    current_user: AuthenticatedUser = Depends(get_current_firebase_user),
    db=Depends(get_db),
):
    return {"success": True, "data": _compute_completion(current_user.uid, db)}


@router.get("/api/dashboard/anthropometric-overview")
def get_anthropometric_overview(
    current_user: AuthenticatedUser = Depends(get_current_firebase_user),
    db=Depends(get_db),
):
    snapshot = (
        db.collection("athletes")
        .document(current_user.uid)
        .collection("anthropometric_profiles")
        .document("current")
        .get()
    )
    if not snapshot.exists:
        return {"success": True, "data": None}
    latest = snapshot.to_dict() or {}
    return {
        "success": True,
        "data": {
            "id": snapshot.id,
            "height_cm": latest.get("height_cm"),
            "weight_kg": latest.get("weight_kg"),
            "bmi": latest.get("bmi"),
            "arm_span_cm": latest.get("arm_span_cm"),
        },
    }


@router.get("/api/dashboard/fitness-overview")
def get_fitness_overview(
    current_user: AuthenticatedUser = Depends(get_current_firebase_user),
    db=Depends(get_db),
):
    nested = list(
        db.collection("athletes")
        .document(current_user.uid)
        .collection("fitness_assessments")
        .stream()
    )
    docs = nested or list(
        db.collection("fitness_assessments")
        .where("uid", "==", current_user.uid)
        .stream()
    )
    by_category: dict[str, list[dict]] = {}
    for d in docs:
        data = d.to_dict() or {}
        cat = data.get("category", "Other")
        by_category.setdefault(cat, []).append(
            {
                "id": d.id,
                "test_name": data.get("test_name"),
                "result_value": data.get("result_value"),
                "unit": data.get("unit"),
            }
        )
    return {"success": True, "data": by_category}


@router.get("/api/dashboard/performance-overview")
def get_performance_overview(
    current_user: AuthenticatedUser = Depends(get_current_firebase_user),
    db=Depends(get_db),
):
    snapshot = (
        db.collection("athletes")
        .document(current_user.uid)
        .collection("event_profiles")
        .document("current")
        .get()
    )
    if snapshot.exists:
        latest = snapshot.to_dict() or {}
        return {
            "success": True,
            "data": {
                "id": snapshot.id,
                "primary_event": latest.get("primary_event"),
                "personal_best": latest.get("personal_best"),
                "latest_performance": latest.get("latest_performance"),
                "unit": latest.get("unit", "s"),
                "competitions": latest.get("competitions", []),
            },
        }

    legacy = list(
        db.collection("event_performance")
        .where("uid", "==", current_user.uid)
        .limit(1)
        .stream()
    )
    if not legacy:
        return {"success": True, "data": None}
    latest = legacy[0].to_dict() or {}
    return {
        "success": True,
        "data": {
            "id": legacy[0].id,
            "primary_event": latest.get("primary_event"),
            "personal_best": latest.get("personal_best"),
            "latest_performance": latest.get("latest_performance"),
            "unit": latest.get("unit", "s"),
            "competitions": latest.get("competitions", []),
        },
    }


@router.get("/api/dashboard/today-training")
def get_today_training(
    current_user: AuthenticatedUser = Depends(get_current_firebase_user),
    db=Depends(get_db),
):
    plans = list(
        db.collection("athletes")
        .document(current_user.uid)
        .collection("training_plans")
        .stream()
    )
    if not plans:
        return {"success": True, "data": None}
    latest = plans[-1].to_dict() or {}
    return {"success": True, "data": {"id": plans[-1].id, **latest}}


@router.get("/api/dashboard")
def get_dashboard(
    current_user: AuthenticatedUser = Depends(get_current_firebase_user),
    db=Depends(get_db),
):
    athlete_snap = db.collection("athletes").document(current_user.uid).get()
    athlete_data = athlete_snap.to_dict() if athlete_snap.exists else {}
    return {
        "success": True,
        "data": {
            "athlete": athlete_data,
            "completion": _compute_completion(current_user.uid, db),
        },
    }
