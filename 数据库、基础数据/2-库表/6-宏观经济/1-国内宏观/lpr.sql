-- ============================================
-- Tushare Pro LPR贷款基础利率表
-- 对应 API: shibor_lpr
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema（如果还没有）
-- ============================================
CREATE SCHEMA IF NOT EXISTS macro;
COMMENT ON SCHEMA macro IS '宏观经济数据模块';
-- ============================================
-- 2. 创建 LPR贷款基础利率表
-- ============================================
CREATE TABLE macro.lpr (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    date DATE PRIMARY KEY,
    -- 日期
    -- 利率数据（单位：%）
    rate_1y NUMERIC(10, 4),
    -- 1年贷款利率
    rate_5y NUMERIC(10, 4),
    -- 5年贷款利率
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP -- 创建时间
);
-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE macro.lpr IS 'LPR贷款基础利率表 - 对应 Tushare Pro shibor_lpr 接口';
COMMENT ON COLUMN macro.lpr.id IS '自增ID';
COMMENT ON COLUMN macro.lpr.date IS '日期，主键';
COMMENT ON COLUMN macro.lpr.rate_1y IS '1年贷款利率（%）';
COMMENT ON COLUMN macro.lpr.rate_5y IS '5年贷款利率（%）';
COMMENT ON COLUMN macro.lpr.update_time IS '更新时间';
COMMENT ON COLUMN macro.lpr.create_time IS '创建时间';
-- ============================================
-- 4. 索引设计
-- ============================================
-- 日期索引（已为主键，自动创建）
-- 创建时间索引
CREATE INDEX idx_lpr_create_time ON macro.lpr(create_time);
-- 更新时间索引
CREATE INDEX idx_lpr_update_time ON macro.lpr(update_time);
