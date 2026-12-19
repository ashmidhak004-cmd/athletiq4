from fastapi import APIRouter, Depends, HTTPException, status
from firebase_admin import firestore

from app.routers.auth import get_db
from app.schemas.performance import (
    EventPerformanceCreateRequest,
    EventPerformanceUpdateRequest,
)
from app.services.auth_service import AuthenticatedUser, get_current_firebase_user

router = APIRouter(prefix="/api/event-performance", tags=["Event & Performance"])

COLLECTION = "event_profiles"
LEGACY_COLLECTION = "event_performance"
CURRENT_DOCUMENT = "current"


def _event_profile_ref(db, uid: str):
    return (
        db.collection("athletes")
        .document(uid)
        .collection(COLLECTION)
        .document(CURRENT_DOCUMENT)
    )


def _serialize_doc(doc_id: str, data: dict) -> dict:
    return {
        "id": doc_id,
        "uid": data.get("uid", ""),
        "primary_event": data.get("primary_event", ""),
        "secondary_events": data.get("secondary_events", []),
        "personal_best": data.get("personal_best"),
        "latest_performance": data.get("latest_performance"),
        "target_performance": data.get("target_performance"),
        "unit": data.get("unit", "s"),
        "training_experience": data.get("training_experience"),
        "competitions": data.get("competitions", []),
        "updated_at": str(data.get("updated_at")) if data.get("updated_at") else None,
    }


@router.post("", status_code=status.HTTP_201_CREATED)
def create_event_performance(
    payload: EventPerformanceCreateRequest,
    current_user: AuthenticatedUser = Depends(get_current_firebase_user),
    db=Depends(get_db),
):
    competitions = [
        {
            **c.model_dump(),
            "competition_date": c.competition_date.isoformat(),
        }
        for c in payload.competitions
    ]
    doc_data = {
        "uid": current_user.uid,
        "primary_event": payload.primary_event.strip(),
        "secondary_events": payload.secondary_events,
        "personal_best": payload.personal_best,
        "latest_performance": payload.latest_performance,
        "target_performance": payload.target_performance,
        "unit": payload.unit,
        "training_experience": payload.training_experience,
        "competitions": competitions,
        "created_at": firestore.SERVER_TIMESTAMP,
        "updated_at": firestore.SERVER_TIMESTAMP,
    }
    doc_ref = _event_profile_ref(db, current_user.uid)
    doc_ref.set(
        {**doc_data, "status": "completed", "is_draft": False},
        merge=True,
    )
    return {
        "success": True,
        "message": "Event & performance profile saved",
        "data": _serialize_doc(doc_ref.id, doc_data),
    }


@router.get("")
def get_event_performance(
    current_user: AuthenticatedUser = Depends(get_current_firebase_user),
    db=Depends(get_db),
):
    snapshot = _event_profile_ref(db, current_user.uid).get()
    if snapshot.exists:
        return {
            "success": True,
            "data": _serialize_doc(CURRENT_DOCUMENT, snapshot.to_dict() or {}),
        }

    legacy = list(
        db.collection(LEGACY_COLLECTION)
        .where("uid", "==", current_user.uid)
        .stream()
    )
    if not legacy:
        return {"success": True, "data": None}
    return {
        "success": True,
        "data": _serialize_doc(legacy[-1].id, legacy[-1].to_dict() or {}),
    }


@router.get("/history")
def get_event_performance_history(
    current_user: AuthenticatedUser = Depends(get_current_firebase_user),
    db=Depends(get_db),
):
    docs = (
        db.collection(LEGACY_COLLECTION)
        .where("uid", "==", current_user.uid)
        .stream()
    )
    records = [_serialize_doc(d.id, d.to_dict() or {}) for d in docs]
    return {"success": True, "data": records}


@router.put("/{performance_id}")
def update_event_performance(
    performance_id: str,
    payload: EventPerformanceUpdateRequest,
    current_user: AuthenticatedUser = Depends(get_current_firebase_user),
    db=Depends(get_db),
):
    if performance_id != CURRENT_DOCUMENT:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Only the 'current' event profile can be updated.",
        )
    doc_ref = _event_profile_ref(db, current_user.uid)
    snapshot = doc_ref.get()
    if not snapshot.exists:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Event performance profile not found.",
        )
    existing = snapshot.to_dict() or {}
    if existing.get("uid") != current_user.uid:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Not authorized to update this record.",
        )

    updates = {k: v for k, v in payload.model_dump().items() if v is not None}
    if payload.competitions is not None:
        updates["competitions"] = [
            {
                **c.model_dump(),
                "competition_date": c.competition_date.isoformat(),
            }
            for c in payload.competitions
        ]
    updates["updated_at"] = firestore.SERVER_TIMESTAMP
    doc_ref.set(updates, merge=True)
    return {
        "success": True,
        "message": "Event & performance profile updated",
        "data": _serialize_doc(performance_id, {**existing, **updates}),
    }


@router.delete("/{performance_id}")
def delete_event_performance(
    performance_id: str,
    current_user: AuthenticatedUser = Depends(get_current_firebase_user),
    db=Depends(get_db),
):
    if performance_id != CURRENT_DOCUMENT:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Only the 'current' event profile can be deleted.",
        )
    doc_ref = _event_profile_ref(db, current_user.uid)
    snapshot = doc_ref.get()
    if not snapshot.exists:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Event performance profile not found.",
        )
    existing = snapshot.to_dict() or {}
    if existing.get("uid") != current_user.uid:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Not authorized to delete this record.",
        )
    doc_ref.delete()
    return {"success": True, "message": "Event performance profile deleted"}
