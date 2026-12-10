-- ============================================
-- Tushare Pro 沪深港股通持股明细表
-- 对应 API: hk_hold
-- 数据库: PostgreSQL
-- ============================================
CREATE TABLE stock.hk_hold (
    id BIGSERIAL,
    code VARCHAR(20),
    -- 原始代码
    trade_date DATE NOT NULL,
    -- 交易日期
    ts_code VARCHAR(20) NOT NULL,
    -- TS代码
    name VARCHAR(100),
    -- 股票名称
    vol BIGINT,
    -- 持股数量（股）
    ratio NUMERIC(8, 4),
    -- 持股占比（%），占已发行股份百分比
    exchange VARCHAR(10),
    -- 类型：SH沪股通（北向）/SZ深股通（北向）/HK港股通（南向持股）
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (ts_code, trade_date, exchange),
    FOREIGN KEY (ts_code) REFERENCES stock.stock_basic(ts_code)
) PARTITION BY RANGE (trade_date);
-- 创建分区（按年分区）
CREATE TABLE stock.hk_hold_2015 PARTITION OF stock.hk_hold FOR
VALUES
FROM ('2015-01-01') TO ('2016-01-01');
CREATE TABLE stock.hk_hold_2016 PARTITION OF stock.hk_hold FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');
CREATE TABLE stock.hk_hold_2017 PARTITION OF stock.hk_hold FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');
CREATE TABLE stock.hk_hold_2018 PARTITION OF stock.hk_hold FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');
CREATE TABLE stock.hk_hold_2019 PARTITION OF stock.hk_hold FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');
CREATE TABLE stock.hk_hold_2020 PARTITION OF stock.hk_hold FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');
CREATE TABLE stock.hk_hold_2021 PARTITION OF stock.hk_hold FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');
CREATE TABLE stock.hk_hold_2022 PARTITION OF stock.hk_hold FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');
CREATE TABLE stock.hk_hold_2023 PARTITION OF stock.hk_hold FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');
CREATE TABLE stock.hk_hold_2024 PARTITION OF stock.hk_hold FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');
CREATE TABLE stock.hk_hold_2025 PARTITION OF stock.hk_hold FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');
CREATE TABLE stock.hk_hold_2026 PARTITION OF stock.hk_hold FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');
COMMENT ON TABLE stock.hk_hold IS '沪深港股通持股明细表 - 对应 Tushare Pro hk_hold 接口（分区表）';
COMMENT ON COLUMN stock.hk_hold.code IS '原始代码';
COMMENT ON COLUMN stock.hk_hold.trade_date IS '交易日期';
COMMENT ON COLUMN stock.hk_hold.ts_code IS 'TS代码，关联 stock.stock_basic';
COMMENT ON COLUMN stock.hk_hold.name IS '股票名称';
COMMENT ON COLUMN stock.hk_hold.vol IS '持股数量（股）';
COMMENT ON COLUMN stock.hk_hold.ratio IS '持股占比（%），占已发行股份百分比';
COMMENT ON COLUMN stock.hk_hold.exchange IS '类型：SH-沪股通（北向）/SZ-深股通（北向）/HK-港股通（南向持股）';
CREATE INDEX idx_hk_hold_ts_code ON stock.hk_hold(ts_code);
CREATE INDEX idx_hk_hold_trade_date ON stock.hk_hold(trade_date);
CREATE INDEX idx_hk_hold_exchange ON stock.hk_hold(exchange);

