-- ============================================
-- 系统配置表 (system_config)
-- 用于存储系统的全局配置信息（市场配置、策略配置、规则配置等）
-- 数据库: PostgreSQL
-- Schema: public (默认)
-- ============================================
-- ============================================
-- 0. 删除已存在的表和约束（如果存在）
-- ============================================
-- 删除触发器（在删除表之前）
DROP TRIGGER IF EXISTS trigger_system_config_update_time ON public.system_config;
-- 删除表（CASCADE 会级联删除所有依赖的对象，如索引、约束、外键等）
DROP TABLE IF EXISTS public.system_config CASCADE;
-- ============================================
-- 1. 创建系统配置表
-- ============================================
CREATE TABLE public.system_config (
    -- 主键
    id BIGSERIAL PRIMARY KEY,
    -- 配置分类（用于区分不同的配置分类）
    -- 示例值：
    --   'market' - 市场配置
    --   'strategy' - 策略配置
    --   'rule' - 规则配置
    --   'template' - 模板配置
    --   'system' - 系统配置
    config_category VARCHAR(50) NOT NULL,
    -- 配置类型（用于区分不同的配置场景）
    -- 示例值：
    --   'market_definition' - 市场定义配置
    --   'phase_definitions' - Phase定义配置
    --   'constraint_dimensions' - 约束维度定义配置
    --   'metric_mapping_rules' - 指标映射规则配置
    --   'permission_rules' - 环境许可度规则配置
    --   'text_templates' - 文案模板配置
    --   等等...
    config_type VARCHAR(100) NOT NULL,
    -- 配置键（配置的唯一标识，同一分类同一类型下唯一）
    -- 示例值：
    --   'default' - 默认配置
    --   'v1' - 版本1配置
    --   'v2' - 版本2配置
    --   等等...
    config_key VARCHAR(100) NOT NULL DEFAULT 'default',
    -- 配置值（JSONB格式，存储灵活的配置数据）
    -- 不同配置类型的数据结构不同，例如：
    -- 
    -- 市场定义配置 (market_definition):
    --   {
    --     "primary_market": "CN_A",
    --     "default_anchors": "000001.SH, 399006.SZ, 000300.SH"
    --   }
    --
    -- Phase定义配置 (phase_definitions):
    --   [
    --     {
    --       "id": "P1",
    --       "name": "Phase 1: 普涨/复苏 (Recovery)",
    --       "description": "特征：流动性充裕，风险偏好回升，大小盘共振上行。建议满仓进攻。",
    --       "tag": "P1"
    --     },
    --     ...
    --   ]
    --
    -- 约束维度定义配置 (constraint_dimensions):
    --   [
    --     {
    --       "id": "Rates",
    --       "name_zh": "利率",
    --       "core_question": "资金价格贵不贵？(Cost of Money)"
    --     },
    --     ...
    --   ]
    --
    -- 指标映射规则配置 (metric_mapping_rules):
    --   [
    --     {
    --       "metric": "DR007",
    --       "conditions": [
    --         {"range": "< 1.8", "status": "宽松", "score": 100},
    --         {"range": "1.8 - 2.2", "status": "中性", "score": 50},
    --         {"range": "> 2.2", "status": "紧缩", "score": 0}
    --       ]
    --     },
    --     ...
    --   ]
    --
    -- 环境许可度规则配置 (permission_rules):
    --   [
    --     {
    --       "level": "high",
    --       "condition": "Phase IN [P1] OR Score > 80",
    --       "position_range": "75% - 100%"
    --     },
    --     ...
    --   ]
    --
    -- 文案模板配置 (text_templates):
    --   [
    --     {
    --       "name": "Rates 解释模板 (A股口径)",
    --       "template": "资金面{status}，长端{trend} → 对 A 股估值{impact}",
    --       "preview": "资金面宽松，长端稳定 → 对 A 股估值偏友好"
    --     },
    --     ...
    --   ]
    config_value JSONB NOT NULL DEFAULT '{}'::jsonb,
    -- 是否启用（true-启用，false-禁用）
    is_active BOOLEAN DEFAULT TRUE,
    -- 是否为默认配置（每个配置分类每种配置类型只能有一个默认配置）
    is_default BOOLEAN DEFAULT FALSE,
    -- 配置描述（可选）
    description TEXT,
    -- 配置版本（用于配置迁移和兼容性管理）
    version INTEGER DEFAULT 1,
    -- 系统字段
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 创建时间
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    -- 创建人（可选，记录配置的创建者）
    created_by VARCHAR(100),
    -- 更新人（可选，记录配置的更新者）
    updated_by VARCHAR(100)
);
-- ============================================
-- 2. 表注释
-- ============================================
COMMENT ON TABLE public.system_config IS '系统配置表 - 存储系统的全局配置信息（市场配置、策略配置、规则配置等）';
COMMENT ON COLUMN public.system_config.id IS '主键ID';
COMMENT ON COLUMN public.system_config.config_category IS '配置分类（用于区分不同的配置分类，如market-市场配置、strategy-策略配置、rule-规则配置等）';
COMMENT ON COLUMN public.system_config.config_type IS '配置类型（用于区分不同的配置场景，如market_definition、phase_definitions等）';
COMMENT ON COLUMN public.system_config.config_key IS '配置键（配置的唯一标识，同一分类同一类型下唯一，默认default）';
COMMENT ON COLUMN public.system_config.config_value IS '配置值（JSONB格式，存储灵活的配置数据）';
COMMENT ON COLUMN public.system_config.is_active IS '是否启用（true-启用，false-禁用）';
COMMENT ON COLUMN public.system_config.is_default IS '是否为默认配置（每个配置分类每种配置类型只能有一个默认配置）';
COMMENT ON COLUMN public.system_config.description IS '配置描述（可选）';
COMMENT ON COLUMN public.system_config.version IS '配置版本（用于配置迁移和兼容性管理）';
COMMENT ON COLUMN public.system_config.created_at IS '创建时间';
COMMENT ON COLUMN public.system_config.updated_at IS '更新时间';
COMMENT ON COLUMN public.system_config.created_by IS '创建人（记录配置的创建者）';
COMMENT ON COLUMN public.system_config.updated_by IS '更新人（记录配置的更新者）';
-- ============================================
-- 3. 索引设计
-- ============================================
-- 配置分类索引（用于按分类查询）
CREATE INDEX IF NOT EXISTS idx_system_config_category ON public.system_config(config_category);
-- 配置类型索引（用于按类型查询）
CREATE INDEX IF NOT EXISTS idx_system_config_config_type ON public.system_config(config_type);
-- 配置分类+配置类型+配置键唯一索引（确保同一分类同一类型下配置键唯一）
CREATE UNIQUE INDEX IF NOT EXISTS idx_system_config_category_type_key ON public.system_config(config_category, config_type, config_key);
-- 默认配置索引（用于快速查找默认配置）
CREATE INDEX IF NOT EXISTS idx_system_config_is_default ON public.system_config(is_default)
WHERE is_default = TRUE;
-- 启用状态索引
CREATE INDEX IF NOT EXISTS idx_system_config_is_active ON public.system_config(is_active)
WHERE is_active = TRUE;
-- 复合索引：配置分类+配置类型+是否默认（用于查询默认配置）
CREATE INDEX IF NOT EXISTS idx_system_config_category_type_default ON public.system_config(config_category, config_type, is_default)
WHERE is_default = TRUE;
-- JSONB GIN索引（用于JSONB字段的高效查询）
CREATE INDEX IF NOT EXISTS idx_system_config_config_value_gin ON public.system_config USING GIN (config_value);
-- ============================================
-- 4. 触发器：自动更新 updated_at
-- ============================================
CREATE OR REPLACE FUNCTION public.update_system_config_update_time() RETURNS TRIGGER AS $$ BEGIN NEW.updated_at = CURRENT_TIMESTAMP;
RETURN NEW;
END;
$$ LANGUAGE plpgsql;
DROP TRIGGER IF EXISTS trigger_system_config_update_time ON public.system_config;
CREATE TRIGGER trigger_system_config_update_time BEFORE
UPDATE ON public.system_config FOR EACH ROW EXECUTE FUNCTION public.update_system_config_update_time();
-- ============================================
-- 5. 初始化默认配置数据
-- ============================================
-- 市场定义默认配置
INSERT INTO public.system_config (
        config_category,
        config_type,
        config_key,
        config_value,
        is_default,
        description,
        version
    )
