-- ============================================
-- Tushare Pro CPI居民消费价格指数表
-- 对应 API: cn_cpi
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema（如果还没有）
-- ============================================
CREATE SCHEMA IF NOT EXISTS macro;
COMMENT ON SCHEMA macro IS '宏观经济数据模块';
-- ============================================
-- 2. 创建 CPI居民消费价格指数表
-- ============================================
CREATE TABLE macro.cpi (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    month VARCHAR(10) PRIMARY KEY,
    -- 月份 YYYYMM
    -- 全国数据
    nt_val NUMERIC(10, 4),
    -- 全国当月值
    nt_yoy NUMERIC(10, 4),
    -- 全国同比（%）
    nt_mom NUMERIC(10, 4),
    -- 全国环比（%）
    nt_accu NUMERIC(10, 4),
    -- 全国累计值
    -- 城市数据
    town_val NUMERIC(10, 4),
    -- 城市当月值
    town_yoy NUMERIC(10, 4),
    -- 城市同比（%）
    town_mom NUMERIC(10, 4),
    -- 城市环比（%）
    town_accu NUMERIC(10, 4),
    -- 城市累计值
    -- 农村数据
    cnt_val NUMERIC(10, 4),
    -- 农村当月值
    cnt_yoy NUMERIC(10, 4),
    -- 农村同比（%）
    cnt_mom NUMERIC(10, 4),
    -- 农村环比（%）
    cnt_accu NUMERIC(10, 4),
    -- 农村累计值
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP -- 创建时间
);
-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE macro.cpi IS 'CPI居民消费价格指数表 - 对应 Tushare Pro cn_cpi 接口';
COMMENT ON COLUMN macro.cpi.id IS '自增ID';
COMMENT ON COLUMN macro.cpi.month IS '月份，主键（YYYYMM）';
COMMENT ON COLUMN macro.cpi.nt_val IS '全国当月值';
COMMENT ON COLUMN macro.cpi.nt_yoy IS '全国同比（%）';
COMMENT ON COLUMN macro.cpi.nt_mom IS '全国环比（%）';
COMMENT ON COLUMN macro.cpi.nt_accu IS '全国累计值';
COMMENT ON COLUMN macro.cpi.town_val IS '城市当月值';
COMMENT ON COLUMN macro.cpi.town_yoy IS '城市同比（%）';
COMMENT ON COLUMN macro.cpi.town_mom IS '城市环比（%）';
COMMENT ON COLUMN macro.cpi.town_accu IS '城市累计值';
COMMENT ON COLUMN macro.cpi.cnt_val IS '农村当月值';
COMMENT ON COLUMN macro.cpi.cnt_yoy IS '农村同比（%）';
COMMENT ON COLUMN macro.cpi.cnt_mom IS '农村环比（%）';
COMMENT ON COLUMN macro.cpi.cnt_accu IS '农村累计值';
COMMENT ON COLUMN macro.cpi.update_time IS '更新时间';
COMMENT ON COLUMN macro.cpi.create_time IS '创建时间';
-- ============================================
-- 4. 索引设计
-- ============================================
-- 月份索引（已为主键，自动创建）
-- 创建时间索引
CREATE INDEX idx_cpi_create_time ON macro.cpi(create_time);
-- 更新时间索引
CREATE INDEX idx_cpi_update_time ON macro.cpi(update_time);