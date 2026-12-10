-- ============================================
-- Tushare Pro 社融增量（月度）表
-- 对应 API: sf_month
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema（如果还没有）
-- ============================================
CREATE SCHEMA IF NOT EXISTS macro;
COMMENT ON SCHEMA macro IS '宏观经济数据模块';
-- ============================================
-- 2. 创建 社融增量（月度）表
-- ============================================
CREATE TABLE macro.social_financing (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    month VARCHAR(10) PRIMARY KEY,
    -- 月度 YYYYMM
    -- 社融数据
    inc_month NUMERIC(20, 4),
    -- 社融增量当月值（亿元）
    inc_cumval NUMERIC(20, 4),
    -- 社融增量累计值（亿元）
    stk_endval NUMERIC(20, 4),
    -- 社融存量期末值（万亿元）
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP -- 创建时间
);
-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE macro.social_financing IS '社融增量（月度）表 - 对应 Tushare Pro sf_month 接口';
COMMENT ON COLUMN macro.social_financing.id IS '自增ID';
COMMENT ON COLUMN macro.social_financing.month IS '月度，主键（YYYYMM）';
COMMENT ON COLUMN macro.social_financing.inc_month IS '社融增量当月值（亿元）';
COMMENT ON COLUMN macro.social_financing.inc_cumval IS '社融增量累计值（亿元）';
COMMENT ON COLUMN macro.social_financing.stk_endval IS '社融存量期末值（万亿元）';
COMMENT ON COLUMN macro.social_financing.update_time IS '更新时间';
COMMENT ON COLUMN macro.social_financing.create_time IS '创建时间';
-- ============================================
-- 4. 索引设计
-- ============================================
-- 月份索引（已为主键，自动创建）
-- 创建时间索引
CREATE INDEX idx_social_financing_create_time ON macro.social_financing(create_time);
-- 更新时间索引
CREATE INDEX idx_social_financing_update_time ON macro.social_financing(update_time);