VALUES (
        'market',
        'market_definition',
        'default',
        '{
       "primary_market": "CN_A",
       "default_anchors": "000001.SH, 399006.SZ, 000300.SH"
     }'::jsonb,
        TRUE,
        '默认市场定义配置：中国A股，指数锚点包括上证指数、创业板指、沪深300',
        1
    );
-- Phase定义默认配置
INSERT INTO public.system_config (
        config_category,
        config_type,
        config_key,
        config_value,
        is_default,
        description,
        version
    )
VALUES (
        'market',
        'phase_definitions',
        'default',
        '[
       {
         "id": "P1",
         "name": "Phase 1: 普涨/复苏 (Recovery)",
         "description": "特征：流动性充裕，风险偏好回升，大小盘共振上行。建议满仓进攻。",
         "tag": "P1"
       },
       {
         "id": "P2",
         "name": "Phase 2: 震荡/分歧 (Volatility)",
         "description": "特征：多空分歧加大，指数区间震荡，题材轮动加快。建议高抛低吸。",
         "tag": "P2"
       },
       {
         "id": "P3",
         "name": "Phase 3: 结构/抱团 (Dispersion)",
         "description": "特征：存量博弈，指数失真，资金集中在少数核心资产。建议聚焦主线，放弃杂毛。",
         "tag": "P3"
       },
       {
         "id": "P4",
         "name": "Phase 4: 普跌/风险 (Decline)",
         "description": "特征：流动性收紧，系统性风险释放，泥沙俱下。建议空仓或防御。",
         "tag": "P4"
       }
     ]'::jsonb,
        TRUE,
        '默认Phase定义配置：四个市场阶段定义',
        1
    );
