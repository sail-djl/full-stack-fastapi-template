-- ============================================
-- Tushare Pro 黄金现货基础信息表
-- 对应 API: sge_basic
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema
-- ============================================
-- 创建 spot schema（如果还没有）
CREATE SCHEMA IF NOT EXISTS spot;
COMMENT ON SCHEMA spot IS '现货数据模块';
-- ============================================
-- 2. 创建黄金现货基础信息表
-- ============================================
CREATE TABLE spot.sge_basic (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    ts_code VARCHAR(20) PRIMARY KEY,
    -- 品种代码（如 Au99.95, Au99.99, Au(T+D)等）
    -- 基本信息
    ts_name VARCHAR(100) NOT NULL,
    -- 品种名称
    trade_type VARCHAR(50),
    -- 交易类型
    -- 交易规格
    t_unit NUMERIC(10, 4),
    -- 交易单位(克/手)
    p_unit NUMERIC(10, 4),
    -- 报价单位
    min_change NUMERIC(10, 4),
    -- 最小变动价位
    price_limit NUMERIC(10, 4),
    -- 每日价格最大波动限制
    min_vol INTEGER,
    -- 最小单笔报价量(手)
    max_vol INTEGER,
    -- 最大单笔报价量(手)
    -- 交易规则
    trade_mode VARCHAR(50),
    -- 交易期限
    margin_rate NUMERIC(10, 4),
    -- 保证金比例
    liq_rate NUMERIC(10, 4),
    -- 违约金比例(%)
    trade_time TEXT,
    -- 交易时间
    -- 日期信息
    list_date DATE,
    -- 上市日期
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    CONSTRAINT sge_basic_ts_code_check CHECK (
        ts_code IS NOT NULL
        AND ts_code != ''
    )
);
-- ============================================
-- 3. 添加表注释和字段注释
-- ============================================
COMMENT ON TABLE spot.sge_basic IS '上海黄金交易所现货合约基础信息表';
COMMENT ON COLUMN spot.sge_basic.id IS '自增ID';
COMMENT ON COLUMN spot.sge_basic.ts_code IS '品种代码（如 Au99.95, Au99.99, Au(T+D)等）';
COMMENT ON COLUMN spot.sge_basic.ts_name IS '品种名称';
COMMENT ON COLUMN spot.sge_basic.trade_type IS '交易类型';
COMMENT ON COLUMN spot.sge_basic.t_unit IS '交易单位(克/手)';
COMMENT ON COLUMN spot.sge_basic.p_unit IS '报价单位';
COMMENT ON COLUMN spot.sge_basic.min_change IS '最小变动价位';
COMMENT ON COLUMN spot.sge_basic.price_limit IS '每日价格最大波动限制';
COMMENT ON COLUMN spot.sge_basic.min_vol IS '最小单笔报价量(手)';
COMMENT ON COLUMN spot.sge_basic.max_vol IS '最大单笔报价量(手)';
COMMENT ON COLUMN spot.sge_basic.trade_mode IS '交易期限';
COMMENT ON COLUMN spot.sge_basic.margin_rate IS '保证金比例';
COMMENT ON COLUMN spot.sge_basic.liq_rate IS '违约金比例(%)';
COMMENT ON COLUMN spot.sge_basic.trade_time IS '交易时间';
COMMENT ON COLUMN spot.sge_basic.list_date IS '上市日期';
COMMENT ON COLUMN spot.sge_basic.update_time IS '更新时间';
-- ============================================
-- 4. 创建索引
-- ============================================
-- 品种名称索引（用于搜索）
CREATE INDEX idx_sge_basic_ts_name ON spot.sge_basic(ts_name);
-- 上市日期索引
CREATE INDEX idx_sge_basic_list_date ON spot.sge_basic(list_date);
-- 更新时间索引
CREATE INDEX idx_sge_basic_update_time ON spot.sge_basic(update_time);