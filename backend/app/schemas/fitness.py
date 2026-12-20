from datetime import datetime
from typing import Any, Literal, Optional

from pydantic import BaseModel, Field

FitnessCategory = Literal[
    "Explosive Power",
    "Strength",
    "Flexibility",
    "Reaction Time",
    "Balance",
    "Coordination",
    # Legacy categories preserved for backward compatibility.
    "Speed",
    "Endurance",
    "Power",
    "Coordination & Agility",
]

AssessmentTestId = Literal[
    "vertical_jump",
    "one_rm",
    "sit_and_reach",
    "ruler_drop",
    "y_balance",
    "wall_toss",
]


class FitnessAssessmentCreateRequest(BaseModel):
    category: FitnessCategory
    test_name: str = Field(..., min_length=1, max_length=120)
    result_value: float = Field(..., ge=0)
    unit: str = Field(..., min_length=1, max_length=32)
    notes: Optional[str] = Field(default=None, max_length=500)
    exercise_id: Optional[str] = Field(default=None, max_length=60)
    calibration_used: Optional[bool] = None
    secondary_metrics: Optional[dict[str, Any]] = None
    feedback: Optional[list[str]] = None
    assessment_source: Optional[str] = Field(default=None, max_length=60)


class FitnessAssessmentUpdateRequest(BaseModel):
    result_value: Optional[float] = Field(default=None, ge=0)
    unit: Optional[str] = Field(default=None, min_length=1, max_length=32)
    notes: Optional[str] = Field(default=None, max_length=500)


class FitnessAssessmentRecord(BaseModel):
    id: str
    uid: str
    category: str
    test_name: str
    result_value: float
    unit: str
    notes: Optional[str] = None
    exercise_id: Optional[str] = None
    calibration_used: Optional[bool] = None
    secondary_metrics: Optional[dict[str, Any]] = None
    feedback: Optional[list[str]] = None
    assessment_source: Optional[str] = None
    assessed_at: Optional[datetime] = None


class Calculate1RMRequest(BaseModel):
    exercise_id: str = Field(..., min_length=1, max_length=60)
    weight_kg: float = Field(..., gt=0, le=1000)
    reps: int = Field(..., ge=1, le=30)


class VerifyFrameRequest(BaseModel):
    test_id: AssessmentTestId
    exercise_id: Optional[str] = Field(default=None, max_length=60)
    image_base64: Optional[str] = Field(default=None, max_length=8_000_000)
    landmarks: Optional[dict[str, dict[str, float]]] = None


class AnalyzeSessionRequest(BaseModel):
    test_id: AssessmentTestId
    exercise_id: Optional[str] = Field(default=None, max_length=60)
    # Calibration & manual/sensor inputs
    px_per_cm: Optional[float] = Field(default=None, gt=0)
    standing_reach_y_px: Optional[float] = None
    peak_reach_y_px: Optional[float] = None
    zero_line_x_px: Optional[float] = None
    fingertip_x_px: Optional[float] = None
    heel_reference_cm: float = Field(default=38.0, ge=0, le=100)
    weight_kg: Optional[float] = Field(default=None, gt=0, le=1000)
    reps: Optional[int] = Field(default=None, ge=1, le=30)
    drop_distance_cm: Optional[float] = Field(default=None, gt=0, le=100)
    release_frame: Optional[int] = Field(default=None, ge=0)
    catch_frame: Optional[int] = Field(default=None, ge=0)
    fps: Optional[float] = Field(default=None, gt=0, le=1000)
    anterior_cm: Optional[float] = Field(default=None, ge=0, le=300)
    posteromedial_cm: Optional[float] = Field(default=None, ge=0, le=300)
    posterolateral_cm: Optional[float] = Field(default=None, ge=0, le=300)
    limb_length_cm: Optional[float] = Field(default=None, gt=0, le=200)
    duration_seconds: float = Field(default=30.0, gt=0, le=300)
    frames_base64: Optional[list[str]] = Field(default=None, max_length=120)
    manual_catches: Optional[int] = Field(default=None, ge=0, le=500)
