-- ============================================
-- Tushare Pro A股日线行情表
-- 对应 API: daily
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建A股日线行情表（分区表）
-- ============================================
CREATE TABLE stock.stock_daily (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段（复合主键）
    ts_code VARCHAR(20) NOT NULL,
    -- TS股票代码
    trade_date DATE NOT NULL,
    -- 交易日期
    -- 行情数据
    open NUMERIC(12, 4),
    -- 开盘价
    high NUMERIC(12, 4),
    -- 最高价
    low NUMERIC(12, 4),
    -- 最低价
    close NUMERIC(12, 4),
    -- 收盘价
    pre_close NUMERIC(12, 4),
    -- 昨收价（除权价，前复权）
    change NUMERIC(12, 4),
    -- 涨跌额
    pct_chg NUMERIC(8, 4),
    -- 涨跌幅（%）
    vol NUMERIC(20, 2),
    -- 成交量（手）
    amount NUMERIC(20, 2),
    -- 成交额（千元）
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    PRIMARY KEY (ts_code, trade_date),
    FOREIGN KEY (ts_code) REFERENCES stock.stock_basic(ts_code)
) PARTITION BY RANGE (trade_date);
-- ============================================
-- 2. 创建分区（按年分区）
-- 数据追溯起点：2015年1月1日
-- ============================================
-- 2015年分区（数据追溯起点）
CREATE TABLE stock.stock_daily_2015 PARTITION OF stock.stock_daily FOR
VALUES
FROM ('2015-01-01') TO ('2016-01-01');
-- 2016年分区
CREATE TABLE stock.stock_daily_2016 PARTITION OF stock.stock_daily FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');
-- 2017年分区
CREATE TABLE stock.stock_daily_2017 PARTITION OF stock.stock_daily FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');
-- 2018年分区
CREATE TABLE stock.stock_daily_2018 PARTITION OF stock.stock_daily FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');
-- 2019年分区
CREATE TABLE stock.stock_daily_2019 PARTITION OF stock.stock_daily FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');
-- 2020年分区
CREATE TABLE stock.stock_daily_2020 PARTITION OF stock.stock_daily FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');
-- 2021年分区
CREATE TABLE stock.stock_daily_2021 PARTITION OF stock.stock_daily FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');
-- 2022年分区
CREATE TABLE stock.stock_daily_2022 PARTITION OF stock.stock_daily FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');
-- 2023年分区
CREATE TABLE stock.stock_daily_2023 PARTITION OF stock.stock_daily FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');
-- 2024年分区
CREATE TABLE stock.stock_daily_2024 PARTITION OF stock.stock_daily FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');
-- 2025年分区
CREATE TABLE stock.stock_daily_2025 PARTITION OF stock.stock_daily FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');
-- 2026年分区
CREATE TABLE stock.stock_daily_2026 PARTITION OF stock.stock_daily FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');
-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE stock.stock_daily IS 'A股日线行情表 - 对应 Tushare Pro daily 接口（分区表）';
COMMENT ON COLUMN stock.stock_daily.id IS '自增ID';
COMMENT ON COLUMN stock.stock_daily.ts_code IS 'TS股票代码，关联 stock.stock_basic';
COMMENT ON COLUMN stock.stock_daily.trade_date IS '交易日期';
COMMENT ON COLUMN stock.stock_daily.open IS '开盘价';
COMMENT ON COLUMN stock.stock_daily.high IS '最高价';
COMMENT ON COLUMN stock.stock_daily.low IS '最低价';
COMMENT ON COLUMN stock.stock_daily.close IS '收盘价';
COMMENT ON COLUMN stock.stock_daily.pre_close IS '昨收价（除权价，前复权）';
COMMENT ON COLUMN stock.stock_daily.change IS '涨跌额';
COMMENT ON COLUMN stock.stock_daily.pct_chg IS '涨跌幅（%）';
COMMENT ON COLUMN stock.stock_daily.vol IS '成交量（手）';
COMMENT ON COLUMN stock.stock_daily.amount IS '成交额（千元）';
-- ============================================
-- 4. 索引设计
-- ============================================
-- 注意：分区表的索引需要在每个分区上创建，或者使用全局索引
-- 股票代码索引（用于按股票查询）
CREATE INDEX idx_stock_daily_ts_code ON stock.stock_daily(ts_code);
-- 交易日期索引（用于按日期查询）
CREATE INDEX idx_stock_daily_trade_date ON stock.stock_daily(trade_date);
-- 复合索引（用于按股票和日期范围查询）
CREATE INDEX idx_stock_daily_ts_code_trade_date ON stock.stock_daily(ts_code, trade_date);
-- ============================================
-- 5. 使用示例查询
-- ============================================
/*
 -- 查询特定股票的日线行情
 SELECT trade_date, open, high, low, close, pct_chg, vol, amount
 FROM stock.stock_daily
 WHERE ts_code = '000001.SZ'
 ORDER BY trade_date DESC
 LIMIT 30;
 
 -- 查询特定日期的所有股票行情
 SELECT ts_code, close, pct_chg, vol, amount
 FROM stock.stock_daily
 WHERE trade_date = '2024-01-15'
 ORDER BY pct_chg DESC;
 
 -- 查询特定股票在日期范围内的行情
 SELECT trade_date, close, pct_chg, vol
 FROM stock.stock_daily
 WHERE ts_code = '000001.SZ'
 AND trade_date >= '2024-01-01'
 AND trade_date <= '2024-01-31'
 ORDER BY trade_date;
 */

