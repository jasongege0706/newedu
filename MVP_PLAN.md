# MVP开发计划 - 谜题宇宙核心交互

## 1. 核心用户交互流程

### 1.1 完成一次逻辑陷阱谜题的完整闭环

```
┌─────────────────────────────────────────────────────────────────────────┐
│                           用户体验流程                                    │
└─────────────────────────────────────────────────────────────────────────┘

[启动APP] ──► [选择年龄组] ──► [进入谜题宇宙]
                                      │
                                      ▼
                           ┌──────────────────┐
                           │   谜题大厅        │
                           │  ┌────────────┐  │
                           │  │ 今日推荐    │  │
                           │  │ 逻辑陷阱    │  │
                           │  │ 道德困境    │  │
                           │  │ 证据猎手    │  │
                           │  └────────────┘  │
                           └────────┬─────────┘
                                    │
                                    ▼
                           ┌──────────────────┐
                           │   选择谜题       │
                           │   "AI的谎言"    │
                           └────────┬─────────┘
                                    │
                                    ▼
                           ┌──────────────────┐
                           │   谜题介绍       │
                           │  难度: ★★★☆☆   │
                           │  类型: 逻辑陷阱  │
                           │  预计: 5分钟     │
                           │                   │
                           │  [开始挑战]      │
                           └────────┬─────────┘
                                    │
                                    ▼
                           ┌─────────────────────────────────┐
                           │         谜题呈现                 │
                           │                                  │
                           │  "2035年，某城市AI法官宣判       │
                           │   一起盗窃案，证据确凿..."       │
                           │                                  │
                           │  [阅读材料] [继续]               │
                           └────────┬────────────────────────┘
                                    │
                                    ▼
                           ┌─────────────────────────────────┐
                           │       证据展示                   │
                           │                                  │
                           │  📄 监控录像：模糊身影          │
                           │  📄 AI指纹分析：98%匹配          │
                           │  📄 钱包追踪：在被告家找到       │
                           │                                  │
                           │  [你能发现疑点吗？]              │
                           └────────┬────────────────────────┘
                                    │
                                    ▼
                           ┌─────────────────────────────────┐
                           │       用户提问                   │
                           │                                  │
                           │  "AI分析准确率是多少？"          │
                           │                                  │
                           │  [发送问题]                      │
                           │                                  │
                           │  ┌──────────────────────────┐   │
                           │  │ 💬 AI回答:               │   │
                           │  │ "该AI分析系统准确率为    │   │
                           │  │  99.7%，但存在0.3%的    │   │
                           │  │  误判率..."              │   │
                           │  └──────────────────────────┘   │
                           │                                  │
                           │  [继续提问] 或 [我有答案了]       │
                           └────────┬────────────────────────┘
                                    │
                                    ▼
                           ┌─────────────────────────────────┐
                           │       用户作答                   │
                           │                                  │
                           │  你认为被告是否真的有罪？        │
                           │                                  │
                           │  ○ A. 有罪，证据确凿             │
                           │  ○ B. 无罪，AI可能有误判         │
                           │  ○ C. 不确定，需要更多信息       │
                           │                                  │
                           │  请说明理由：__________________ │
                           │                                  │
                           │  [提交答案]                      │
                           └────────┬────────────────────────┘
                                    │
                                    ▼
                           ┌─────────────────────────────────┐
                           │       AI评估反馈                 │
                           │                                  │
                           │  ┌──────────────────────────┐   │
                           │  │ 🧠 思维评估:             │   │
                           │  │                          │   │
                           │  │ • 证据质疑: ★★★★☆      │   │
                           │  │ • 逻辑推理: ★★★☆☆      │   │
                           │  │ • 创新思考: ★★★★★     │   │
                           │  │                          │   │
                           │  │ 💬 详细反馈:             │   │
                           │  │ "你提出了一个关键的     │   │
                           │  │  质疑点！AI确实存在     │   │
                           │  │  误判可能..."           │   │
                           │  └──────────────────────────┘   │
                           │                                  │
                           │  [查看解析] [下一题]             │
                           └────────┬────────────────────────┘
                                    │
                                    ▼
                           ┌─────────────────────────────────┐
                           │       心智光谱更新               │
                           │                                  │
                           │  ┌──────────────────────────┐   │
                           │  │   🔮 你的心智光谱       │   │
                           │  │                          │   │
                           │  │   批判力  ████████░░ 80 │   │
                           │  │   逻辑力  ██████░░░░ 60 │   │
                           │  │   同理心  ███████░░░ 70 │   │
                           │  │   创造力  █████████░ 90 │   │
                           │  │                          │   │
                           │  │   ↑ 批判力 +5           │   │
                           │  └──────────────────────────┘   │
                           │                                  │
                           │  [返回大厅] [分享成就]           │
                           └─────────────────────────────────┘
```

