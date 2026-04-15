import httpx
from typing import Optional
from app.core.config import settings


class PuzzleService:
    """谜题评估服务 - 调用AI评估用户答案"""
    
    SYSTEM_PROMPT = """你是一位专业的批判性思维教育专家。你的任务是评估用户的答案，但不给出"标准答案"。

评估维度：
1. 逻辑性 - 答案是否有理有据
2. 深度 - 是否触及问题本质
3. 创造性 - 是否有独特的思考角度
4. 批判性 - 是否能质疑前提

请给出温和、有建设性的反馈，鼓励思考而非记忆。

返回JSON格式：
{
    "correct": true/false,  # 是否触及核心
    "score": 0-100,         # 得分
    "feedback": "鼓励性反馈",  # 简短反馈
    "explanation": "深入分析",  # 可选
    "mind_spectrum_change": {"critical": 5, "logic": 3}  # 素养变化
}
"""

    async def evaluate_answer(
        self,
        puzzle: dict,
        user_answer: str,
        question_context: Optional[str] = None
    ) -> dict:
        """使用AI评估用户答案"""
        if not settings.openai_api_key:
            # 没有API Key时使用简单规则评估
            return self._simple_evaluate(puzzle, user_answer)
        
        content = f"""谜题标题: {puzzle.title}
谜题描述: {puzzle.description}
题型: {puzzle.category}

用户答案: {user_answer}
{f'相关上下文: {question_context}' if question_context else ''}

请评估用户答案："""
        
        try:
            async with httpx.AsyncClient() as client:
                response = await client.post(
                    "https://api.openai.com/v1/chat/completions",
                    headers={
                        "Authorization": f"Bearer {settings.openai_api_key}",
                        "Content-Type": "application/json"
                    },
                    json={
                        "model": "gpt-4",
                        "messages": [
                            {"role": "system", "content": self.SYSTEM_PROMPT},
                            {"role": "user", "content": content}
                        ],
                        "temperature": 0.7
                    },
                    timeout=30.0
                )
                result = response.json()
                import json
                return json.loads(result["choices"][0]["message"]["content"])
        except Exception as e:
            return self._simple_evaluate(puzzle, user_answer)
    
    def _simple_evaluate(self, puzzle: dict, user_answer: str) -> dict:
        """简单规则评估（无API时使用）"""
        answer_len = len(user_answer.strip())
        
        if answer_len < 10:
            return {
                "correct": False,
                "score": 20,
                "feedback": "你的回答太简短了，试着更详细地说明你的想法？",
                "mind_spectrum_change": {}
            }
        
        # 检查是否有思考痕迹
        has_reasoning = any(word in user_answer for word in ["因为", "所以", "我认为", "理由", "分析"])
        
        if has_reasoning:
            return {
                "correct": True,
                "score": 85,
                "feedback": "很好的思考！你给出了理由来支持你的观点。",
                "mind_spectrum_change": {"logic": 5, "critical": 3}
            }
        
        return {
            "correct": True,
            "score": 70,
            "feedback": "不错的回答！试着说说为什么这样想？",
            "mind_spectrum_change": {"critical": 3}
        }
