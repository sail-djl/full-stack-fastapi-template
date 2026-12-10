-- ============================================
-- Tushare Pro 美股日线行情表
-- 对应 API: us_daily
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建美股日线行情表
-- ============================================
CREATE TABLE us_stock.us_daily (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段（复合主键）
    ts_code VARCHAR(20) NOT NULL,
    -- 股票代码
    trade_date DATE NOT NULL,
    -- 交易日期
    -- 价格数据
    close NUMERIC(12, 4),
    -- 收盘价
    open NUMERIC(12, 4),
    -- 开盘价
    high NUMERIC(12, 4),
    -- 最高价
    low NUMERIC(12, 4),
    -- 最低价
    pre_close NUMERIC(12, 4),
    -- 昨收价
    change NUMERIC(12, 4),
    -- 涨跌额
    pct_change NUMERIC(10, 4),
    -- 涨跌幅
    -- 成交数据
    vol NUMERIC(20, 2),
    -- 成交量
    amount NUMERIC(20, 2),
    -- 成交额
    vwap NUMERIC(12, 4),
    -- 平均价
    -- 估值指标
    turnover_ratio NUMERIC(10, 4),
    -- 换手率
    total_mv NUMERIC(20, 2),
    -- 总市值
    pe NUMERIC(12, 4),
    -- PE
    pb NUMERIC(12, 4),
    -- PB
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    PRIMARY KEY (ts_code, trade_date),
    FOREIGN KEY (ts_code) REFERENCES us_stock.us_basic(ts_code)
) PARTITION BY RANGE (trade_date);
-- ============================================
-- 2. 创建分区（按年分区）
-- 数据追溯起点：2000年1月1日
-- ============================================
-- 2000-2010年分区（历史数据）
CREATE TABLE us_stock.us_daily_2000_2010 PARTITION OF us_stock.us_daily FOR
VALUES
FROM ('2000-01-01') TO ('2011-01-01');
-- 2011-2015年分区
CREATE TABLE us_stock.us_daily_2011_2015 PARTITION OF us_stock.us_daily FOR
VALUES
FROM ('2011-01-01') TO ('2016-01-01');
-- 2016年分区
CREATE TABLE us_stock.us_daily_2016 PARTITION OF us_stock.us_daily FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');
-- 2017年分区
CREATE TABLE us_stock.us_daily_2017 PARTITION OF us_stock.us_daily FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');
-- 2018年分区
CREATE TABLE us_stock.us_daily_2018 PARTITION OF us_stock.us_daily FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');
-- 2019年分区
CREATE TABLE us_stock.us_daily_2019 PARTITION OF us_stock.us_daily FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');
-- 2020年分区
CREATE TABLE us_stock.us_daily_2020 PARTITION OF us_stock.us_daily FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');
-- 2021年分区
CREATE TABLE us_stock.us_daily_2021 PARTITION OF us_stock.us_daily FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');
-- 2022年分区
CREATE TABLE us_stock.us_daily_2022 PARTITION OF us_stock.us_daily FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');
-- 2023年分区
CREATE TABLE us_stock.us_daily_2023 PARTITION OF us_stock.us_daily FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');
-- 2024年分区
CREATE TABLE us_stock.us_daily_2024 PARTITION OF us_stock.us_daily FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');
-- 2025年分区
CREATE TABLE us_stock.us_daily_2025 PARTITION OF us_stock.us_daily FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');
-- 2026年分区
CREATE TABLE us_stock.us_daily_2026 PARTITION OF us_stock.us_daily FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');
-- 2027年分区
CREATE TABLE us_stock.us_daily_2027 PARTITION OF us_stock.us_daily FOR
VALUES
FROM ('2027-01-01') TO ('2028-01-01');
-- 2028年分区
CREATE TABLE us_stock.us_daily_2028 PARTITION OF us_stock.us_daily FOR
VALUES
FROM ('2028-01-01') TO ('2029-01-01');
-- 2029年分区
CREATE TABLE us_stock.us_daily_2029 PARTITION OF us_stock.us_daily FOR
VALUES
FROM ('2029-01-01') TO ('2030-01-01');
-- 2030年及以后分区（默认分区）
CREATE TABLE us_stock.us_daily_default PARTITION OF us_stock.us_daily FOR
VALUES
FROM ('2030-01-01') TO (MAXVALUE);
-- ============================================
-- 3. 添加表注释和字段注释
-- ============================================
COMMENT ON TABLE us_stock.us_daily IS '美股日线行情表';
COMMENT ON COLUMN us_stock.us_daily.id IS '自增ID';
COMMENT ON COLUMN us_stock.us_daily.ts_code IS '股票代码';
COMMENT ON COLUMN us_stock.us_daily.trade_date IS '交易日期';
COMMENT ON COLUMN us_stock.us_daily.close IS '收盘价';
COMMENT ON COLUMN us_stock.us_daily.open IS '开盘价';
COMMENT ON COLUMN us_stock.us_daily.high IS '最高价';
COMMENT ON COLUMN us_stock.us_daily.low IS '最低价';
COMMENT ON COLUMN us_stock.us_daily.pre_close IS '昨收价';
COMMENT ON COLUMN us_stock.us_daily.change IS '涨跌额';
COMMENT ON COLUMN us_stock.us_daily.pct_change IS '涨跌幅';
COMMENT ON COLUMN us_stock.us_daily.vol IS '成交量';
COMMENT ON COLUMN us_stock.us_daily.amount IS '成交额';
COMMENT ON COLUMN us_stock.us_daily.vwap IS '平均价';
COMMENT ON COLUMN us_stock.us_daily.turnover_ratio IS '换手率';
COMMENT ON COLUMN us_stock.us_daily.total_mv IS '总市值';
COMMENT ON COLUMN us_stock.us_daily.pe IS 'PE';
COMMENT ON COLUMN us_stock.us_daily.pb IS 'PB';
COMMENT ON COLUMN us_stock.us_daily.update_time IS '更新时间';
-- ============================================
-- 4. 创建索引
-- ============================================
-- 交易日期索引
CREATE INDEX idx_us_daily_trade_date ON us_stock.us_daily(trade_date);
-- 股票代码索引
CREATE INDEX idx_us_daily_ts_code ON us_stock.us_daily(ts_code);
-- 复合索引（用于按股票和时间查询）
CREATE INDEX idx_us_daily_ts_code_trade_date ON us_stock.us_daily(ts_code, trade_date);
-- 更新时间索引
CREATE INDEX idx_us_daily_update_time ON us_stock.us_daily(update_time);