-- ============================================
-- Tushare Pro GDP数据表
-- 对应 API: cn_gdp
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema（如果还没有）
-- ============================================
CREATE SCHEMA IF NOT EXISTS macro;
COMMENT ON SCHEMA macro IS '宏观经济数据模块';
-- ============================================
-- 2. 创建 GDP数据表
-- ============================================
CREATE TABLE macro.gdp (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    quarter VARCHAR(10) PRIMARY KEY,
    -- 季度（如：2019Q1）
    -- GDP数据（单位：亿元）
    gdp NUMERIC(20, 4),
    -- GDP累计值
    gdp_yoy NUMERIC(10, 4),
    -- 当季同比增速（%）
    -- 第一产业
    pi NUMERIC(20, 4),
    -- 第一产业累计值（亿元）
    pi_yoy NUMERIC(10, 4),
    -- 第一产业同比增速（%）
    -- 第二产业
    si NUMERIC(20, 4),
    -- 第二产业累计值（亿元）
    si_yoy NUMERIC(10, 4),
    -- 第二产业同比增速（%）
    -- 第三产业
    ti NUMERIC(20, 4),
    -- 第三产业累计值（亿元）
    ti_yoy NUMERIC(10, 4),
    -- 第三产业同比增速（%）
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP -- 创建时间
);
-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE macro.gdp IS 'GDP数据表 - 对应 Tushare Pro cn_gdp 接口';
COMMENT ON COLUMN macro.gdp.id IS '自增ID';
COMMENT ON COLUMN macro.gdp.quarter IS '季度，主键（如：2019Q1）';
COMMENT ON COLUMN macro.gdp.gdp IS 'GDP累计值（亿元）';
COMMENT ON COLUMN macro.gdp.gdp_yoy IS '当季同比增速（%）';
COMMENT ON COLUMN macro.gdp.pi IS '第一产业累计值（亿元）';
COMMENT ON COLUMN macro.gdp.pi_yoy IS '第一产业同比增速（%）';
COMMENT ON COLUMN macro.gdp.si IS '第二产业累计值（亿元）';
COMMENT ON COLUMN macro.gdp.si_yoy IS '第二产业同比增速（%）';
COMMENT ON COLUMN macro.gdp.ti IS '第三产业累计值（亿元）';
COMMENT ON COLUMN macro.gdp.ti_yoy IS '第三产业同比增速（%）';
COMMENT ON COLUMN macro.gdp.update_time IS '更新时间';
COMMENT ON COLUMN macro.gdp.create_time IS '创建时间';
-- ============================================
-- 4. 索引设计
-- ============================================
-- 季度索引（已为主键，自动创建）
-- 创建时间索引
CREATE INDEX idx_gdp_create_time ON macro.gdp(create_time);
-- 更新时间索引
CREATE INDEX idx_gdp_update_time ON macro.gdp(update_time);
