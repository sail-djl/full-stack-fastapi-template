-- ============================================
-- Tushare Pro Shibor利率数据表
-- 对应 API: shibor
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema
-- ============================================
-- 创建 macro schema（如果还没有）
CREATE SCHEMA IF NOT EXISTS macro;
COMMENT ON SCHEMA macro IS '宏观经济数据模块';
-- ============================================
-- 2. 创建 Shibor利率数据表
-- ============================================
CREATE TABLE macro.shibor (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    date DATE PRIMARY KEY,
    -- 日期
    -- 利率数据（单位：%）
    on_rate NUMERIC(10, 4),
    -- 隔夜利率
    rate_1w NUMERIC(10, 4),
    -- 1周利率
    rate_2w NUMERIC(10, 4),
    -- 2周利率
    rate_1m NUMERIC(10, 4),
    -- 1个月利率
    rate_3m NUMERIC(10, 4),
    -- 3个月利率
    rate_6m NUMERIC(10, 4),
    -- 6个月利率
    rate_9m NUMERIC(10, 4),
    -- 9个月利率
    rate_1y NUMERIC(10, 4),
    -- 1年利率
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP -- 创建时间
);
-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE macro.shibor IS 'Shibor利率数据表 - 对应 Tushare Pro shibor 接口';
COMMENT ON COLUMN macro.shibor.id IS '自增ID';
COMMENT ON COLUMN macro.shibor.date IS '日期，主键';
COMMENT ON COLUMN macro.shibor.on_rate IS '隔夜利率（%）';
COMMENT ON COLUMN macro.shibor.rate_1w IS '1周利率（%）';
COMMENT ON COLUMN macro.shibor.rate_2w IS '2周利率（%）';
COMMENT ON COLUMN macro.shibor.rate_1m IS '1个月利率（%）';
COMMENT ON COLUMN macro.shibor.rate_3m IS '3个月利率（%）';
COMMENT ON COLUMN macro.shibor.rate_6m IS '6个月利率（%）';
COMMENT ON COLUMN macro.shibor.rate_9m IS '9个月利率（%）';
COMMENT ON COLUMN macro.shibor.rate_1y IS '1年利率（%）';
COMMENT ON COLUMN macro.shibor.update_time IS '更新时间';
COMMENT ON COLUMN macro.shibor.create_time IS '创建时间';
-- ============================================
-- 4. 索引设计
-- ============================================
-- 日期索引（已为主键，自动创建）
-- 创建时间索引
CREATE INDEX idx_shibor_create_time ON macro.shibor(create_time);
-- 更新时间索引
CREATE INDEX idx_shibor_update_time ON macro.shibor(update_time);