-- ============================================
-- Tushare Pro 最强板块统计表
-- 对应 API: limit_cpt_list
-- 数据库: PostgreSQL
-- ============================================
CREATE TABLE stock.limit_cpt_list (
    id BIGSERIAL,
    ts_code VARCHAR(20) NOT NULL,
    -- 板块代码
    name VARCHAR(200),
    -- 板块名称
    trade_date DATE NOT NULL,
    -- 交易日期
    days INTEGER,
    -- 上榜天数
    up_stat VARCHAR(50),
    -- 连板高度
    cons_nums INTEGER,
    -- 连板家数
    up_nums VARCHAR(50),
    -- 涨停家数
    pct_chg NUMERIC(8, 4),
    -- 涨跌幅%
    rank VARCHAR(20),
    -- 板块热点排名
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (ts_code, trade_date)
) PARTITION BY RANGE (trade_date);
-- 创建分区（按年分区）
CREATE TABLE stock.limit_cpt_list_2015 PARTITION OF stock.limit_cpt_list FOR
VALUES
FROM ('2015-01-01') TO ('2016-01-01');
CREATE TABLE stock.limit_cpt_list_2016 PARTITION OF stock.limit_cpt_list FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');
CREATE TABLE stock.limit_cpt_list_2017 PARTITION OF stock.limit_cpt_list FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');
CREATE TABLE stock.limit_cpt_list_2018 PARTITION OF stock.limit_cpt_list FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');
CREATE TABLE stock.limit_cpt_list_2019 PARTITION OF stock.limit_cpt_list FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');
CREATE TABLE stock.limit_cpt_list_2020 PARTITION OF stock.limit_cpt_list FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');
CREATE TABLE stock.limit_cpt_list_2021 PARTITION OF stock.limit_cpt_list FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');
CREATE TABLE stock.limit_cpt_list_2022 PARTITION OF stock.limit_cpt_list FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');
CREATE TABLE stock.limit_cpt_list_2023 PARTITION OF stock.limit_cpt_list FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');
CREATE TABLE stock.limit_cpt_list_2024 PARTITION OF stock.limit_cpt_list FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');
CREATE TABLE stock.limit_cpt_list_2025 PARTITION OF stock.limit_cpt_list FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');
CREATE TABLE stock.limit_cpt_list_2026 PARTITION OF stock.limit_cpt_list FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');
COMMENT ON TABLE stock.limit_cpt_list IS '最强板块统计表 - 对应 Tushare Pro limit_cpt_list 接口（分区表）';
COMMENT ON COLUMN stock.limit_cpt_list.ts_code IS '板块代码';
COMMENT ON COLUMN stock.limit_cpt_list.name IS '板块名称';
COMMENT ON COLUMN stock.limit_cpt_list.trade_date IS '交易日期';
COMMENT ON COLUMN stock.limit_cpt_list.days IS '上榜天数';
COMMENT ON COLUMN stock.limit_cpt_list.up_stat IS '连板高度';
COMMENT ON COLUMN stock.limit_cpt_list.cons_nums IS '连板家数';
COMMENT ON COLUMN stock.limit_cpt_list.up_nums IS '涨停家数';
COMMENT ON COLUMN stock.limit_cpt_list.pct_chg IS '涨跌幅%';
COMMENT ON COLUMN stock.limit_cpt_list.rank IS '板块热点排名';
CREATE INDEX idx_limit_cpt_list_trade_date ON stock.limit_cpt_list(trade_date);
CREATE INDEX idx_limit_cpt_list_ts_code ON stock.limit_cpt_list(ts_code);
CREATE INDEX idx_limit_cpt_list_rank ON stock.limit_cpt_list(rank);

