-- ============================================
-- Tushare Pro 美国国债实际收益率曲线利率表
-- 对应 API: us_trycr
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema（如果还没有）
-- ============================================
CREATE SCHEMA IF NOT EXISTS macro;
COMMENT ON SCHEMA macro IS '宏观经济数据模块';

-- ============================================
-- 2. 创建 美国国债实际收益率曲线利率表
-- ============================================
CREATE TABLE macro.us_treasury_real_yield_curve (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    date DATE PRIMARY KEY,
    -- 日期
    -- 实际利率（单位：%）
    y5 NUMERIC(10, 4),
    -- 5年期
    y7 NUMERIC(10, 4),
    -- 7年期
    y10 NUMERIC(10, 4),
    -- 10年期
    y20 NUMERIC(10, 4),
    -- 20年期
    y30 NUMERIC(10, 4),
    -- 30年期
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    -- 创建时间
);

-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE macro.us_treasury_real_yield_curve IS '美国国债实际收益率曲线利率表 - 对应 Tushare Pro us_trycr 接口';
COMMENT ON COLUMN macro.us_treasury_real_yield_curve.id IS '自增ID';
COMMENT ON COLUMN macro.us_treasury_real_yield_curve.date IS '日期，主键';
COMMENT ON COLUMN macro.us_treasury_real_yield_curve.y5 IS '5年期实际利率（%）';
COMMENT ON COLUMN macro.us_treasury_real_yield_curve.y7 IS '7年期实际利率（%）';
COMMENT ON COLUMN macro.us_treasury_real_yield_curve.y10 IS '10年期实际利率（%）';
COMMENT ON COLUMN macro.us_treasury_real_yield_curve.y20 IS '20年期实际利率（%）';
COMMENT ON COLUMN macro.us_treasury_real_yield_curve.y30 IS '30年期实际利率（%）';
COMMENT ON COLUMN macro.us_treasury_real_yield_curve.update_time IS '更新时间';
COMMENT ON COLUMN macro.us_treasury_real_yield_curve.create_time IS '创建时间';

-- ============================================
-- 4. 索引设计
-- ============================================
-- 日期索引（已为主键，自动创建）
-- 创建时间索引
CREATE INDEX idx_us_trycr_create_time ON macro.us_treasury_real_yield_curve(create_time);
-- 更新时间索引
CREATE INDEX idx_us_trycr_update_time ON macro.us_treasury_real_yield_curve(update_time);


