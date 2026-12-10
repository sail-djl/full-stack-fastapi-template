-- ============================================
-- Tushare Pro 可转债行情表
-- 对应 API: cb_daily
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建可转债行情表
-- ============================================
CREATE TABLE bond.cb_daily (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段（复合主键）
    ts_code VARCHAR(20) NOT NULL,
    -- 转债代码
    trade_date DATE NOT NULL,
    -- 交易日期
    -- 价格数据
    pre_close NUMERIC(12, 4),
    -- 昨收盘价(元)
    open NUMERIC(12, 4),
    -- 开盘价(元)
    high NUMERIC(12, 4),
    -- 最高价(元)
    low NUMERIC(12, 4),
    -- 最低价(元)
    close NUMERIC(12, 4),
    -- 收盘价(元)
    change NUMERIC(12, 4),
    -- 涨跌(元)
    pct_chg NUMERIC(10, 4),
    -- 涨跌幅(%)
    -- 成交数据
    vol NUMERIC(20, 2),
    -- 成交量(手)
    amount NUMERIC(20, 2),
    -- 成交金额(万元)
    -- 估值数据
    bond_value NUMERIC(12, 4),
    -- 纯债价值
    bond_over_rate NUMERIC(10, 4),
    -- 纯债溢价率(%)
    cb_value NUMERIC(12, 4),
    -- 转股价值
    cb_over_rate NUMERIC(10, 4),
    -- 转股溢价率(%)
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    PRIMARY KEY (ts_code, trade_date),
    FOREIGN KEY (ts_code) REFERENCES bond.cb_basic(ts_code)
) PARTITION BY RANGE (trade_date);
-- ============================================
-- 2. 创建分区（按年分区）
-- 数据追溯起点：2000年1月1日
-- ============================================
-- 2000-2010年分区（历史数据）
CREATE TABLE bond.cb_daily_2000_2010 PARTITION OF bond.cb_daily FOR
VALUES
FROM ('2000-01-01') TO ('2011-01-01');
-- 2011-2015年分区
CREATE TABLE bond.cb_daily_2011_2015 PARTITION OF bond.cb_daily FOR
VALUES
FROM ('2011-01-01') TO ('2016-01-01');
-- 2016年分区
CREATE TABLE bond.cb_daily_2016 PARTITION OF bond.cb_daily FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');
-- 2017年分区
CREATE TABLE bond.cb_daily_2017 PARTITION OF bond.cb_daily FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');
-- 2018年分区
CREATE TABLE bond.cb_daily_2018 PARTITION OF bond.cb_daily FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');
-- 2019年分区
CREATE TABLE bond.cb_daily_2019 PARTITION OF bond.cb_daily FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');
-- 2020年分区
CREATE TABLE bond.cb_daily_2020 PARTITION OF bond.cb_daily FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');
-- 2021年分区
CREATE TABLE bond.cb_daily_2021 PARTITION OF bond.cb_daily FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');
-- 2022年分区
CREATE TABLE bond.cb_daily_2022 PARTITION OF bond.cb_daily FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');
-- 2023年分区
CREATE TABLE bond.cb_daily_2023 PARTITION OF bond.cb_daily FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');
-- 2024年分区
CREATE TABLE bond.cb_daily_2024 PARTITION OF bond.cb_daily FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');
-- 2025年分区
CREATE TABLE bond.cb_daily_2025 PARTITION OF bond.cb_daily FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');
-- 2026年分区
CREATE TABLE bond.cb_daily_2026 PARTITION OF bond.cb_daily FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');
-- 2027年分区
CREATE TABLE bond.cb_daily_2027 PARTITION OF bond.cb_daily FOR
VALUES
FROM ('2027-01-01') TO ('2028-01-01');
-- 2028年分区
CREATE TABLE bond.cb_daily_2028 PARTITION OF bond.cb_daily FOR
VALUES
FROM ('2028-01-01') TO ('2029-01-01');
-- 2029年分区
CREATE TABLE bond.cb_daily_2029 PARTITION OF bond.cb_daily FOR
VALUES
FROM ('2029-01-01') TO ('2030-01-01');
-- 2030年及以后分区（默认分区）
CREATE TABLE bond.cb_daily_default PARTITION OF bond.cb_daily FOR
VALUES
FROM ('2030-01-01') TO (MAXVALUE);
-- ============================================
-- 3. 添加表注释和字段注释
-- ============================================
COMMENT ON TABLE bond.cb_daily IS '可转债行情表';
COMMENT ON COLUMN bond.cb_daily.id IS '自增ID';
COMMENT ON COLUMN bond.cb_daily.ts_code IS '转债代码';
COMMENT ON COLUMN bond.cb_daily.trade_date IS '交易日期';
COMMENT ON COLUMN bond.cb_daily.pre_close IS '昨收盘价(元)';
COMMENT ON COLUMN bond.cb_daily.open IS '开盘价(元)';
COMMENT ON COLUMN bond.cb_daily.high IS '最高价(元)';
COMMENT ON COLUMN bond.cb_daily.low IS '最低价(元)';
COMMENT ON COLUMN bond.cb_daily.close IS '收盘价(元)';
COMMENT ON COLUMN bond.cb_daily.change IS '涨跌(元)';
COMMENT ON COLUMN bond.cb_daily.pct_chg IS '涨跌幅(%)';
COMMENT ON COLUMN bond.cb_daily.vol IS '成交量(手)';
COMMENT ON COLUMN bond.cb_daily.amount IS '成交金额(万元)';
COMMENT ON COLUMN bond.cb_daily.bond_value IS '纯债价值';
COMMENT ON COLUMN bond.cb_daily.bond_over_rate IS '纯债溢价率(%)';
COMMENT ON COLUMN bond.cb_daily.cb_value IS '转股价值';
COMMENT ON COLUMN bond.cb_daily.cb_over_rate IS '转股溢价率(%)';
COMMENT ON COLUMN bond.cb_daily.update_time IS '更新时间';
-- ============================================
-- 4. 创建索引
-- ============================================
-- 交易日期索引
CREATE INDEX idx_cb_daily_trade_date ON bond.cb_daily(trade_date);
-- 转债代码索引
CREATE INDEX idx_cb_daily_ts_code ON bond.cb_daily(ts_code);
-- 复合索引（用于按转债和时间查询）
CREATE INDEX idx_cb_daily_ts_code_trade_date ON bond.cb_daily(ts_code, trade_date);
-- 更新时间索引
CREATE INDEX idx_cb_daily_update_time ON bond.cb_daily(update_time);