### 1.2 家长视角流程

```
┌─────────────────────────────────────────────────────────────────────────┐
│                          家长仪表盘流程                                  │
└─────────────────────────────────────────────────────────────────────────┘

[家长登录] ──► [输入孩子账号] ──► [查看成长报告]
                                          │
                                          ▼
                           ┌─────────────────────────┐
                           │      周报概览            │
                           │                          │
                           │  📅 本周: 4月8日-14日    │
                           │  🧩 完成谜题: 12个       │
                           │  ⏱️ 活跃时长: 3.5小时    │
                           │  📈 最快成长: 批判力     │
                           │                          │
                           │  [查看详情] [导出报告]   │
                           └────────────┬────────────┘
                                        │
                                        ▼
                           ┌─────────────────────────┐
                           │      心智光谱详情        │
                           │                          │
                           │  🧠 综合素养指数: 78     │
                           │                          │
                           │  ┌───────────────────┐  │
                           │  │     雷达图        │  │
                           │  │    /批判力\       │  │
                           │  │   /  逻辑  \      │  │
                           │  │  <  同理  >       │  │
                           │  │   \  创造 /       │  │
                           │  │    \___/          │  │
                           │  └───────────────────┘  │
                           │                          │
                           │  💡 建议:               │
                           │  "可以多尝试道德困境    │
                           │   类谜题，提升同理心"   │
                           │                          │
                           │  [推荐内容] [联系支持]   │
                           └─────────────────────────┘
```

## 2. 数据库详细设计

### 2.1 ER关系图

```
┌─────────────┐     ┌─────────────┐     ┌─────────────────┐
│   users    │────<│puzzle_progress│>────│    puzzles      │
└─────────────┘     └─────────────┘     └─────────────────┘
      │                                           │
      │             ┌─────────────┐               │
      └────────────>│mind_spectrum│               │
                    │  _history   │               │
                    └─────────────┘               │
                                                  │
┌─────────────┐     ┌─────────────┐     ┌─────────────────┐
│co_creations│────<│  co_tasks   │     │aesthetic_works  │
└─────────────┘     └─────────────┘     └─────────────────┘
                                                  │
┌─────────────┐     ┌─────────────┐               │
│  arguments  │────<│  debates    │               │
└─────────────┘     └─────────────┘               │
```

### 2.2 索引设计

```sql
-- 用户表索引
CREATE INDEX idx_users_age_group ON users(age_group);

-- 谜题进度索引
CREATE INDEX idx_progress_user ON puzzle_progress(user_id);
CREATE INDEX idx_progress_puzzle ON puzzle_progress(puzzle_id);
CREATE INDEX idx_progress_status ON puzzle_progress(status);

-- 思想辩论索引
CREATE INDEX idx_debates_creator ON debates(creator_id);
CREATE INDEX idx_debates_created ON debates(created_at DESC);

-- 观点索引
CREATE INDEX idx_arguments_debate ON arguments(debate_id);
CREATE INDEX idx_arguments_user ON arguments(user_id);
```

### 2.3 初始数据

```sql
-- 谜题模板（系统内置）
INSERT INTO puzzles (title, content, puzzle_type, difficulty, tags) VALUES
('AI的谎言', '{"scenario": "...", "evidence": [...]}'::jsonb, 'logic', 3, ARRAY['AI', '批判性思维']),
('电车难题2050', '{"dilemma": "...", "context": "..."}'::jsonb, 'moral', 4, ARRAY['伦理', 'AI']),
('证据猎手', '{"case": "...", "clues": [...]}'::jsonb, 'evidence', 3, ARRAY['推理', '细节']);
```

## 3. API接口设计

### 3.1 谜题相关API

