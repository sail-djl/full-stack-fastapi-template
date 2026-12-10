-- ============================================
-- Tushare Pro 龙虎榜机构明细表
-- 对应 API: top_inst
-- 数据库: PostgreSQL
-- ============================================
CREATE TABLE stock.top_inst (
    id BIGSERIAL,
    trade_date DATE NOT NULL,
    -- 交易日期
    ts_code VARCHAR(20) NOT NULL,
    -- TS代码
    exalter VARCHAR(200) NOT NULL,
    -- 营业部名称
    side VARCHAR(1) NOT NULL,
    -- 买卖类型：0-买入金额最大的前5名，1-卖出金额最大的前5名
    buy NUMERIC(20, 2),
    -- 买入额（元）
    buy_rate NUMERIC(8, 4),
    -- 买入占总成交比例
    sell NUMERIC(20, 2),
    -- 卖出额（元）
    sell_rate NUMERIC(8, 4),
    -- 卖出占总成交比例
    net_buy NUMERIC(20, 2),
    -- 净成交额（元）
    reason VARCHAR(500),
    -- 上榜理由
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (trade_date, ts_code, exalter, side),
    FOREIGN KEY (ts_code) REFERENCES stock.stock_basic(ts_code)
) PARTITION BY RANGE (trade_date);
-- 创建分区（按年分区）
CREATE TABLE stock.top_inst_2015 PARTITION OF stock.top_inst FOR
VALUES
FROM ('2015-01-01') TO ('2016-01-01');
CREATE TABLE stock.top_inst_2016 PARTITION OF stock.top_inst FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');
CREATE TABLE stock.top_inst_2017 PARTITION OF stock.top_inst FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');
CREATE TABLE stock.top_inst_2018 PARTITION OF stock.top_inst FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');
CREATE TABLE stock.top_inst_2019 PARTITION OF stock.top_inst FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');
CREATE TABLE stock.top_inst_2020 PARTITION OF stock.top_inst FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');
CREATE TABLE stock.top_inst_2021 PARTITION OF stock.top_inst FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');
CREATE TABLE stock.top_inst_2022 PARTITION OF stock.top_inst FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');
CREATE TABLE stock.top_inst_2023 PARTITION OF stock.top_inst FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');
CREATE TABLE stock.top_inst_2024 PARTITION OF stock.top_inst FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');
CREATE TABLE stock.top_inst_2025 PARTITION OF stock.top_inst FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');
CREATE TABLE stock.top_inst_2026 PARTITION OF stock.top_inst FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');
COMMENT ON TABLE stock.top_inst IS '龙虎榜机构明细表 - 对应 Tushare Pro top_inst 接口（分区表）';
COMMENT ON COLUMN stock.top_inst.trade_date IS '交易日期';
COMMENT ON COLUMN stock.top_inst.ts_code IS 'TS代码，关联 stock.stock_basic';
COMMENT ON COLUMN stock.top_inst.exalter IS '营业部名称';
COMMENT ON COLUMN stock.top_inst.side IS '买卖类型：0-买入金额最大的前5名，1-卖出金额最大的前5名';
COMMENT ON COLUMN stock.top_inst.buy IS '买入额（元）';
COMMENT ON COLUMN stock.top_inst.buy_rate IS '买入占总成交比例';
COMMENT ON COLUMN stock.top_inst.sell IS '卖出额（元）';
COMMENT ON COLUMN stock.top_inst.sell_rate IS '卖出占总成交比例';
COMMENT ON COLUMN stock.top_inst.net_buy IS '净成交额（元）';
COMMENT ON COLUMN stock.top_inst.reason IS '上榜理由';
CREATE INDEX idx_top_inst_trade_date ON stock.top_inst(trade_date);
CREATE INDEX idx_top_inst_ts_code ON stock.top_inst(ts_code);
CREATE INDEX idx_top_inst_exalter ON stock.top_inst(exalter);

