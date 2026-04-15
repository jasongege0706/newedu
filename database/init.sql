-- Future Mind Lab 数据库初始化脚本
-- PostgreSQL 15+

-- 启用UUID扩展
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- 用户相关表
-- ============================================

-- 用户表
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    username VARCHAR(50) UNIQUE NOT NULL,
    phone VARCHAR(20) UNIQUE,
    age_group VARCHAR(20) CHECK (age_group IN ('5-7', '8-12', '13-15')),
    avatar_url TEXT,
    parent_id UUID REFERENCES users(id),  -- 家长账号关联
    mind_spectrum JSONB DEFAULT '{"logic": 0.5, "critical": 0.5, "empathy": 0.5, "creative": 0.5}',
    total_xp INT DEFAULT 0,
    level INT DEFAULT 1,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 用户成就表
CREATE TABLE IF NOT EXISTS achievements (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    code VARCHAR(50) UNIQUE NOT NULL,  -- 'first_puzzle', 'streak_7', etc.
    name VARCHAR(100) NOT NULL,
    description TEXT,
    icon_url TEXT,
    xp_reward INT DEFAULT 10,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 用户成就记录
CREATE TABLE IF NOT EXISTS user_achievements (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    achievement_id UUID REFERENCES achievements(id),
    earned_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, achievement_id)
);

-- ============================================
-- 谜题相关表
-- ============================================

-- 谜题表
CREATE TABLE IF NOT EXISTS puzzles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(200) NOT NULL,
    description TEXT,
    content JSONB NOT NULL,  -- 谜题内容结构
    puzzle_type VARCHAR(50) CHECK (puzzle_type IN ('logic', 'moral', 'evidence', 'creative')),
    difficulty INT CHECK (difficulty BETWEEN 1 AND 5),
    estimated_minutes INT DEFAULT 5,
    tags TEXT[],
    xp_reward INT DEFAULT 10,
    is_active BOOLEAN DEFAULT true,
    created_by VARCHAR(50),  -- 'system' or user_id for user-generated
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 用户谜题进度
CREATE TABLE IF NOT EXISTS puzzle_progress (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    puzzle_id UUID REFERENCES puzzles(id) ON DELETE CASCADE,
    status VARCHAR(20) DEFAULT 'started' CHECK (status IN ('started', 'in_progress', 'completed', 'skipped')),
    questions_asked JSONB DEFAULT '[]',  -- 记录用户提问历史
    user_answer JSONB,
    ai_feedback JSONB,
    xp_earned INT DEFAULT 0,
    started_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    completed_at TIMESTAMP WITH TIME ZONE
);

-- 用户每日谜题记录
CREATE TABLE IF NOT EXISTS daily_puzzles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    puzzle_date DATE NOT NULL,
    puzzles_completed INT DEFAULT 0,
    xp_earned INT DEFAULT 0,
    streak_days INT DEFAULT 1,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, puzzle_date)
);

-- ============================================
-- 审美创作相关表
-- ============================================

-- 审美作品表
CREATE TABLE IF NOT EXISTS aesthetic_works (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    work_type VARCHAR(50) CHECK (work_type IN ('image', 'audio', 'hybrid')),
    prompt TEXT,
    style_combinations JSONB,
    ai_generated_url TEXT,
    user_reflection TEXT,
    ai_appreciation TEXT,  -- AI对作品的赏析
    likes_count INT DEFAULT 0,
    views_count INT DEFAULT 0,
    xp_earned INT DEFAULT 5,
    is_public BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 作品点赞
CREATE TABLE IF NOT EXISTS work_likes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    work_id UUID REFERENCES aesthetic_works(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, work_id)
);

-- ============================================
-- 协同创作相关表
-- ============================================

-- 协同任务模板
CREATE TABLE IF NOT EXISTS co_tasks (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(200) NOT NULL,
    description TEXT,
    target_age_groups VARCHAR(20)[],
    steps JSONB NOT NULL,  -- [{step: 1, instruction, ai_response_template}]
    xp_reward INT DEFAULT 20,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 用户协同创作记录
CREATE TABLE IF NOT EXISTS co_creations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    task_id UUID REFERENCES co_tasks(id),
    current_step INT DEFAULT 1,
    user_inputs JSONB DEFAULT '[]',
    ai_suggestions JSONB DEFAULT '[]',
    final_work_url TEXT,
    reflection TEXT,
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'completed', 'abandoned')),
    xp_earned INT DEFAULT 0,
    started_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    completed_at TIMESTAMP WITH TIME ZONE
);

