from __future__ import annotations

from typing import Literal
from pydantic import BaseModel, ConfigDict, Field, field_validator


class LearnerContext(BaseModel):
    model_config = ConfigDict(extra="forbid")
    room: str = Field(default="town", max_length=64)
    story_stage: int = Field(default=0, ge=0, le=100)
    recent_vocabulary_ids: list[str] = Field(default_factory=list, max_length=12)
    mistake_ids: list[str] = Field(default_factory=list, max_length=12)
    grammar_lesson_ids: list[str] = Field(default_factory=list, max_length=8)


class TutorRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")
    request_id: str = Field(min_length=8, max_length=80, pattern=r"^[A-Za-z0-9._-]+$")
    question: str = Field(min_length=2, max_length=600)
    sentence: str | None = Field(default=None, max_length=400)
    interface_language: Literal["en"] = "en"
    cefr: Literal["A1"] = "A1"
    context: LearnerContext = Field(default_factory=LearnerContext)

    @field_validator("question", "sentence")
    @classmethod
    def reject_control_characters(cls, value: str | None) -> str | None:
        if value is not None and any(ord(c) < 32 and c not in "\n\t" for c in value):
            raise ValueError("control characters are not allowed")
        return value.strip() if value is not None else value


class Example(BaseModel):
    german: str
    english: str


class Correction(BaseModel):
    original: str
    corrected: str
    reason: str


class Citation(BaseModel):
    id: str
    title: str
    kind: Literal["grammar", "vocabulary"]


class TutorResponse(BaseModel):
    request_id: str
    short_answer: str
    examples: list[Example] = Field(default_factory=list, max_length=3)
    correction: Correction | None = None
    related_vocabulary_ids: list[str] = Field(default_factory=list, max_length=8)
    related_grammar_ids: list[str] = Field(default_factory=list, max_length=5)
    exercise_recommendations: list[str] = Field(default_factory=list, max_length=3)
    follow_up_prompts: list[str] = Field(default_factory=list, max_length=3)
    citations: list[Citation] = Field(default_factory=list, max_length=8)
    safety_state: Literal["grounded", "offline", "refused", "unavailable"] = "grounded"
    provider: str = "grounded"

