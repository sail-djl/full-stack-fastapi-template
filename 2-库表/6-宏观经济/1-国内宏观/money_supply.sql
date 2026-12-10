-- ============================================
-- Tushare Pro 货币供应量表
-- 对应 API: cn_m
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema（如果还没有）
-- ============================================
CREATE SCHEMA IF NOT EXISTS macro;
COMMENT ON SCHEMA macro IS '宏观经济数据模块';

-- ============================================
-- 2. 创建 货币供应量表
-- ============================================
CREATE TABLE macro.money_supply (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    month VARCHAR(10) PRIMARY KEY,
    -- 月份 YYYYMM
    -- M0数据（单位：亿元）
    m0 NUMERIC(20, 4),
    -- M0
    m0_yoy NUMERIC(10, 4),
    -- M0同比（%）
    m0_mom NUMERIC(10, 4),
    -- M0环比（%）
    -- M1数据（单位：亿元）
    m1 NUMERIC(20, 4),
    -- M1
    m1_yoy NUMERIC(10, 4),
    -- M1同比（%）
    m1_mom NUMERIC(10, 4),
    -- M1环比（%）
    -- M2数据（单位：亿元）
    m2 NUMERIC(20, 4),
    -- M2
    m2_yoy NUMERIC(10, 4),
    -- M2同比（%）
    m2_mom NUMERIC(10, 4),
    -- M2环比（%）
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    -- 创建时间
);

-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE macro.money_supply IS '货币供应量表 - 对应 Tushare Pro cn_m 接口';
COMMENT ON COLUMN macro.money_supply.id IS '自增ID';
COMMENT ON COLUMN macro.money_supply.month IS '月份，主键（YYYYMM）';
COMMENT ON COLUMN macro.money_supply.m0 IS 'M0（亿元）';
COMMENT ON COLUMN macro.money_supply.m0_yoy IS 'M0同比（%）';
COMMENT ON COLUMN macro.money_supply.m0_mom IS 'M0环比（%）';
COMMENT ON COLUMN macro.money_supply.m1 IS 'M1（亿元）';
COMMENT ON COLUMN macro.money_supply.m1_yoy IS 'M1同比（%）';
COMMENT ON COLUMN macro.money_supply.m1_mom IS 'M1环比（%）';
COMMENT ON COLUMN macro.money_supply.m2 IS 'M2（亿元）';
COMMENT ON COLUMN macro.money_supply.m2_yoy IS 'M2同比（%）';
COMMENT ON COLUMN macro.money_supply.m2_mom IS 'M2环比（%）';
COMMENT ON COLUMN macro.money_supply.update_time IS '更新时间';
COMMENT ON COLUMN macro.money_supply.create_time IS '创建时间';

-- ============================================
-- 4. 索引设计
-- ============================================
-- 月份索引（已为主键，自动创建）
-- 创建时间索引
CREATE INDEX idx_money_supply_create_time ON macro.money_supply(create_time);
-- 更新时间索引
CREATE INDEX idx_money_supply_update_time ON macro.money_supply(update_time);