-- 约束维度定义默认配置
INSERT INTO public.system_config (
        config_category,
        config_type,
        config_key,
        config_value,
        is_default,
        description,
        version
    )
VALUES (
        'market',
        'constraint_dimensions',
        'default',
        '[
       {
         "id": "Rates",
         "name_zh": "利率",
         "core_question": "资金价格贵不贵？(Cost of Money)"
       },
       {
         "id": "Liquidity",
         "name_zh": "流动性",
         "core_question": "钱多不多？(Quantity of Money)"
       },
       {
         "id": "Structure",
         "name_zh": "结构",
         "core_question": "涨得匀不匀？(Market Breadth)"
       },
       {
         "id": "FX",
         "name_zh": "外汇",
         "core_question": "汇率压力大不大？(FX Pressure)"
       },
       {
         "id": "Risk",
         "name_zh": "风险",
         "core_question": "风险定价如何？(Risk Pricing)"
       },
       {
         "id": "Inflation",
         "name_zh": "通胀",
         "core_question": "成本压力如何？(Cost Pressure)"
       }
     ]'::jsonb,
        TRUE,
        '默认约束维度定义配置：六大雷达维度',
        1
    );
-- 指标映射规则默认配置
INSERT INTO public.system_config (
        config_category,
        config_type,
        config_key,
        config_value,
        is_default,
        description,
        version
    )
VALUES (
        'market',
        'metric_mapping_rules',
        'default',
        '[
       {
         "metric": "DR007",
         "conditions": [
           {"range": "< 1.8", "status": "宽松", "score": 100},
           {"range": "1.8 - 2.2", "status": "中性", "score": 50},
           {"range": "> 2.2", "status": "紧缩", "score": 0}
         ]
       },
       {
         "metric": "M2_SocialFin_Gap",
         "conditions": [
           {"range": "> 2.0", "status": "宽币紧信", "desc": "资金淤积"},
           {"range": "< -1.0", "status": "紧币宽信", "desc": "经济过热"}
         ]
       }
     ]'::jsonb,
        TRUE,
        '默认指标映射规则配置',
        1
    );
-- 环境许可度规则默认配置
INSERT INTO public.system_config (
        config_category,
        config_type,
        config_key,
        config_value,
        is_default,
        description,
        version
    )
VALUES (
        'market',
        'permission_rules',
        'default',
        '[
       {
         "level": "high",
         "condition": "Phase IN [P1] OR Score > 80",
         "position_range": "75% - 100%"
       },
       {
         "level": "medium",
         "condition": "Phase IN [P2, P3] OR Score > 50",
         "position_range": "25% - 50%"
       },
       {
         "level": "low",
         "condition": "Phase IN [P4] OR Score < 40",
         "position_range": "0% - 25%"
       }
     ]'::jsonb,
        TRUE,
        '默认环境许可度规则配置',
        1
    );
-- 文案模板默认配置
INSERT INTO public.system_config (
        config_category,
        config_type,
        config_key,
        config_value,
        is_default,
        description,
        version
    )
VALUES (
        'market',
        'text_templates',
        'default',
        '[
       {
         "name": "Rates 解释模板 (A股口径)",
         "template": "资金面{status}，长端{trend} → 对 A 股估值{impact}",
         "preview": "资金面宽松，长端稳定 → 对 A 股估值偏友好"
       },
       {
         "name": "异动提醒模板",
         "template": "{metric_name}快速{direction} ({old_val} → {new_val})，关注{suggestion}",
         "preview": "结构扩散指数快速上行 (0.45 → 0.62)，关注低位补涨"
       }
     ]'::jsonb,
        TRUE,
        '默认文案模板配置',
        1
    );