-- ============================================
-- 思想辩论相关表
-- ============================================

-- 辩论话题
CREATE TABLE IF NOT EXISTS debates (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    question TEXT NOT NULL,
    context TEXT,
    creator_id UUID REFERENCES users(id),
    is_anonymous BOOLEAN DEFAULT false,
    is_featured BOOLEAN DEFAULT false,
    like_count INT DEFAULT 0,
    view_count INT DEFAULT 0,
    argument_count INT DEFAULT 0,
    is_closed BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 观点
CREATE TABLE IF NOT EXISTS arguments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    debate_id UUID REFERENCES debates(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id),
    content TEXT NOT NULL,
    argument_type VARCHAR(20) CHECK (argument_type IN ('evidence', 'speculation', 'feeling')),
    supporting_count INT DEFAULT 0,
    challenging_count INT DEFAULT 0,
    is_accepted BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 观点支持/挑战
CREATE TABLE IF NOT EXISTS argument_reactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    argument_id UUID REFERENCES arguments(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    reaction_type VARCHAR(20) CHECK (reaction_type IN ('support', 'challenge')),
    comment TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(argument_id, user_id)
);

-- ============================================
-- 心智光谱历史
-- ============================================

CREATE TABLE IF NOT EXISTS mind_spectrum_history (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    spectrum_data JSONB NOT NULL,
    activity_type VARCHAR(50),
    activity_id UUID,
    recorded_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 索引
-- ============================================

CREATE INDEX IF NOT EXISTS idx_users_age_group ON users(age_group);
CREATE INDEX IF NOT EXISTS idx_users_parent ON users(parent_id);
CREATE INDEX IF NOT EXISTS idx_puzzles_type ON puzzles(puzzle_type);
CREATE INDEX IF NOT EXISTS idx_puzzles_difficulty ON puzzles(difficulty);
CREATE INDEX IF NOT EXISTS idx_puzzle_progress_user ON puzzle_progress(user_id);
CREATE INDEX IF NOT EXISTS idx_puzzle_progress_puzzle ON puzzle_progress(puzzle_id);
CREATE INDEX IF NOT EXISTS idx_puzzle_progress_status ON puzzle_progress(status);
CREATE INDEX IF NOT EXISTS idx_daily_puzzles_user_date ON daily_puzzles(user_id, puzzle_date);
CREATE INDEX IF NOT EXISTS idx_aesthetic_works_user ON aesthetic_works(user_id);
CREATE INDEX IF NOT EXISTS idx_aesthetic_works_public ON aesthetic_works(is_public);
CREATE INDEX IF NOT EXISTS idx_co_creations_user ON co_creations(user_id);
CREATE INDEX IF NOT EXISTS idx_debates_featured ON debates(is_featured);
CREATE INDEX IF NOT EXISTS idx_debates_created ON debates(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_arguments_debate ON arguments(debate_id);
CREATE INDEX IF NOT EXISTS idx_spectrum_history_user ON mind_spectrum_history(user_id);
CREATE INDEX IF NOT EXISTS idx_spectrum_history_recorded ON mind_spectrum_history(recorded_at DESC);

-- ============================================
-- 初始数据
-- ============================================

-- 内置谜题
INSERT INTO puzzles (title, description, content, puzzle_type, difficulty, estimated_minutes, tags, xp_reward) VALUES
(
    'AI的审判',
    '一个AI法官宣判了一起盗窃案，证据确凿。你能发现其中的逻辑漏洞吗？',
    '{
        "scenario": "2035年，城市智能司法系统AI-Judge处理了一起珠宝盗窃案。监控录像显示嫌疑人在案发时间出现在珠宝店附近，AI指纹分析显示98%匹配度被盗珠宝上的残留指纹，钱包追踪显示赃物在被告家中被找到。",
        "evidence": [
            {"id": 1, "type": "video", "content": "监控录像：模糊身影出现在珠宝店附近", "reliability": 0.7},
            {"id": 2, "type": "analysis", "content": "AI指纹分析：98%匹配被盗珠宝", "reliability": 0.98},
            {"id": 3, "type": "physical", "content": "钱包追踪：赃物在被告家中找到", "reliability": 1.0}
        ],
        "critical_points": [
            "监控模糊身影可能不是被告",
            "AI分析存在0.3%误判率",
            "钱包可能被人栽赃"
        ]
    }'::jsonb,
    'logic',
    3,
    8,
    ARRAY['AI', '批判性思维', '法律'],
    15
),
(
    '电车难题2050',
    '未来的电车难题：当AI必须做出道德抉择时...',
    '{
        "scenario": "一辆自动驾驶的电动车突然失控，前方有两个选择：撞击5个违反交通规则穿越马路的人，或者急转弯撞击1个在人行道上的行人。AI需要做出选择。",
        "context": "所有交通参与者都是人类，AI没有伤害任何人的主观意图，但必须做出反应。",
        "questions": [
            "AI应该被允许做这种决定吗？",
            "谁来为AI的选择负责？",
            "5个人的生命真的比1个人的生命'价值更高'吗？"
        ]
    }'::jsonb,
    'moral',
    4,
    10,
    ARRAY['伦理', 'AI道德', '哲学'],
    20
),
(
    '证据猎手',
    '在看似完美的证据中，找出隐藏的真相',
    '{
        "case_title": "博物馆失窃案",
        "evidence": [
            {"type": "document", "content": "安保系统日志显示警报在凌晨2:17响起"},
            {"type": "document", "content": "监控显示一名戴帽子的人从窗户离开"},
            {"type": "document", "content": "指纹在窗户框上被发现，匹配博物馆员工张三"},
            {"type": "document", "content": "被盗藏品在垃圾场被发现，已严重损坏"}
        ],
        "hidden_truth": "真正的窃贼故意留下张三的指纹，而警报时间是伪造的..."
    }'::jsonb,
    'evidence',
    3,
    12,
    ARRAY['推理', '观察力', '细节'],
    15
);

