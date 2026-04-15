# 未来心智实验室 (Future Mind Lab)

> 构建面向5-15岁青少年的AI时代素养培育平台

## 项目愿景

我们不教授"知识"，而致力于培养AI时代不可替代的核心素养：
- **批判性思维** - 质疑、分析、推理
- **创造性审美** - 感受、创造、表达
- **复杂问题解决** - 定义、拆解、协作
- **人机协作能力** - 与AI对话、批判、利用

## 四大核心模块

| 模块 | 培养目标 | 核心交互 |
|------|---------|---------|
| 🧩 谜题宇宙 | 批判性思维 | 逻辑陷阱、道德困境、证据评估 |
| 🎨 审美生成器 | 延伸审美 | 风格混搭、AI vs 大师、声音景观 |
| 🤝 协同创造营 | 人机协作 | 项目制任务、联合创作 |
| ⚔️ 思想竞技场 | 独立人格 | 结构化辩论、观点切磋 |

## 技术栈

| 层级 | 技术选型 |
|------|---------|
| 前端 | Flutter (移动端跨平台) |
| 后端 | FastAPI + Python |
| 数据库 | PostgreSQL + Redis |
| AI服务 | 多模态API聚合 (GPT-4V / Claude / 国产模型) |

## 项目结构

```
Newedu/
├── docs/              # 项目文档
│   ├── SPEC.md        # 项目规格说明书
│   └── MVP_PLAN.md    # MVP开发计划
├── database/         # 数据库
│   └── init.sql       # 初始化脚本
├── backend/           # 后端服务
└── frontend/          # Flutter移动端
```

## 快速开始

### 1. 环境准备

```bash
# Flutter SDK 3.x
flutter --version

# Python 3.11+
python --version

# PostgreSQL 15+
psql --version
```

### 2. 数据库初始化

```bash
psql -U postgres -d future_mind_lab -f database/init.sql
```

### 3. 后端启动

```bash
cd backend
pip install -r requirements.txt
uvicorn main:app --reload
```

### 4. 前端启动

```bash
cd frontend
flutter pub get
flutter run
```

## 文档导航

- [项目规格说明书](docs/SPEC.md) - 完整的产品设计
- [MVP开发计划](docs/MVP_PLAN.md) - 开发路线图

## 设计原则

1. **无广告，无焦虑营销**
2. **隐私至上** - 符合COPPA，数据不出售
3. **家长仪表盘** - 了解成长，不监控
4. **游戏化即学习化** - 激励"心智成长"而非分数

## 联系方式

项目负责人：林劲松
