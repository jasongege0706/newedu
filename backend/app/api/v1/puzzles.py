from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from typing import List

from app.db.database import get_db
from app.models.user import User, Puzzle, PuzzleProgress, AISession
from app.schemas.puzzle import (
    PuzzleResponse, PuzzleDetailResponse,
    AnswerSubmit, AnswerResponse, HintRequest, HintResponse
)
from app.api.v1.auth import get_current_user
from app.services.puzzle_service import PuzzleService

router = APIRouter(prefix="/puzzles", tags=["谜题宇宙"])


@router.get("/", response_model=List[PuzzleResponse])
async def list_puzzles(
    category: str = None,
    difficulty: int = None,
    db: AsyncSession = Depends(get_db)
):
    """获取谜题列表"""
    query = select(Puzzle)
    if category:
        query = query.where(Puzzle.category == category)
    if difficulty:
        query = query.where(Puzzle.difficulty == difficulty)
    query = query.order_by(Puzzle.difficulty)
    
    result = await db.execute(query)
    return result.scalars().all()


@router.get("/{puzzle_id}", response_model=PuzzleDetailResponse)
async def get_puzzle(puzzle_id: int, db: AsyncSession = Depends(get_db)):
    """获取谜题详情"""
    result = await db.execute(select(Puzzle).where(Puzzle.id == puzzle_id))
    puzzle = result.scalar_one_or_none()
    if not puzzle:
        raise HTTPException(status_code=404, detail="谜题不存在")
    return puzzle


@router.post("/start/{puzzle_id}")
async def start_puzzle(
    puzzle_id: int,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """开始一个谜题"""
    # 检查谜题是否存在
    result = await db.execute(select(Puzzle).where(Puzzle.id == puzzle_id))
    puzzle = result.scalar_one_or_none()
    if not puzzle:
        raise HTTPException(status_code=404, detail="谜题不存在")
    
    # 检查是否已有进度
    result = await db.execute(
        select(PuzzleProgress).where(
            PuzzleProgress.user_id == current_user.id,
            PuzzleProgress.puzzle_id == puzzle_id
        )
    )
    progress = result.scalar_one_or_none()
    
    if not progress:
        progress = PuzzleProgress(
            user_id=current_user.id,
            puzzle_id=puzzle_id,
            status="in_progress"
        )
        db.add(progress)
        await db.commit()
    
    return {"status": "started", "puzzle_id": puzzle_id}


@router.post("/submit", response_model=AnswerResponse)
async def submit_answer(
    answer_data: AnswerSubmit,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """提交答案并获得评估"""
    puzzle_service = PuzzleService()
    
    # 获取谜题
    result = await db.execute(select(Puzzle).where(Puzzle.id == answer_data.puzzle_id))
    puzzle = result.scalar_one_or_none()
    if not puzzle:
        raise HTTPException(status_code=404, detail="谜题不存在")
    
    # AI评估答案
    evaluation = await puzzle_service.evaluate_answer(
        puzzle=puzzle,
        user_answer=answer_data.answer,
        question_context=answer_data.question_context
    )
    
    # 更新进度
    result = await db.execute(
        select(PuzzleProgress).where(
            PuzzleProgress.user_id == current_user.id,
            PuzzleProgress.puzzle_id == answer_data.puzzle_id
        )
    )
    progress = result.scalar_one_or_none()
    
    if progress:
        progress.answers.append({
            "answer": answer_data.answer,
            "score": evaluation["score"],
            "correct": evaluation["correct"]
        })
        if evaluation["correct"] and progress.status != "completed":
            progress.status = "completed"
            progress.score = max(progress.score, evaluation["score"])
    else:
        progress = PuzzleProgress(
            user_id=current_user.id,
            puzzle_id=answer_data.puzzle_id,
            status="completed" if evaluation["correct"] else "in_progress",
            score=evaluation["score"],
            answers=[{"answer": answer_data.answer, "score": evaluation["score"]}]
        )
        db.add(progress)
    
    # 更新用户心智光谱
    spectrum_change = evaluation.get("mind_spectrum_change", {})
    if spectrum_change:
        for key, value in spectrum_change.items():
            if key in current_user.mind_spectrum:
                current_user.mind_spectrum[key] += value
    
    await db.commit()
    
    return AnswerResponse(**evaluation)


@router.post("/hint", response_model=HintResponse)
async def get_hint(
    hint_data: HintRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """获取提示"""
    result = await db.execute(select(Puzzle).where(Puzzle.id == hint_data.puzzle_id))
    puzzle = result.scalar_one_or_none()
    if not puzzle:
        raise HTTPException(status_code=404, detail="谜题不存在")
    
    hints = puzzle.hints or []
    if hint_data.hint_index >= len(hints):
        raise HTTPException(status_code=400, detail="没有更多提示了")
    
    # 更新使用次数
    result = await db.execute(
        select(PuzzleProgress).where(
            PuzzleProgress.user_id == current_user.id,
            PuzzleProgress.puzzle_id == hint_data.puzzle_id
        )
    )
    progress = result.scalar_one_or_none()
    if progress:
        progress.hints_used += 1
        await db.commit()
    
    return HintResponse(
        hint=hints[hint_data.hint_index],
        hints_remaining=len(hints) - hint_data.hint_index - 1
    )
