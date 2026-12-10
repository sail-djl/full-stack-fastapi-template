-- ============================================
-- Tushare Pro 美国短期国债利率表
-- 对应 API: us_tbr
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema（如果还没有）
-- ============================================
CREATE SCHEMA IF NOT EXISTS macro;
COMMENT ON SCHEMA macro IS '宏观经济数据模块';

-- ============================================
-- 2. 创建 美国短期国债利率表
-- ============================================
CREATE TABLE macro.us_treasury_bill (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    date DATE PRIMARY KEY,
    -- 日期
    -- 4周国债利率
    w4_bd NUMERIC(10, 4),
    -- 4周银行折现收益率（%）
    w4_ce NUMERIC(10, 4),
    -- 4周票面利率（%）
    -- 8周国债利率
    w8_bd NUMERIC(10, 4),
    -- 8周银行折现收益率（%）
    w8_ce NUMERIC(10, 4),
    -- 8周票面利率（%）
    -- 13周国债利率
    w13_bd NUMERIC(10, 4),
    -- 13周银行折现收益率（%）
    w13_ce NUMERIC(10, 4),
    -- 13周票面利率（%）
    -- 17周国债利率（数据从20221019开始）
    w17_bd NUMERIC(10, 4),
    -- 17周银行折现收益率（%）
    w17_ce NUMERIC(10, 4),
    -- 17周票面利率（%）
    -- 26周国债利率
    w26_bd NUMERIC(10, 4),
    -- 26周银行折现收益率（%）
    w26_ce NUMERIC(10, 4),
    -- 26周票面利率（%）
    -- 52周国债利率
    w52_bd NUMERIC(10, 4),
    -- 52周银行折现收益率（%）
    w52_ce NUMERIC(10, 4),
    -- 52周票面利率（%）
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    -- 创建时间
);

-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE macro.us_treasury_bill IS '美国短期国债利率表 - 对应 Tushare Pro us_tbr 接口';
COMMENT ON COLUMN macro.us_treasury_bill.id IS '自增ID';
COMMENT ON COLUMN macro.us_treasury_bill.date IS '日期，主键';
COMMENT ON COLUMN macro.us_treasury_bill.w4_bd IS '4周银行折现收益率（%）';
COMMENT ON COLUMN macro.us_treasury_bill.w4_ce IS '4周票面利率（%）';
COMMENT ON COLUMN macro.us_treasury_bill.w8_bd IS '8周银行折现收益率（%）';
COMMENT ON COLUMN macro.us_treasury_bill.w8_ce IS '8周票面利率（%）';
COMMENT ON COLUMN macro.us_treasury_bill.w13_bd IS '13周银行折现收益率（%）';
COMMENT ON COLUMN macro.us_treasury_bill.w13_ce IS '13周票面利率（%）';
COMMENT ON COLUMN macro.us_treasury_bill.w17_bd IS '17周银行折现收益率（%），数据从20221019开始';
COMMENT ON COLUMN macro.us_treasury_bill.w17_ce IS '17周票面利率（%），数据从20221019开始';
COMMENT ON COLUMN macro.us_treasury_bill.w26_bd IS '26周银行折现收益率（%）';
COMMENT ON COLUMN macro.us_treasury_bill.w26_ce IS '26周票面利率（%）';
COMMENT ON COLUMN macro.us_treasury_bill.w52_bd IS '52周银行折现收益率（%）';
COMMENT ON COLUMN macro.us_treasury_bill.w52_ce IS '52周票面利率（%）';
COMMENT ON COLUMN macro.us_treasury_bill.update_time IS '更新时间';
COMMENT ON COLUMN macro.us_treasury_bill.create_time IS '创建时间';

-- ============================================
-- 4. 索引设计
-- ============================================
-- 日期索引（已为主键，自动创建）
-- 创建时间索引
CREATE INDEX idx_us_tbr_create_time ON macro.us_treasury_bill(create_time);
-- 更新时间索引
CREATE INDEX idx_us_tbr_update_time ON macro.us_treasury_bill(update_time);


