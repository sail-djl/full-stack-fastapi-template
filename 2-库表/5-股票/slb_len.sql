-- ============================================
-- Tushare Pro 转融资交易汇总表
-- 对应 API: slb_len
-- 数据库: PostgreSQL
-- ============================================
CREATE TABLE stock.slb_len (
    id BIGSERIAL,
    trade_date DATE PRIMARY KEY,
    -- 交易日期
    ob NUMERIC(20, 2),
    -- 期初余额(亿元)
    auc_amount NUMERIC(20, 2),
    -- 竞价成交金额(亿元)
    repo_amount NUMERIC(20, 2),
    -- 再借成交金额(亿元)
    repay_amount NUMERIC(20, 2),
    -- 偿还金额(亿元)
    cb NUMERIC(20, 2),
    -- 期末余额(亿元)
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) PARTITION BY RANGE (trade_date);
-- 创建分区（按年分区）
CREATE TABLE stock.slb_len_2015 PARTITION OF stock.slb_len FOR
VALUES
FROM ('2015-01-01') TO ('2016-01-01');
CREATE TABLE stock.slb_len_2016 PARTITION OF stock.slb_len FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');
CREATE TABLE stock.slb_len_2017 PARTITION OF stock.slb_len FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');
CREATE TABLE stock.slb_len_2018 PARTITION OF stock.slb_len FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');
CREATE TABLE stock.slb_len_2019 PARTITION OF stock.slb_len FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');
CREATE TABLE stock.slb_len_2020 PARTITION OF stock.slb_len FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');
CREATE TABLE stock.slb_len_2021 PARTITION OF stock.slb_len FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');
CREATE TABLE stock.slb_len_2022 PARTITION OF stock.slb_len FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');
CREATE TABLE stock.slb_len_2023 PARTITION OF stock.slb_len FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');
CREATE TABLE stock.slb_len_2024 PARTITION OF stock.slb_len FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');
CREATE TABLE stock.slb_len_2025 PARTITION OF stock.slb_len FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');
CREATE TABLE stock.slb_len_2026 PARTITION OF stock.slb_len FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');
COMMENT ON TABLE stock.slb_len IS '转融资交易汇总表 - 对应 Tushare Pro slb_len 接口（分区表）';
COMMENT ON COLUMN stock.slb_len.trade_date IS '交易日期';
COMMENT ON COLUMN stock.slb_len.ob IS '期初余额(亿元)';
COMMENT ON COLUMN stock.slb_len.auc_amount IS '竞价成交金额(亿元)';
COMMENT ON COLUMN stock.slb_len.repo_amount IS '再借成交金额(亿元)';
COMMENT ON COLUMN stock.slb_len.repay_amount IS '偿还金额(亿元)';
COMMENT ON COLUMN stock.slb_len.cb IS '期末余额(亿元)';
CREATE INDEX idx_slb_len_trade_date ON stock.slb_len(trade_date);

