# 未来心智实验室 (Future Mind Lab)

## 1. 项目愿景

**使命**：构建面向5-15岁青少年的移动端素养培育平台，培养AI时代不可替代的核心素养：批判性思维、创造性审美、复杂问题解决与人机协作能力。

**核心理念**：
- 思维重于记忆：无标准答案，引导提问、质疑、分析
- 审美高于技术：艺术、哲学是核心，建立独立审美判断力
- 人机协同：AI既是工具，也是辩论对手与灵感伙伴
- 游戏化即学习化：探险、解密、创造，激励"心智成长"

## 2. 目标用户

| 群体 | 年龄 | 需求 |
|------|------|------|
| 主要用户 | 8-12岁 | 好奇心旺盛，寻求乐趣与创造 |
| 次要用户A | 5-7岁+家长 | 亲子共育，安全有趣的启蒙 |
| 次要用户B | 13-15岁 | 深度思维拓展，渴望独立表达 |

## 3. 核心功能模块

### 3.1 谜题宇宙 (Puzzle Cosmos)
**目标**：培养批判性思维

**核心交互**：
- AI生成"历史事件"新闻 → 用户找逻辑漏洞
- 两难道德困境辩论 → 与AI/用户论点碰撞
- 不完整数据集 → 用户提问获取信息 → 定义真正问题

### 3.2 审美生成器 (Aesthetic Engine)
**目标**：培养延伸审美

**核心交互**：
- 风格混搭：唐宋山水 + 赛博朋克 → 生成画作 → 分析人文vs机械感
- AI vs 大师：并列展示 → 引导问题 → 用户选择并说明理由
- 声音景观：组合声音 → 表达情感 → 分享感受

### 3.3 协同创造营 (Co-Creation Camp)
**目标**：培养人机协作与解决问题

**任务流程**：
1. 用户构思（草图/文字）
2. AI扩展（多个方案，有优有劣）
3. 用户批判与选择
4. 联合生成概念作品

### 3.4 思想竞技场 (Arena of Ideas)
**目标**：培养独立人格与表达

**规则**：
- 发布开放性问题
- 观点标注类型：证据/推测/感受
- 结构化挑战："我注意到你的论证中..."
- 基于理性的思想切磋

## 4. 技术架构

### 4.1 技术栈选型

| 层级 | 推荐方案 | 备选 | 说明 |
|------|---------|------|------|
| **前端** | Flutter | React Native | 跨平台性能好，动画细腻 |
| **后端** | FastAPI + Python | Node.js | AI集成便捷，异步性能好 |
| **数据库** | PostgreSQL + Redis | MongoDB | 结构化+缓存 |
| **AI服务** | 多模态API聚合 | 本地模型 | GPT-4V/Claude/国产模型 |
| **图像生成** | Stable Diffusion API | DALL-E | 本土化部署选项 |
| **音频** | ElevenLabs | 讯飞语音 | 多语言支持 |
| **部署** | 阿里云/腾讯云 | K8s | 国内合规 |

### 4.2 系统架构图

```
┌─────────────────────────────────────────────────────────┐
│                      移动端 (Flutter)                     │
├─────────────────────────────────────────────────────────┤
│  谜题宇宙  │  审美引擎  │  协同创造营  │  思想竞技场     │
├─────────────────────────────────────────────────────────┤
│                     API Gateway (网关)                    │
├──────────┬──────────┬──────────┬───────────────────────┤
│ 用户服务   │ 内容服务   │ AI服务   │ 社交服务             │
├──────────┴──────────┴──────────┴───────────────────────┤
│                   AI能力层 (多模态聚合)                    │
│  ┌─────────┐  ┌─────────┐  ┌─────────┐  ┌─────────┐  │
│  │ 文本生成 │  │ 图像生成 │  │ 语音合成 │  │ 内容审核 │  │
│  └─────────┘  └─────────┘  └─────────┘  └─────────┘  │
├─────────────────────────────────────────────────────────┤
│               PostgreSQL  │  Redis  │  对象存储          │
└─────────────────────────────────────────────────────────┘
```

## 5. 数据库设计

### 5.1 核心表结构

