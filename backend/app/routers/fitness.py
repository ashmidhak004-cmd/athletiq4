from fastapi import APIRouter, Depends, HTTPException, status
from firebase_admin import firestore

from app.routers.auth import get_db
from app.schemas.fitness import (
    FitnessAssessmentCreateRequest,
    FitnessAssessmentUpdateRequest,
)
from app.services.auth_service import AuthenticatedUser, get_current_firebase_user

router = APIRouter(prefix="/api/fitness-assessment", tags=["Fitness Assessment"])

COLLECTION = "fitness_assessments"


def _fitness_collection(db, uid: str):
    return db.collection("athletes").document(uid).collection(COLLECTION)


def _category_document_id(category: str) -> str:
    import re

    record_id = re.sub(r"[^a-z0-9]+", "_", category.strip().lower())
    return record_id.strip("_")


def _serialize_doc(doc_id: str, data: dict) -> dict:
    return {
        "id": doc_id,
        "uid": data.get("uid", ""),
        "category": data.get("category", ""),
        "test_name": data.get("test_name", ""),
        "result_value": data.get("result_value"),
        "unit": data.get("unit", ""),
        "notes": data.get("notes"),
        "assessed_at": str(data.get("assessed_at")) if data.get("assessed_at") else None,
    }


@router.post("", status_code=status.HTTP_201_CREATED)
def create_fitness_assessment(
    payload: FitnessAssessmentCreateRequest,
    current_user: AuthenticatedUser = Depends(get_current_firebase_user),
    db=Depends(get_db),
):
    doc_data = {
        "uid": current_user.uid,
        "category": payload.category,
        "test_name": payload.test_name.strip(),
        "result_value": payload.result_value,
        "unit": payload.unit.strip(),
        "notes": payload.notes.strip() if payload.notes else None,
        "assessed_at": firestore.SERVER_TIMESTAMP,
        "updated_at": firestore.SERVER_TIMESTAMP,
    }
    doc_ref = _fitness_collection(db, current_user.uid).document(
        _category_document_id(payload.category)
    )
    doc_ref.set({**doc_data, "status": "completed", "is_draft": False}, merge=True)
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
    docs = _fitness_collection(db, current_user.uid).stream()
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
