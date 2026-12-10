-- ============================================
-- Tushare Pro 同花顺概念板块资金流向表
-- 对应 API: moneyflow_cnt_ths
-- 数据库: PostgreSQL
-- ============================================
CREATE TABLE stock.moneyflow_cnt_ths (
    id BIGSERIAL,
    trade_date DATE NOT NULL,
    -- 交易日期
    ts_code VARCHAR(20) NOT NULL,
    -- 板块代码
    name VARCHAR(200),
    -- 板块名称
    lead_stock VARCHAR(100),
    -- 领涨股票名称
    close_price NUMERIC(12, 4),
    -- 最新价
    pct_change NUMERIC(8, 4),
    -- 行业涨跌幅
    industry_index NUMERIC(12, 4),
    -- 板块指数
    company_num INTEGER,
    -- 公司数量
    pct_change_stock NUMERIC(8, 4),
    -- 领涨股涨跌幅
    net_buy_amount NUMERIC(20, 2),
    -- 流入资金(亿元)
    net_sell_amount NUMERIC(20, 2),
    -- 流出资金(亿元)
    net_amount NUMERIC(20, 2),
    -- 净额(亿元)
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (trade_date, ts_code)
) PARTITION BY RANGE (trade_date);
-- 创建分区（按年分区）
CREATE TABLE stock.moneyflow_cnt_ths_2015 PARTITION OF stock.moneyflow_cnt_ths FOR
VALUES
FROM ('2015-01-01') TO ('2016-01-01');
CREATE TABLE stock.moneyflow_cnt_ths_2016 PARTITION OF stock.moneyflow_cnt_ths FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');
CREATE TABLE stock.moneyflow_cnt_ths_2017 PARTITION OF stock.moneyflow_cnt_ths FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');
CREATE TABLE stock.moneyflow_cnt_ths_2018 PARTITION OF stock.moneyflow_cnt_ths FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');
CREATE TABLE stock.moneyflow_cnt_ths_2019 PARTITION OF stock.moneyflow_cnt_ths FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');
CREATE TABLE stock.moneyflow_cnt_ths_2020 PARTITION OF stock.moneyflow_cnt_ths FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');
CREATE TABLE stock.moneyflow_cnt_ths_2021 PARTITION OF stock.moneyflow_cnt_ths FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');
CREATE TABLE stock.moneyflow_cnt_ths_2022 PARTITION OF stock.moneyflow_cnt_ths FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');
CREATE TABLE stock.moneyflow_cnt_ths_2023 PARTITION OF stock.moneyflow_cnt_ths FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');
CREATE TABLE stock.moneyflow_cnt_ths_2024 PARTITION OF stock.moneyflow_cnt_ths FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');
CREATE TABLE stock.moneyflow_cnt_ths_2025 PARTITION OF stock.moneyflow_cnt_ths FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');
CREATE TABLE stock.moneyflow_cnt_ths_2026 PARTITION OF stock.moneyflow_cnt_ths FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');
COMMENT ON TABLE stock.moneyflow_cnt_ths IS '同花顺概念板块资金流向表 - 对应 Tushare Pro moneyflow_cnt_ths 接口（分区表）';
COMMENT ON COLUMN stock.moneyflow_cnt_ths.trade_date IS '交易日期';
COMMENT ON COLUMN stock.moneyflow_cnt_ths.ts_code IS '板块代码';
COMMENT ON COLUMN stock.moneyflow_cnt_ths.name IS '板块名称';
COMMENT ON COLUMN stock.moneyflow_cnt_ths.lead_stock IS '领涨股票名称';
COMMENT ON COLUMN stock.moneyflow_cnt_ths.close_price IS '最新价';
COMMENT ON COLUMN stock.moneyflow_cnt_ths.pct_change IS '行业涨跌幅';
COMMENT ON COLUMN stock.moneyflow_cnt_ths.industry_index IS '板块指数';
COMMENT ON COLUMN stock.moneyflow_cnt_ths.company_num IS '公司数量';
COMMENT ON COLUMN stock.moneyflow_cnt_ths.pct_change_stock IS '领涨股涨跌幅';
COMMENT ON COLUMN stock.moneyflow_cnt_ths.net_buy_amount IS '流入资金(亿元)';
COMMENT ON COLUMN stock.moneyflow_cnt_ths.net_sell_amount IS '流出资金(亿元)';
COMMENT ON COLUMN stock.moneyflow_cnt_ths.net_amount IS '净额(亿元)';
CREATE INDEX idx_moneyflow_cnt_ths_trade_date ON stock.moneyflow_cnt_ths(trade_date);
CREATE INDEX idx_moneyflow_cnt_ths_ts_code ON stock.moneyflow_cnt_ths(ts_code);