-- ============================================
-- 6. 使用示例查询
-- ============================================
/*
 -- 查询市场定义配置（默认配置）
 SELECT * FROM public.system_config
 WHERE config_category = 'market'
 AND config_type = 'market_definition'
 AND is_default = TRUE
 AND is_active = TRUE
 LIMIT 1;
 
 -- 查询所有市场相关配置
 SELECT * FROM public.system_config
 WHERE config_category = 'market'
 AND is_active = TRUE
 ORDER BY config_type, is_default DESC, created_at DESC;
 
 -- 查询指定配置类型的配置
 SELECT * FROM public.system_config
 WHERE config_category = 'market'
 AND config_type = 'phase_definitions'
 AND is_default = TRUE
 AND is_active = TRUE;
 
 -- 查询所有配置分类
 SELECT DISTINCT config_category FROM public.system_config
 WHERE is_active = TRUE
 ORDER BY config_category;
 
 -- 查询指定分类的所有配置类型
 SELECT DISTINCT config_type FROM public.system_config
 WHERE config_category = 'market'
 AND is_active = TRUE
 ORDER BY config_type;
 
 -- 更新配置值
 UPDATE public.system_config
 SET config_value = '{"primary_market": "US", "default_anchors": "SPX, NDX"}'::jsonb,
 updated_at = CURRENT_TIMESTAMP,
 updated_by = 'admin'
 WHERE id = 1;
 
 -- 设置默认配置（需要先将其他配置的is_default设为false）
 UPDATE public.system_config
 SET is_default = FALSE
 WHERE config_category = 'market'
 AND config_type = 'market_definition'
 AND is_default = TRUE;
 
 UPDATE public.system_config
 SET is_default = TRUE
 WHERE id = 配置ID;
 
 -- 查询JSONB数组中的元素
 SELECT jsonb_array_elements(config_value) as phase
 FROM public.system_config
 WHERE config_category = 'market'
 AND config_type = 'phase_definitions'
 AND is_default = TRUE
 AND is_active = TRUE
 LIMIT 1;
 
 -- 查询JSONB对象中的字段
 SELECT config_value->>'primary_market' as primary_market,
 config_value->>'default_anchors' as default_anchors
 FROM public.system_config
 WHERE config_category = 'market'
 AND config_type = 'market_definition'
 AND is_default = TRUE
 AND is_active = TRUE
 LIMIT 1;
 */
-- ============================================
-- 7. 数据字典说明
-- ============================================
/*
 配置分类 (config_category) 说明：
 
 | 配置分类 | 说明 | 包含的配置类型 |
 |---------|------|-------------|
 | market | 市场配置 | market_definition, phase_definitions, constraint_dimensions, metric_mapping_rules, permission_rules, text_templates |
 | strategy | 策略配置 | strategy_rules, factor_definitions, robot_config |
 | rule | 规则配置 | validation_rules, calculation_rules |
 | template | 模板配置 | report_templates, notification_templates |
 | system | 系统配置 | system_settings, api_config |
 
 配置类型 (config_type) 说明：
 
 | 配置类型 | 说明 | config_value 结构示例 |
 |---------|------|---------------------|
 | market_definition | 市场定义配置 | {"primary_market": "CN_A", "default_anchors": "000001.SH, 399006.SZ, 000300.SH"} |
 | phase_definitions | Phase定义配置 | [{"id": "P1", "name": "...", "description": "...", "tag": "P1"}, ...] |
 | constraint_dimensions | 约束维度定义配置 | [{"id": "Rates", "name_zh": "利率", "core_question": "..."}, ...] |
 | metric_mapping_rules | 指标映射规则配置 | [{"metric": "DR007", "conditions": [...]}, ...] |
 | permission_rules | 环境许可度规则配置 | [{"level": "high", "condition": "...", "position_range": "..."}, ...] |
 | text_templates | 文案模板配置 | [{"name": "...", "template": "...", "preview": "..."}, ...] |
 
 配置键 (config_key) 说明：
 - 'default': 默认配置
 - 'v1', 'v2', ...: 版本配置
 - 'backup_20240101': 备份配置（带日期）
 
 配置值 (config_value) 说明：
 - 使用 JSONB 格式存储，支持灵活的嵌套结构
 - 可以使用 PostgreSQL 的 JSONB 操作符进行查询和更新
 - 支持索引（GIN索引）以提高查询性能
 
 与 user_config 表的区别：
 - system_config 存储系统级别的全局配置，不区分用户
 - user_config 存储用户级别的个性化配置，可以为特定用户定制
 - system_config 使用 config_category 替代 user_id 来组织配置
 - system_config 增加了 created_by 和 updated_by 字段用于审计
 */