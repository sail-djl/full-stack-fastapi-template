-- ============================================
-- Tushare Pro 外汇基础信息表（海外）
-- 对应 API: fx_obasic
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema
-- ============================================
-- 创建 forex schema（如果还没有）
CREATE SCHEMA IF NOT EXISTS forex;
COMMENT ON SCHEMA forex IS '外汇数据模块';
-- ============================================
-- 2. 创建外汇基础信息表
-- ============================================
CREATE TABLE forex.fx_obasic (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    ts_code VARCHAR(50) PRIMARY KEY,
    -- 外汇代码
    -- 基本信息
    name VARCHAR(200) NOT NULL,
    -- 名称
    classify VARCHAR(50),
    -- 分类（FX/INDEX/COMMODITY/METAL/BUND/CRYPTO/FX_BASKET）
    exchange VARCHAR(50),
    -- 交易商
    -- 交易规格
    min_unit NUMERIC(20, 4),
    -- 最小交易单位
    max_unit NUMERIC(20, 4),
    -- 最大交易单位
    pip NUMERIC(12, 4),
    -- 点
    pip_cost NUMERIC(12, 4),
    -- 点值
    traget_spread NUMERIC(12, 4),
    -- 目标差价
    min_stop_distance NUMERIC(12, 4),
    -- 最小止损距离（点子）
    -- 交易时间
    trading_hours TEXT,
    -- 交易时间
    break_time TEXT,
    -- 休市时间
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    CONSTRAINT fx_obasic_ts_code_check CHECK (
        ts_code IS NOT NULL
        AND ts_code != ''
    )
);
-- ============================================
-- 3. 添加表注释和字段注释
-- ============================================
COMMENT ON TABLE forex.fx_obasic IS '外汇基础信息表（海外）';
COMMENT ON COLUMN forex.fx_obasic.id IS '自增ID';
COMMENT ON COLUMN forex.fx_obasic.ts_code IS '外汇代码';
COMMENT ON COLUMN forex.fx_obasic.name IS '名称';
COMMENT ON COLUMN forex.fx_obasic.classify IS '分类（FX/INDEX/COMMODITY/METAL/BUND/CRYPTO/FX_BASKET）';
COMMENT ON COLUMN forex.fx_obasic.exchange IS '交易商';
COMMENT ON COLUMN forex.fx_obasic.min_unit IS '最小交易单位';
COMMENT ON COLUMN forex.fx_obasic.max_unit IS '最大交易单位';
COMMENT ON COLUMN forex.fx_obasic.pip IS '点';
COMMENT ON COLUMN forex.fx_obasic.pip_cost IS '点值';
COMMENT ON COLUMN forex.fx_obasic.traget_spread IS '目标差价';
COMMENT ON COLUMN forex.fx_obasic.min_stop_distance IS '最小止损距离（点子）';
COMMENT ON COLUMN forex.fx_obasic.trading_hours IS '交易时间';
COMMENT ON COLUMN forex.fx_obasic.break_time IS '休市时间';
COMMENT ON COLUMN forex.fx_obasic.update_time IS '更新时间';
-- ============================================
-- 4. 创建索引
-- ============================================
-- 分类索引
CREATE INDEX idx_fx_obasic_classify ON forex.fx_obasic(classify);
-- 交易商索引
CREATE INDEX idx_fx_obasic_exchange ON forex.fx_obasic(exchange);
-- 更新时间索引
CREATE INDEX idx_fx_obasic_update_time ON forex.fx_obasic(update_time);