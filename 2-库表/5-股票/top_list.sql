-- ============================================
-- Tushare Pro 龙虎榜每日明细表
-- 对应 API: top_list
-- 数据库: PostgreSQL
-- ============================================
CREATE TABLE stock.top_list (
    id BIGSERIAL,
    trade_date DATE NOT NULL,
    -- 交易日期
    ts_code VARCHAR(20) NOT NULL,
    -- TS代码
    name VARCHAR(100),
    -- 名称
    close NUMERIC(12, 4),
    -- 收盘价
    pct_change NUMERIC(8, 4),
    -- 涨跌幅
    turnover_rate NUMERIC(8, 4),
    -- 换手率
    amount NUMERIC(20, 2),
    -- 总成交额
    l_sell NUMERIC(20, 2),
    -- 龙虎榜卖出额
    l_buy NUMERIC(20, 2),
    -- 龙虎榜买入额
    l_amount NUMERIC(20, 2),
    -- 龙虎榜成交额
    net_amount NUMERIC(20, 2),
    -- 龙虎榜净买入额
    net_rate NUMERIC(8, 4),
    -- 龙虎榜净买额占比
    amount_rate NUMERIC(8, 4),
    -- 龙虎榜成交额占比
    float_values NUMERIC(20, 2),
    -- 当日流通市值
    reason VARCHAR(500),
    -- 上榜理由
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (trade_date, ts_code),
    FOREIGN KEY (ts_code) REFERENCES stock.stock_basic(ts_code)
) PARTITION BY RANGE (trade_date);
-- 创建分区（按年分区）
CREATE TABLE stock.top_list_2005 PARTITION OF stock.top_list FOR
VALUES
FROM ('2005-01-01') TO ('2006-01-01');
CREATE TABLE stock.top_list_2006 PARTITION OF stock.top_list FOR
VALUES
FROM ('2006-01-01') TO ('2007-01-01');
CREATE TABLE stock.top_list_2007 PARTITION OF stock.top_list FOR
VALUES
FROM ('2007-01-01') TO ('2008-01-01');
CREATE TABLE stock.top_list_2008 PARTITION OF stock.top_list FOR
VALUES
FROM ('2008-01-01') TO ('2009-01-01');
CREATE TABLE stock.top_list_2009 PARTITION OF stock.top_list FOR
VALUES
FROM ('2009-01-01') TO ('2010-01-01');
CREATE TABLE stock.top_list_2010 PARTITION OF stock.top_list FOR
VALUES
FROM ('2010-01-01') TO ('2011-01-01');
CREATE TABLE stock.top_list_2011 PARTITION OF stock.top_list FOR
VALUES
FROM ('2011-01-01') TO ('2012-01-01');
CREATE TABLE stock.top_list_2012 PARTITION OF stock.top_list FOR
VALUES
FROM ('2012-01-01') TO ('2013-01-01');
CREATE TABLE stock.top_list_2013 PARTITION OF stock.top_list FOR
VALUES
FROM ('2013-01-01') TO ('2014-01-01');
CREATE TABLE stock.top_list_2014 PARTITION OF stock.top_list FOR
VALUES
FROM ('2014-01-01') TO ('2015-01-01');
CREATE TABLE stock.top_list_2015 PARTITION OF stock.top_list FOR
VALUES
FROM ('2015-01-01') TO ('2016-01-01');
CREATE TABLE stock.top_list_2016 PARTITION OF stock.top_list FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');
CREATE TABLE stock.top_list_2017 PARTITION OF stock.top_list FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');
CREATE TABLE stock.top_list_2018 PARTITION OF stock.top_list FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');
CREATE TABLE stock.top_list_2019 PARTITION OF stock.top_list FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');
CREATE TABLE stock.top_list_2020 PARTITION OF stock.top_list FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');
CREATE TABLE stock.top_list_2021 PARTITION OF stock.top_list FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');
CREATE TABLE stock.top_list_2022 PARTITION OF stock.top_list FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');
CREATE TABLE stock.top_list_2023 PARTITION OF stock.top_list FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');
CREATE TABLE stock.top_list_2024 PARTITION OF stock.top_list FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');
CREATE TABLE stock.top_list_2025 PARTITION OF stock.top_list FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');
CREATE TABLE stock.top_list_2026 PARTITION OF stock.top_list FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');
COMMENT ON TABLE stock.top_list IS '龙虎榜每日明细表 - 对应 Tushare Pro top_list 接口（分区表）';
COMMENT ON COLUMN stock.top_list.trade_date IS '交易日期';
COMMENT ON COLUMN stock.top_list.ts_code IS 'TS代码，关联 stock.stock_basic';
COMMENT ON COLUMN stock.top_list.name IS '名称';
COMMENT ON COLUMN stock.top_list.close IS '收盘价';
COMMENT ON COLUMN stock.top_list.pct_change IS '涨跌幅';
COMMENT ON COLUMN stock.top_list.turnover_rate IS '换手率';
COMMENT ON COLUMN stock.top_list.amount IS '总成交额';
COMMENT ON COLUMN stock.top_list.l_sell IS '龙虎榜卖出额';
COMMENT ON COLUMN stock.top_list.l_buy IS '龙虎榜买入额';
COMMENT ON COLUMN stock.top_list.l_amount IS '龙虎榜成交额';
COMMENT ON COLUMN stock.top_list.net_amount IS '龙虎榜净买入额';
COMMENT ON COLUMN stock.top_list.net_rate IS '龙虎榜净买额占比';
COMMENT ON COLUMN stock.top_list.amount_rate IS '龙虎榜成交额占比';
COMMENT ON COLUMN stock.top_list.float_values IS '当日流通市值';
COMMENT ON COLUMN stock.top_list.reason IS '上榜理由';
CREATE INDEX idx_top_list_trade_date ON stock.top_list(trade_date);
CREATE INDEX idx_top_list_ts_code ON stock.top_list(ts_code);