```yaml
# 获取谜题列表
GET /api/v1/puzzles
Query: age_group, type, difficulty, page, size
Response: { puzzles: [...], total, page }

# 获取谜题详情
GET /api/v1/puzzles/{id}
Response: { puzzle: {...} }

# 开始谜题
POST /api/v1/puzzles/{id}/start
Response: { progress_id, puzzle_data }

# 提问（获取AI补充信息）
POST /api/v1/puzzles/{id}/ask
Body: { question }
Response: { answer }

# 提交答案
POST /api/v1/puzzles/{id}/submit
Body: { answer, reasoning }
Response: { evaluation, feedback, spectrum_update }

# 获取用户心智光谱
GET /api/v1/users/{id}/spectrum
Response: { current, history, trends }
```

## 4. 技术实现要点

### 4.1 Flutter端架构

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── theme/
│   ├── constants/
│   └── utils/
├── data/
│   ├── models/
│   ├── repositories/
│   └── datasources/
├── domain/
│   ├── entities/
│   └── usecases/
├── presentation/
│   ├── screens/
│   │   ├── home/
│   │   ├── puzzle/
│   │   ├── spectrum/
│   │   └── parent/
│   └── widgets/
└── services/
    ├── api/
    ├── ai/
    └── storage/
```

### 4.2 AI服务集成

```python
# AI谜题生成
async def generate_puzzle(theme: str, difficulty: int) -> PuzzleData:
    response = await openai.ChatCompletion.create(
        model="gpt-4",
        messages=[
            {"role": "system", "content": PUZZLE_SYSTEM_PROMPT},
            {"role": "user", "content": f"生成一个{difficulty}难度的{theme}谜题"}
        ]
    )
    return parse_puzzle(response)

# 答案评估
async def evaluate_answer(puzzle: PuzzleData, answer: str, reasoning: str) -> Evaluation:
    response = await openai.ChatCompletion.create(
        model="gpt-4",
        messages=[
            {"role": "system", "content": EVALUATION_SYSTEM_PROMPT},
            {"role": "user", "content": f"谜题: {puzzle}\n答案: {answer}\n理由: {reasoning}"}
        ]
    )
    return parse_evaluation(response)
```

### 4.3 内容安全过滤

```python
async def safe_content_check(text: str) -> bool:
    # 使用多个API交叉验证
    result1 = await moderation_api.check(text)
    result2 = await azure_content_safety.check(text)
    
    return result1.is_safe and result2.is_safe
```

## 5. 开发里程碑

### Week 1: 项目初始化
- [ ] Flutter项目创建 + Clean Architecture结构
- [ ] FastAPI后端项目初始化
- [ ] PostgreSQL数据库初始化脚本
- [ ] Docker Compose本地开发环境
- [ ] Git仓库初始化

### Week 2: 用户系统 + 谜题基础
- [ ] 用户注册/登录（手机号+验证码）
- [ ] 年龄组选择
- [ ] 谜题大厅UI
- [ ] 谜题详情页
- [ ] 谜题数据模型

### Week 3: 核心交互
- [ ] 谜题进行中页面（提问/回答）
- [ ] AI问答集成
- [ ] 答案提交与评估
- [ ] 反馈展示
- [ ] 心智光谱UI

### Week 4: 完善与测试
- [ ] 动画效果打磨
- [ ] 错误处理
- [ ] 性能优化
- [ ] Beta测试
- [ ] 发布准备

## 6. 资源估算

### 人力
- 前端Flutter开发: 1人
- 后端AI集成: 1人
- 产品/设计: 1人
- 测试: 1人

### 服务器（预估）
| 组件 | 规格 | 月成本估算 |
|------|------|-----------|
| API服务器 | 2核4G × 2 | ¥600 |
| 数据库 | 4核8G RDS | ¥800 |
| Redis | 2G | ¥200 |
| 对象存储 | 100GB | ¥50 |
| AI API | 按量 | ¥1000 |
| **合计** | | **¥2650/月** |

## 7. 风险与对策

| 风险 | 概率 | 影响 | 对策 |
|------|------|------|------|
| AI幻觉/偏见 | 中 | 高 | 多API交叉验证+人工审核 |
| 内容安全问题 | 低 | 高 | 三层安全过滤+举报机制 |
| 用户流失 | 中 | 中 | 精细化新手引导+家长激励 |
| 合规风险 | 低 | 高 | 聘请法律顾问+COPPA审计 |
