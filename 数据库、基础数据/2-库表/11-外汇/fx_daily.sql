-- ============================================
-- Tushare Pro 外汇日线行情表
-- 对应 API: fx_daily
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建外汇日线行情表
-- ============================================
CREATE TABLE forex.fx_daily (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段（复合主键）
    ts_code VARCHAR(50) NOT NULL,
    -- 外汇代码
    trade_date DATE NOT NULL,
    -- 交易日期（GMT）
    -- 买入价格
    bid_open NUMERIC(12, 6),
    -- 买入开盘价
    bid_close NUMERIC(12, 6),
    -- 买入收盘价
    bid_high NUMERIC(12, 6),
    -- 买入最高价
    bid_low NUMERIC(12, 6),
    -- 买入最低价
    -- 卖出价格
    ask_open NUMERIC(12, 6),
    -- 卖出开盘价
    ask_close NUMERIC(12, 6),
    -- 卖出收盘价
    ask_high NUMERIC(12, 6),
    -- 卖出最高价
    ask_low NUMERIC(12, 6),
    -- 卖出最低价
    -- 其他数据
    tick_qty INTEGER,
    -- 报价笔数
    exchange VARCHAR(50),
    -- 交易商
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    PRIMARY KEY (ts_code, trade_date),
    FOREIGN KEY (ts_code) REFERENCES forex.fx_obasic(ts_code)
) PARTITION BY RANGE (trade_date);
-- ============================================
-- 2. 创建分区（按年分区）
-- 数据追溯起点：2000年1月1日
-- ============================================
-- 2000-2010年分区（历史数据）
CREATE TABLE forex.fx_daily_2000_2010 PARTITION OF forex.fx_daily FOR
VALUES
FROM ('2000-01-01') TO ('2011-01-01');
-- 2011-2015年分区
CREATE TABLE forex.fx_daily_2011_2015 PARTITION OF forex.fx_daily FOR
VALUES
FROM ('2011-01-01') TO ('2016-01-01');
-- 2016年分区
CREATE TABLE forex.fx_daily_2016 PARTITION OF forex.fx_daily FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');
-- 2017年分区
CREATE TABLE forex.fx_daily_2017 PARTITION OF forex.fx_daily FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');
-- 2018年分区
CREATE TABLE forex.fx_daily_2018 PARTITION OF forex.fx_daily FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');
-- 2019年分区
CREATE TABLE forex.fx_daily_2019 PARTITION OF forex.fx_daily FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');
-- 2020年分区
CREATE TABLE forex.fx_daily_2020 PARTITION OF forex.fx_daily FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');
-- 2021年分区
CREATE TABLE forex.fx_daily_2021 PARTITION OF forex.fx_daily FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');
-- 2022年分区
CREATE TABLE forex.fx_daily_2022 PARTITION OF forex.fx_daily FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');
-- 2023年分区
CREATE TABLE forex.fx_daily_2023 PARTITION OF forex.fx_daily FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');
-- 2024年分区
CREATE TABLE forex.fx_daily_2024 PARTITION OF forex.fx_daily FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');
-- 2025年分区
CREATE TABLE forex.fx_daily_2025 PARTITION OF forex.fx_daily FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');
-- 2026年分区
CREATE TABLE forex.fx_daily_2026 PARTITION OF forex.fx_daily FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');
-- 2027年分区
CREATE TABLE forex.fx_daily_2027 PARTITION OF forex.fx_daily FOR
VALUES
FROM ('2027-01-01') TO ('2028-01-01');
-- 2028年分区
CREATE TABLE forex.fx_daily_2028 PARTITION OF forex.fx_daily FOR
VALUES
FROM ('2028-01-01') TO ('2029-01-01');
-- 2029年分区
CREATE TABLE forex.fx_daily_2029 PARTITION OF forex.fx_daily FOR
VALUES
FROM ('2029-01-01') TO ('2030-01-01');
-- 2030年及以后分区（默认分区）
CREATE TABLE forex.fx_daily_default PARTITION OF forex.fx_daily FOR
VALUES
FROM ('2030-01-01') TO (MAXVALUE);
-- ============================================
-- 3. 添加表注释和字段注释
-- ============================================
COMMENT ON TABLE forex.fx_daily IS '外汇日线行情表';
COMMENT ON COLUMN forex.fx_daily.id IS '自增ID';
COMMENT ON COLUMN forex.fx_daily.ts_code IS '外汇代码';
COMMENT ON COLUMN forex.fx_daily.trade_date IS '交易日期（GMT）';
COMMENT ON COLUMN forex.fx_daily.bid_open IS '买入开盘价';
COMMENT ON COLUMN forex.fx_daily.bid_close IS '买入收盘价';
COMMENT ON COLUMN forex.fx_daily.bid_high IS '买入最高价';
COMMENT ON COLUMN forex.fx_daily.bid_low IS '买入最低价';
COMMENT ON COLUMN forex.fx_daily.ask_open IS '卖出开盘价';
COMMENT ON COLUMN forex.fx_daily.ask_close IS '卖出收盘价';
COMMENT ON COLUMN forex.fx_daily.ask_high IS '卖出最高价';
COMMENT ON COLUMN forex.fx_daily.ask_low IS '卖出最低价';
COMMENT ON COLUMN forex.fx_daily.tick_qty IS '报价笔数';
COMMENT ON COLUMN forex.fx_daily.exchange IS '交易商';
COMMENT ON COLUMN forex.fx_daily.update_time IS '更新时间';
-- ============================================
-- 4. 创建索引
-- ============================================
-- 交易日期索引
CREATE INDEX idx_fx_daily_trade_date ON forex.fx_daily(trade_date);
-- 外汇代码索引
CREATE INDEX idx_fx_daily_ts_code ON forex.fx_daily(ts_code);
-- 交易商索引
CREATE INDEX idx_fx_daily_exchange ON forex.fx_daily(exchange);
-- 复合索引（用于按外汇和时间查询）
CREATE INDEX idx_fx_daily_ts_code_trade_date ON forex.fx_daily(ts_code, trade_date);
-- 更新时间索引
CREATE INDEX idx_fx_daily_update_time ON forex.fx_daily(update_time);