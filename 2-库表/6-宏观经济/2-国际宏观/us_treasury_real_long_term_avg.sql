-- ============================================
-- Tushare Pro 美国国债实际长期利率平均值表
-- 对应 API: us_trltr
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema（如果还没有）
-- ============================================
CREATE SCHEMA IF NOT EXISTS macro;
COMMENT ON SCHEMA macro IS '宏观经济数据模块';
-- ============================================
-- 2. 创建 美国国债实际长期利率平均值表
-- ============================================
CREATE TABLE macro.us_treasury_real_long_term_avg (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    date DATE PRIMARY KEY,
    -- 日期
    -- 实际长期利率平均值（单位：%）
    ltr_avg NUMERIC(10, 4),
    -- 实际平均利率LT Real Average (10> Yrs)
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP -- 创建时间
);
-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE macro.us_treasury_real_long_term_avg IS '美国国债实际长期利率平均值表 - 对应 Tushare Pro us_trltr 接口';
COMMENT ON COLUMN macro.us_treasury_real_long_term_avg.id IS '自增ID';
COMMENT ON COLUMN macro.us_treasury_real_long_term_avg.date IS '日期，主键';
COMMENT ON COLUMN macro.us_treasury_real_long_term_avg.ltr_avg IS '实际平均利率LT Real Average (10> Yrs)（%）';
COMMENT ON COLUMN macro.us_treasury_real_long_term_avg.update_time IS '更新时间';
COMMENT ON COLUMN macro.us_treasury_real_long_term_avg.create_time IS '创建时间';
-- ============================================
-- 4. 索引设计
-- ============================================
-- 日期索引（已为主键，自动创建）
-- 创建时间索引
CREATE INDEX idx_us_trltr_create_time ON macro.us_treasury_real_long_term_avg(create_time);
-- 更新时间索引
CREATE INDEX idx_us_trltr_update_time ON macro.us_treasury_real_long_term_avg(update_time);