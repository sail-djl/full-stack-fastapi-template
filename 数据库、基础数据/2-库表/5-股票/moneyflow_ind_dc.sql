-- ============================================
-- Tushare Pro 东财概念及行业板块资金流向表
-- 对应 API: moneyflow_ind_dc
-- 数据库: PostgreSQL
-- ============================================
CREATE TABLE stock.moneyflow_ind_dc (
    id BIGSERIAL,
    trade_date DATE NOT NULL,
    -- 交易日期
    content_type VARCHAR(20),
    -- 数据类型（行业、概念、地域）
    ts_code VARCHAR(20) NOT NULL,
    -- DC板块代码（行业、概念、地域）
    name VARCHAR(200),
    -- 板块名称
    pct_change NUMERIC(8, 4),
    -- 板块涨跌幅（%）
    close NUMERIC(12, 4),
    -- 板块最新指数
    net_amount NUMERIC(20, 2),
    -- 今日主力净流入 净额（元）
    net_amount_rate NUMERIC(8, 4),
    -- 今日主力净流入净占比%
    buy_elg_amount NUMERIC(20, 2),
    -- 今日超大单净流入 净额（元）
    buy_elg_amount_rate NUMERIC(8, 4),
    -- 今日超大单净流入 净占比%
    buy_lg_amount NUMERIC(20, 2),
    -- 今日大单净流入 净额（元）
    buy_lg_amount_rate NUMERIC(8, 4),
    -- 今日大单净流入 净占比%
    buy_md_amount NUMERIC(20, 2),
    -- 今日中单净流入 净额（元）
    buy_md_amount_rate NUMERIC(8, 4),
    -- 今日中单净流入 净占比%
    buy_sm_amount NUMERIC(20, 2),
    -- 今日小单净流入 净额（元）
    buy_sm_amount_rate NUMERIC(8, 4),
    -- 今日小单净流入 净占比%
    buy_sm_amount_stock VARCHAR(100),
    -- 今日主力净流入最大股
    rank INTEGER,
    -- 序号
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (trade_date, ts_code, content_type)
) PARTITION BY RANGE (trade_date);
-- 创建分区（按年分区）
CREATE TABLE stock.moneyflow_ind_dc_2015 PARTITION OF stock.moneyflow_ind_dc FOR
VALUES
FROM ('2015-01-01') TO ('2016-01-01');
CREATE TABLE stock.moneyflow_ind_dc_2016 PARTITION OF stock.moneyflow_ind_dc FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');
CREATE TABLE stock.moneyflow_ind_dc_2017 PARTITION OF stock.moneyflow_ind_dc FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');
CREATE TABLE stock.moneyflow_ind_dc_2018 PARTITION OF stock.moneyflow_ind_dc FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');
CREATE TABLE stock.moneyflow_ind_dc_2019 PARTITION OF stock.moneyflow_ind_dc FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');
CREATE TABLE stock.moneyflow_ind_dc_2020 PARTITION OF stock.moneyflow_ind_dc FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');
CREATE TABLE stock.moneyflow_ind_dc_2021 PARTITION OF stock.moneyflow_ind_dc FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');
CREATE TABLE stock.moneyflow_ind_dc_2022 PARTITION OF stock.moneyflow_ind_dc FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');
CREATE TABLE stock.moneyflow_ind_dc_2023 PARTITION OF stock.moneyflow_ind_dc FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');
CREATE TABLE stock.moneyflow_ind_dc_2024 PARTITION OF stock.moneyflow_ind_dc FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');
CREATE TABLE stock.moneyflow_ind_dc_2025 PARTITION OF stock.moneyflow_ind_dc FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');
CREATE TABLE stock.moneyflow_ind_dc_2026 PARTITION OF stock.moneyflow_ind_dc FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');
COMMENT ON TABLE stock.moneyflow_ind_dc IS '东财概念及行业板块资金流向表 - 对应 Tushare Pro moneyflow_ind_dc 接口（分区表）';
COMMENT ON COLUMN stock.moneyflow_ind_dc.trade_date IS '交易日期';
COMMENT ON COLUMN stock.moneyflow_ind_dc.content_type IS '数据类型（行业、概念、地域）';
COMMENT ON COLUMN stock.moneyflow_ind_dc.ts_code IS 'DC板块代码（行业、概念、地域）';
COMMENT ON COLUMN stock.moneyflow_ind_dc.name IS '板块名称';
COMMENT ON COLUMN stock.moneyflow_ind_dc.pct_change IS '板块涨跌幅（%）';
COMMENT ON COLUMN stock.moneyflow_ind_dc.close IS '板块最新指数';
COMMENT ON COLUMN stock.moneyflow_ind_dc.net_amount IS '今日主力净流入 净额（元）';
COMMENT ON COLUMN stock.moneyflow_ind_dc.net_amount_rate IS '今日主力净流入净占比%';
COMMENT ON COLUMN stock.moneyflow_ind_dc.buy_elg_amount IS '今日超大单净流入 净额（元）';
COMMENT ON COLUMN stock.moneyflow_ind_dc.buy_elg_amount_rate IS '今日超大单净流入 净占比%';
COMMENT ON COLUMN stock.moneyflow_ind_dc.buy_lg_amount IS '今日大单净流入 净额（元）';
COMMENT ON COLUMN stock.moneyflow_ind_dc.buy_lg_amount_rate IS '今日大单净流入 净占比%';
COMMENT ON COLUMN stock.moneyflow_ind_dc.buy_md_amount IS '今日中单净流入 净额（元）';
COMMENT ON COLUMN stock.moneyflow_ind_dc.buy_md_amount_rate IS '今日中单净流入 净占比%';
COMMENT ON COLUMN stock.moneyflow_ind_dc.buy_sm_amount IS '今日小单净流入 净额（元）';
COMMENT ON COLUMN stock.moneyflow_ind_dc.buy_sm_amount_rate IS '今日小单净流入 净占比%';
COMMENT ON COLUMN stock.moneyflow_ind_dc.buy_sm_amount_stock IS '今日主力净流入最大股';
COMMENT ON COLUMN stock.moneyflow_ind_dc.rank IS '序号';
CREATE INDEX idx_moneyflow_ind_dc_trade_date ON stock.moneyflow_ind_dc(trade_date);
CREATE INDEX idx_moneyflow_ind_dc_ts_code ON stock.moneyflow_ind_dc(ts_code);
CREATE INDEX idx_moneyflow_ind_dc_content_type ON stock.moneyflow_ind_dc(content_type);

