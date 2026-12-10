-- ============================================
-- Tushare Pro 期权合约信息表
-- 对应 API: opt_basic
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema
-- ============================================
-- 创建 option schema（如果还没有）
CREATE SCHEMA IF NOT EXISTS "option";
COMMENT ON SCHEMA "option" IS '期权数据模块';
-- ============================================
-- 2. 创建期权合约信息表
-- ============================================
CREATE TABLE "option".opt_basic (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    ts_code VARCHAR(50) PRIMARY KEY,
    -- TS代码
    -- 基本信息
    exchange VARCHAR(10) NOT NULL,
    -- 交易市场
    name VARCHAR(100) NOT NULL,
    -- 合约名称
    per_unit VARCHAR(50),
    -- 合约单位
    opt_code VARCHAR(50),
    -- 标的合约代码
    opt_type VARCHAR(20),
    -- 合约类型
    call_put VARCHAR(10),
    -- 期权类型（C-认购，P-认沽）
    exercise_type VARCHAR(20),
    -- 行权方式（美式、欧式等）
    exercise_price NUMERIC(12, 4),
    -- 行权价格
    s_month VARCHAR(10),
    -- 结算月
    -- 日期信息
    maturity_date DATE,
    -- 到期日
    list_price NUMERIC(12, 4),
    -- 挂牌基准价
    list_date DATE,
    -- 开始交易日期
    delist_date DATE,
    -- 最后交易日期
    last_edate DATE,
    -- 最后行权日期
    last_ddate DATE,
    -- 最后交割日期
    -- 交易规则
    quote_unit VARCHAR(50),
    -- 报价单位
    min_price_chg VARCHAR(50),
    -- 最小价格波幅
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    CONSTRAINT opt_basic_ts_code_check CHECK (
        ts_code IS NOT NULL
        AND ts_code != ''
    )
);
-- ============================================
-- 3. 添加表注释和字段注释
-- ============================================
COMMENT ON TABLE "option".opt_basic IS '期权合约信息表';
COMMENT ON COLUMN "option".opt_basic.id IS '自增ID';
COMMENT ON COLUMN "option".opt_basic.ts_code IS 'TS代码';
COMMENT ON COLUMN "option".opt_basic.exchange IS '交易市场';
COMMENT ON COLUMN "option".opt_basic.name IS '合约名称';
COMMENT ON COLUMN "option".opt_basic.per_unit IS '合约单位';
COMMENT ON COLUMN "option".opt_basic.opt_code IS '标的合约代码';
COMMENT ON COLUMN "option".opt_basic.opt_type IS '合约类型';
COMMENT ON COLUMN "option".opt_basic.call_put IS '期权类型（C-认购，P-认沽）';
COMMENT ON COLUMN "option".opt_basic.exercise_type IS '行权方式（美式、欧式等）';
COMMENT ON COLUMN "option".opt_basic.exercise_price IS '行权价格';
COMMENT ON COLUMN "option".opt_basic.s_month IS '结算月';
COMMENT ON COLUMN "option".opt_basic.maturity_date IS '到期日';
COMMENT ON COLUMN "option".opt_basic.list_price IS '挂牌基准价';
COMMENT ON COLUMN "option".opt_basic.list_date IS '开始交易日期';
COMMENT ON COLUMN "option".opt_basic.delist_date IS '最后交易日期';
COMMENT ON COLUMN "option".opt_basic.last_edate IS '最后行权日期';
COMMENT ON COLUMN "option".opt_basic.last_ddate IS '最后交割日期';
COMMENT ON COLUMN "option".opt_basic.quote_unit IS '报价单位';
COMMENT ON COLUMN "option".opt_basic.min_price_chg IS '最小价格波幅';
COMMENT ON COLUMN "option".opt_basic.update_time IS '更新时间';
-- ============================================
-- 4. 创建索引
-- ============================================
-- 交易所索引
CREATE INDEX idx_opt_basic_exchange ON "option".opt_basic(exchange);
-- 标的合约代码索引
CREATE INDEX idx_opt_basic_opt_code ON "option".opt_basic(opt_code);
-- 期权类型索引
CREATE INDEX idx_opt_basic_call_put ON "option".opt_basic(call_put);
-- 上市日期索引
CREATE INDEX idx_opt_basic_list_date ON "option".opt_basic(list_date);
-- 更新时间索引
CREATE INDEX idx_opt_basic_update_time ON "option".opt_basic(update_time);