```sql
-- 用户表
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    username VARCHAR(50) UNIQUE NOT NULL,
    age_group VARCHAR(20),  -- '5-7', '8-12', '13-15'
    avatar_url TEXT,
    mind_spectrum JSONB,    -- 存储心智光谱数据
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- 谜题表
CREATE TABLE puzzles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(200),
    content JSONB,          -- 谜题内容结构
    puzzle_type VARCHAR(50), -- 'logic', 'moral', 'evidence'
    difficulty INT,         -- 1-5
    tags TEXT[],
    created_by VARCHAR(50), -- 'system' or user_id
    created_at TIMESTAMP DEFAULT NOW()
);

-- 用户谜题进度
CREATE TABLE puzzle_progress (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id),
    puzzle_id UUID REFERENCES puzzles(id),
    status VARCHAR(20),     -- 'started', 'completed', 'skipped'
    user_answer JSONB,
    ai_feedback JSONB,
    started_at TIMESTAMP,
    completed_at TIMESTAMP
);

-- 审美作品表
CREATE TABLE aesthetic_works (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id),
    work_type VARCHAR(50),   -- 'image', 'audio', 'hybrid'
    prompt TEXT,             -- 用户原始提示
    style_combinations JSONB,
    ai_generated_url TEXT,
    user_reflection TEXT,    -- 用户的审美分析
    likes_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT NOW()
);

-- 协同任务表
CREATE TABLE co_tasks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(200),
    description TEXT,
    target_age_group VARCHAR(20),
    steps JSONB,            -- 任务步骤定义
    current_step INT DEFAULT 1,
    status VARCHAR(20),     -- 'active', 'completed', 'abandoned'
    created_at TIMESTAMP DEFAULT NOW()
);

-- 用户协同创作记录
CREATE TABLE co_creations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id),
    task_id UUID REFERENCES co_tasks(id),
    user_input JSONB,        -- 用户输入/草图
    ai_suggestions JSONB,   -- AI生成的建议
    final_work_url TEXT,
    reflection TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

-- 思想辩论表
CREATE TABLE debates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    question TEXT NOT NULL,
    creator_id UUID REFERENCES users(id),
    is_anonymous BOOLEAN DEFAULT false,
    like_count INT DEFAULT 0,
    view_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT NOW()
);

-- 观点表
CREATE TABLE arguments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    debate_id UUID REFERENCES debates(id),
    user_id UUID REFERENCES users(id),
    content TEXT NOT NULL,
    argument_type VARCHAR(20), -- 'evidence', 'speculation', 'feeling'
    challenge_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT NOW()
);

-- 心智光谱历史
CREATE TABLE mind_spectrum_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id),
    spectrum_data JSONB,     -- {"logic": 0.8, "empathy": 0.6, ...}
    activity_type VARCHAR(50),
    recorded_at TIMESTAMP DEFAULT NOW()
);
```

## 6. MVP开发计划

### 第一阶段：谜题宇宙MVP（4周）

**目标**：上线核心交互闭环 - "逻辑陷阱谜题"

#### 第1周：基础架构
- [ ] 项目初始化（Flutter + FastAPI）
- [ ] 用户系统（注册/登录/年龄选择）
- [ ] 数据库初始化
- [ ] API Gateway基础框架

#### 第2周：谜题核心
- [ ] 谜题宇宙UI界面
- [ ] 逻辑陷阱谜题模板
- [ ] 谜题内容管理系统
- [ ] 用户谜题进度追踪

#### 第3周：AI集成
- [ ] AI谜题生成接口
- [ ] 用户答案评估
- [ ] 个性化反馈生成
- [ ] 内容安全过滤

#### 第4周：体验优化
- [ ] 动画与交互打磨
- [ ] 心智光谱可视化
- [ ] 家长仪表盘基础版
- [ ] Beta测试与修复

### 里程碑：MVP可运行版本
- 用户可注册并选择年龄组
- 进入"谜题宇宙"，完成一个逻辑陷阱谜题
- 获得AI评估与反馈
- 查看个人"心智光谱"变化

## 7. 关键设计原则

1. **无广告，无焦虑营销** - 纯净订阅制
2. **隐私至上** - 符合COPPA，数据不出售
3. **家长仪表盘** - 了解成长，不监控
4. **离线体验** - 核心内容可下载

## 8. 成功指标

| 维度 | 指标 |
|------|------|
| 用户参与 | 日活/周活比例 > 40% |
| 学习效果 | 平均完成谜题数/周 |
| 素养成长 | 心智光谱变化趋势 |
| 用户满意度 | 净推荐值(NPS) > 50 |
