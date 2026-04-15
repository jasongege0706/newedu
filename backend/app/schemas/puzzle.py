from pydantic import BaseModel
from typing import Optional, List, Any
from datetime import datetime


class PuzzleBase(BaseModel):
    title: str
    description: str
    difficulty: int = 1
    category: str


class PuzzleResponse(PuzzleBase):
    id: int
    mind_type: str
    max_score: int
    
    class Config:
        from_attributes = True


class PuzzleDetailResponse(PuzzleBase):
    id: int
    content: dict
    hints: List[str]
    mind_type: str
    max_score: int
    
    class Config:
        from_attributes = True


class AnswerSubmit(BaseModel):
    puzzle_id: int
    answer: str
    question_context: Optional[str] = None


class AnswerResponse(BaseModel):
    correct: bool
    score: int
    feedback: str
    explanation: Optional[str] = None
    mind_spectrum_change: dict


class HintRequest(BaseModel):
    puzzle_id: int
    hint_index: int = 0


class HintResponse(BaseModel):
    hint: str
    hints_remaining: int
