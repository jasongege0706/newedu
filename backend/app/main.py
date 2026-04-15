from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.api.v1 import auth, puzzles
from app.core.config import settings

app = FastAPI(
    title=settings.app_name,
    description="未来心智实验室 - 青少年素养培育平台后端API",
    version="1.0.0"
)

# CORS配置
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # 生产环境应限制
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# 注册路由
app.include_router(auth.router, prefix="/api/v1")
app.include_router(puzzles.router, prefix="/api/v1")


@app.get("/")
async def root():
    return {
        "app": settings.app_name,
        "version": "1.0.0",
        "message": "欢迎来到未来心智实验室！"
    }


@app.get("/health")
async def health_check():
    return {"status": "healthy"}
