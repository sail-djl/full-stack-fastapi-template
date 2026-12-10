-- ============================================
-- Tushare Pro 美国国债长期利率表
-- 对应 API: us_tltr
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema（如果还没有）
-- ============================================
CREATE SCHEMA IF NOT EXISTS macro;
COMMENT ON SCHEMA macro IS '宏观经济数据模块';

-- ============================================
-- 2. 创建 美国国债长期利率表
-- ============================================
CREATE TABLE macro.us_treasury_long_term (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    date DATE PRIMARY KEY,
    -- 日期
    -- 长期利率数据（单位：%）
    ltc NUMERIC(10, 4),
    -- 收益率 LT COMPOSITE (>10 Yrs)
    cmt NUMERIC(10, 4),
    -- 20年期CMT利率(TREASURY 20-Yr CMT)
    e_factor NUMERIC(10, 4),
    -- 外推因子EXTRAPOLATION FACTOR
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    -- 创建时间
);

-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE macro.us_treasury_long_term IS '美国国债长期利率表 - 对应 Tushare Pro us_tltr 接口';
COMMENT ON COLUMN macro.us_treasury_long_term.id IS '自增ID';
COMMENT ON COLUMN macro.us_treasury_long_term.date IS '日期，主键';
COMMENT ON COLUMN macro.us_treasury_long_term.ltc IS '收益率 LT COMPOSITE (>10 Yrs)（%）';
COMMENT ON COLUMN macro.us_treasury_long_term.cmt IS '20年期CMT利率(TREASURY 20-Yr CMT)（%）';
COMMENT ON COLUMN macro.us_treasury_long_term.e_factor IS '外推因子EXTRAPOLATION FACTOR';
COMMENT ON COLUMN macro.us_treasury_long_term.update_time IS '更新时间';
COMMENT ON COLUMN macro.us_treasury_long_term.create_time IS '创建时间';

-- ============================================
-- 4. 索引设计
-- ============================================
-- 日期索引（已为主键，自动创建）
-- 创建时间索引
CREATE INDEX idx_us_tltr_create_time ON macro.us_treasury_long_term(create_time);
-- 更新时间索引
CREATE INDEX idx_us_tltr_update_time ON macro.us_treasury_long_term(update_time);


