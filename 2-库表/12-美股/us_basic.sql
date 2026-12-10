-- ============================================
-- Tushare Pro 美股列表表
-- 对应 API: us_basic
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema
-- ============================================
-- 创建 us_stock schema（如果还没有）
CREATE SCHEMA IF NOT EXISTS us_stock;
COMMENT ON SCHEMA us_stock IS '美股数据模块';
-- ============================================
-- 2. 创建美股列表表
-- ============================================
CREATE TABLE us_stock.us_basic (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    ts_code VARCHAR(20) PRIMARY KEY,
    -- 美股代码
    -- 基本信息
    name VARCHAR(200),
    -- 中文名称
    enname VARCHAR(500),
    -- 英文名称
    classify VARCHAR(10),
    -- 分类（ADR/GDR/EQ）
    -- 日期信息
    list_date DATE,
    -- 上市日期
    delist_date DATE,
    -- 退市日期
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    CONSTRAINT us_basic_ts_code_check CHECK (
        ts_code IS NOT NULL
        AND ts_code != ''
    )
);
-- ============================================
-- 3. 添加表注释和字段注释
-- ============================================
COMMENT ON TABLE us_stock.us_basic IS '美股列表表';
COMMENT ON COLUMN us_stock.us_basic.id IS '自增ID';
COMMENT ON COLUMN us_stock.us_basic.ts_code IS '美股代码';
COMMENT ON COLUMN us_stock.us_basic.name IS '中文名称';
COMMENT ON COLUMN us_stock.us_basic.enname IS '英文名称';
COMMENT ON COLUMN us_stock.us_basic.classify IS '分类（ADR/GDR/EQ）';
COMMENT ON COLUMN us_stock.us_basic.list_date IS '上市日期';
COMMENT ON COLUMN us_stock.us_basic.delist_date IS '退市日期';
COMMENT ON COLUMN us_stock.us_basic.update_time IS '更新时间';
-- ============================================
-- 4. 创建索引
-- ============================================
-- 分类索引
CREATE INDEX idx_us_basic_classify ON us_stock.us_basic(classify);
-- 上市日期索引
CREATE INDEX idx_us_basic_list_date ON us_stock.us_basic(list_date);
-- 更新时间索引
CREATE INDEX idx_us_basic_update_time ON us_stock.us_basic(update_time);