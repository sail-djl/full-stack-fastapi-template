-- ============================================
-- Tushare Pro 融资融券交易汇总表
-- 对应 API: margin
-- 数据库: PostgreSQL
-- ============================================
CREATE TABLE stock.margin (
    id BIGSERIAL,
    trade_date DATE NOT NULL,
    -- 交易日期
    exchange_id VARCHAR(10) NOT NULL,
    -- 交易所代码（SSE上交所/SZSE深交所/BSE北交所）
    rzye NUMERIC(20, 2),
    -- 融资余额(元)
    rzmre NUMERIC(20, 2),
    -- 融资买入额(元)
    rzche NUMERIC(20, 2),
    -- 融资偿还额(元)
    rqye NUMERIC(20, 2),
    -- 融券余额(元)
    rqmcl NUMERIC(20, 2),
    -- 融券卖出量(股,份,手)
    rzrqye NUMERIC(20, 2),
    -- 融资融券余额(元)
    rqyl NUMERIC(20, 2),
    -- 融券余量(股,份,手)
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (trade_date, exchange_id)
) PARTITION BY RANGE (trade_date);
-- 创建分区（按年分区）
CREATE TABLE stock.margin_2015 PARTITION OF stock.margin FOR
VALUES
FROM ('2015-01-01') TO ('2016-01-01');
CREATE TABLE stock.margin_2016 PARTITION OF stock.margin FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');
CREATE TABLE stock.margin_2017 PARTITION OF stock.margin FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');
CREATE TABLE stock.margin_2018 PARTITION OF stock.margin FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');
CREATE TABLE stock.margin_2019 PARTITION OF stock.margin FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');
CREATE TABLE stock.margin_2020 PARTITION OF stock.margin FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');
CREATE TABLE stock.margin_2021 PARTITION OF stock.margin FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');
CREATE TABLE stock.margin_2022 PARTITION OF stock.margin FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');
CREATE TABLE stock.margin_2023 PARTITION OF stock.margin FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');
CREATE TABLE stock.margin_2024 PARTITION OF stock.margin FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');
CREATE TABLE stock.margin_2025 PARTITION OF stock.margin FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');
CREATE TABLE stock.margin_2026 PARTITION OF stock.margin FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');
COMMENT ON TABLE stock.margin IS '融资融券交易汇总表 - 对应 Tushare Pro margin 接口（分区表）';
COMMENT ON COLUMN stock.margin.trade_date IS '交易日期';
COMMENT ON COLUMN stock.margin.exchange_id IS '交易所代码：SSE-上交所/SZSE-深交所/BSE-北交所';
COMMENT ON COLUMN stock.margin.rzye IS '融资余额(元)';
COMMENT ON COLUMN stock.margin.rzmre IS '融资买入额(元)';
COMMENT ON COLUMN stock.margin.rzche IS '融资偿还额(元)';
COMMENT ON COLUMN stock.margin.rqye IS '融券余额(元)';
COMMENT ON COLUMN stock.margin.rqmcl IS '融券卖出量(股,份,手)';
COMMENT ON COLUMN stock.margin.rzrqye IS '融资融券余额(元)';
COMMENT ON COLUMN stock.margin.rqyl IS '融券余量(股,份,手)';
CREATE INDEX idx_margin_trade_date ON stock.margin(trade_date);
CREATE INDEX idx_margin_exchange_id ON stock.margin(exchange_id);