-- 内置成就
INSERT INTO achievements (code, name, description, xp_reward) VALUES
('first_puzzle', '初次探索', '完成你的第一个谜题', 10),
('streak_3', '初露锋芒', '连续3天完成谜题', 30),
('streak_7', '持之以恒', '连续7天完成谜题', 100),
('critical_master', '批判大师', '完成10个逻辑陷阱谜题', 50),
('moral_thinker', '道德思考者', '完成5个道德困境谜题', 50),
('first_creation', '初尝创作', '完成第一个协同创作', 20),
('debate_starter', '思想发起者', '发起一个辩论话题', 15);

-- ============================================
-- 触发器函数
-- ============================================

-- 更新用户心智光谱的触发器
CREATE OR REPLACE FUNCTION update_user_mind_spectrum()
RETURNS TRIGGER AS $$
BEGIN
    -- 计算新的心智光谱（简单平均）
    UPDATE users
    SET mind_spectrum = (
        SELECT jsonb_object_agg(key, value)
        FROM (
            SELECT key, AVG(value::float)::numeric(3,2) as value
            FROM (
                SELECT jsonb_each_text(mind_spectrum) FROM users WHERE id = NEW.user_id
                UNION ALL
                SELECT key, value FROM jsonb_each_text(NEW.spectrum_data)
            ) t
            GROUP BY key
        ) avg_scores
    ),
    updated_at = NOW()
    WHERE id = NEW.user_id;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_mind_spectrum
AFTER INSERT ON mind_spectrum_history
FOR EACH ROW
EXECUTE FUNCTION update_user_mind_spectrum();

-- 更新时间戳的触发器
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_users_updated_at BEFORE UPDATE ON users FOR EACH ROW EXECUTE FUNCTION update_updated_at();
CREATE TRIGGER trigger_puzzles_updated_at BEFORE UPDATE ON puzzles FOR EACH ROW EXECUTE FUNCTION update_updated_at();
