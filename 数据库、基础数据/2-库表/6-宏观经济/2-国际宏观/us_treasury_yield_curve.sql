-- ============================================
-- Tushare Pro 美国国债收益率曲线利率表（日频）
-- 对应 API: us_tycr
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema（如果还没有）
-- ============================================
CREATE SCHEMA IF NOT EXISTS macro;
COMMENT ON SCHEMA macro IS '宏观经济数据模块';
-- ============================================
-- 2. 创建 美国国债收益率曲线利率表
-- ============================================
CREATE TABLE macro.us_treasury_yield_curve (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    date DATE PRIMARY KEY,
    -- 日期
    -- 短期利率（单位：%）
    m1 NUMERIC(10, 4),
    -- 1月期
    m2 NUMERIC(10, 4),
    -- 2月期
    m3 NUMERIC(10, 4),
    -- 3月期
    m4 NUMERIC(10, 4),
    -- 4月期（数据从20221019开始）
    m6 NUMERIC(10, 4),
    -- 6月期
    -- 长期利率（单位：%）
    y1 NUMERIC(10, 4),
    -- 1年期
    y2 NUMERIC(10, 4),
    -- 2年期
    y3 NUMERIC(10, 4),
    -- 3年期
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
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP -- 创建时间
);
-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE macro.us_treasury_yield_curve IS '美国国债收益率曲线利率表（日频） - 对应 Tushare Pro us_tycr 接口';
COMMENT ON COLUMN macro.us_treasury_yield_curve.id IS '自增ID';
COMMENT ON COLUMN macro.us_treasury_yield_curve.date IS '日期，主键';
COMMENT ON COLUMN macro.us_treasury_yield_curve.m1 IS '1月期利率（%）';
COMMENT ON COLUMN macro.us_treasury_yield_curve.m2 IS '2月期利率（%）';
COMMENT ON COLUMN macro.us_treasury_yield_curve.m3 IS '3月期利率（%）';
COMMENT ON COLUMN macro.us_treasury_yield_curve.m4 IS '4月期利率（%），数据从20221019开始';
COMMENT ON COLUMN macro.us_treasury_yield_curve.m6 IS '6月期利率（%）';
COMMENT ON COLUMN macro.us_treasury_yield_curve.y1 IS '1年期利率（%）';
COMMENT ON COLUMN macro.us_treasury_yield_curve.y2 IS '2年期利率（%）';
COMMENT ON COLUMN macro.us_treasury_yield_curve.y3 IS '3年期利率（%）';
COMMENT ON COLUMN macro.us_treasury_yield_curve.y5 IS '5年期利率（%）';
COMMENT ON COLUMN macro.us_treasury_yield_curve.y7 IS '7年期利率（%）';
COMMENT ON COLUMN macro.us_treasury_yield_curve.y10 IS '10年期利率（%）';
COMMENT ON COLUMN macro.us_treasury_yield_curve.y20 IS '20年期利率（%）';
COMMENT ON COLUMN macro.us_treasury_yield_curve.y30 IS '30年期利率（%）';
COMMENT ON COLUMN macro.us_treasury_yield_curve.update_time IS '更新时间';
COMMENT ON COLUMN macro.us_treasury_yield_curve.create_time IS '创建时间';
-- ============================================
-- 4. 索引设计
-- ============================================
-- 日期索引（已为主键，自动创建）
-- 创建时间索引
CREATE INDEX idx_us_tycr_create_time ON macro.us_treasury_yield_curve(create_time);
-- 更新时间索引
CREATE INDEX idx_us_tycr_update_time ON macro.us_treasury_yield_curve(update_time);