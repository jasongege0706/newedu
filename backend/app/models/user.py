from sqlalchemy import Column, Integer, String, DateTime, JSON, ForeignKey
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.db.database import Base


class User(Base):
    __tablename__ = "users"
    
    id = Column(Integer, primary_key=True, index=True)
    username = Column(String(50), unique=True, index=True)
    email = Column(String(100), unique=True, index=True)
    hashed_password = Column(String(255))
    nickname = Column(String(50), default="小小探险家")
    avatar_url = Column(String(500), nullable=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now())
    
    # 素养光谱数据 (JSON存储)
    mind_spectrum = Column(JSON, default={
        "logic": 0,      # 逻辑力
        "empathy": 0,    # 同理心
        "creativity": 0, # 创造力
        "critical": 0,    # 批判力
        "aesthetic": 0   # 审美力
    })
    
    # 关系
    puzzle_progress = relationship("PuzzleProgress", back_populates="user")
    ai_sessions = relationship("AISession", back_populates="user")


class PuzzleProgress(Base):
    __tablename__ = "puzzle_progress"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"))
    puzzle_id = Column(Integer, ForeignKey("puzzles.id"))
    status = Column(String(20), default="not_started")  # not_started, in_progress, completed
    score = Column(Integer, default=0)
    answers = Column(JSON, default=[])  # 用户答案记录
    hints_used = Column(Integer, default=0)
    started_at = Column(DateTime(timezone=True), server_default=func.now())
    completed_at = Column(DateTime(timezone=True), nullable=True)
    
    user = relationship("User", back_populates="puzzle_progress")
    puzzle = relationship("Puzzle")


class Puzzle(Base):
    __tablename__ = "puzzles"
    
    id = Column(Integer, primary_key=True, index=True)
    title = Column(String(200))
    description = Column(String(1000))
    difficulty = Column(Integer, default=1)  # 1-5
    category = Column(String(50))  # logic, ethics, evidence, problem
    content = Column(JSON)  # 谜题内容
    hints = Column(JSON, default=[])  # 提示列表
    max_score = Column(Integer, default=100)
    mind_type = Column(String(50))  # 对应的素养维度
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    
    progress = relationship("PuzzleProgress")


class AISession(Base):
    __tablename__ = "ai_sessions"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"))
    puzzle_id = Column(Integer, ForeignKey("puzzles.id"), nullable=True)
    messages = Column(JSON, default=[])
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    
    user = relationship("User", back_populates="ai_sessions")
