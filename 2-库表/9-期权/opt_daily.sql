-- ============================================
-- Tushare Pro 期权日线行情表
-- 对应 API: opt_daily
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建期权日线行情表
-- ============================================
CREATE TABLE "option".opt_daily (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段（复合主键）
    ts_code VARCHAR(50) NOT NULL,
    -- TS代码
    trade_date DATE NOT NULL,
    -- 交易日期
    -- 基本信息
    exchange VARCHAR(10),
    -- 交易市场
    -- 价格数据
    pre_settle NUMERIC(12, 4),
    -- 昨结算价
    pre_close NUMERIC(12, 4),
    -- 前收盘价
    open NUMERIC(12, 4),
    -- 开盘价
    high NUMERIC(12, 4),
    -- 最高价
    low NUMERIC(12, 4),
    -- 最低价
    close NUMERIC(12, 4),
    -- 收盘价
    settle NUMERIC(12, 4),
    -- 结算价
    -- 成交数据
    vol NUMERIC(20, 2),
    -- 成交量(手)
    amount NUMERIC(20, 2),
    -- 成交金额(万元)
    -- 持仓数据
    oi NUMERIC(20, 2),
    -- 持仓量(手)
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    PRIMARY KEY (ts_code, trade_date),
    FOREIGN KEY (ts_code) REFERENCES "option".opt_basic(ts_code)
) PARTITION BY RANGE (trade_date);
-- ============================================
-- 2. 创建分区（按年分区）
-- 数据追溯起点：2000年1月1日
-- ============================================
-- 2000-2010年分区（历史数据）
CREATE TABLE "option".opt_daily_2000_2010 PARTITION OF "option".opt_daily FOR
VALUES
FROM ('2000-01-01') TO ('2011-01-01');
-- 2011-2015年分区
CREATE TABLE "option".opt_daily_2011_2015 PARTITION OF "option".opt_daily FOR
VALUES
FROM ('2011-01-01') TO ('2016-01-01');
-- 2016年分区
CREATE TABLE "option".opt_daily_2016 PARTITION OF "option".opt_daily FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');
-- 2017年分区
CREATE TABLE "option".opt_daily_2017 PARTITION OF "option".opt_daily FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');
-- 2018年分区
CREATE TABLE "option".opt_daily_2018 PARTITION OF "option".opt_daily FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');
-- 2019年分区
CREATE TABLE "option".opt_daily_2019 PARTITION OF "option".opt_daily FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');
-- 2020年分区
CREATE TABLE "option".opt_daily_2020 PARTITION OF "option".opt_daily FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');
-- 2021年分区
CREATE TABLE "option".opt_daily_2021 PARTITION OF "option".opt_daily FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');
-- 2022年分区
CREATE TABLE "option".opt_daily_2022 PARTITION OF "option".opt_daily FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');
-- 2023年分区
CREATE TABLE "option".opt_daily_2023 PARTITION OF "option".opt_daily FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');
-- 2024年分区
CREATE TABLE "option".opt_daily_2024 PARTITION OF "option".opt_daily FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');
-- 2025年分区
CREATE TABLE "option".opt_daily_2025 PARTITION OF "option".opt_daily FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');
-- 2026年分区
CREATE TABLE "option".opt_daily_2026 PARTITION OF "option".opt_daily FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');
-- 2027年分区
CREATE TABLE "option".opt_daily_2027 PARTITION OF "option".opt_daily FOR
VALUES
FROM ('2027-01-01') TO ('2028-01-01');
-- 2028年分区
CREATE TABLE "option".opt_daily_2028 PARTITION OF "option".opt_daily FOR
VALUES
FROM ('2028-01-01') TO ('2029-01-01');
-- 2029年分区
CREATE TABLE "option".opt_daily_2029 PARTITION OF "option".opt_daily FOR
VALUES
FROM ('2029-01-01') TO ('2030-01-01');
-- 2030年及以后分区（默认分区）
CREATE TABLE "option".opt_daily_default PARTITION OF "option".opt_daily FOR
VALUES
FROM ('2030-01-01') TO (MAXVALUE);
-- ============================================
-- 3. 添加表注释和字段注释
-- ============================================
COMMENT ON TABLE "option".opt_daily IS '期权日线行情表';
COMMENT ON COLUMN "option".opt_daily.id IS '自增ID';
COMMENT ON COLUMN "option".opt_daily.ts_code IS 'TS代码';
COMMENT ON COLUMN "option".opt_daily.trade_date IS '交易日期';
COMMENT ON COLUMN "option".opt_daily.exchange IS '交易市场';
COMMENT ON COLUMN "option".opt_daily.pre_settle IS '昨结算价';
COMMENT ON COLUMN "option".opt_daily.pre_close IS '前收盘价';
COMMENT ON COLUMN "option".opt_daily.open IS '开盘价';
COMMENT ON COLUMN "option".opt_daily.high IS '最高价';
COMMENT ON COLUMN "option".opt_daily.low IS '最低价';
COMMENT ON COLUMN "option".opt_daily.close IS '收盘价';
COMMENT ON COLUMN "option".opt_daily.settle IS '结算价';
COMMENT ON COLUMN "option".opt_daily.vol IS '成交量(手)';
COMMENT ON COLUMN "option".opt_daily.amount IS '成交金额(万元)';
COMMENT ON COLUMN "option".opt_daily.oi IS '持仓量(手)';
COMMENT ON COLUMN "option".opt_daily.update_time IS '更新时间';
-- ============================================
-- 4. 创建索引
-- ============================================
-- 交易日期索引
CREATE INDEX idx_opt_daily_trade_date ON "option".opt_daily(trade_date);
-- 合约代码索引
CREATE INDEX idx_opt_daily_ts_code ON "option".opt_daily(ts_code);
-- 交易所索引
CREATE INDEX idx_opt_daily_exchange ON "option".opt_daily(exchange);
-- 复合索引（用于按合约和时间查询）
CREATE INDEX idx_opt_daily_ts_code_trade_date ON "option".opt_daily(ts_code, trade_date);
-- 更新时间索引
CREATE INDEX idx_opt_daily_update_time ON "option".opt_daily(update_time);