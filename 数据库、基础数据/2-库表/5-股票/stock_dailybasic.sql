-- ============================================
-- Tushare Pro 股票每日指标表
-- 对应 API: daily_basic
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建股票每日指标表（分区表）
-- ============================================
CREATE TABLE stock.stock_dailybasic (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段（复合主键）
    ts_code VARCHAR(20) NOT NULL,
    -- TS股票代码
    trade_date DATE NOT NULL,
    -- 交易日期
    -- 价格信息
    close NUMERIC(12, 4),
    -- 当日收盘价
    -- 换手率
    turnover_rate NUMERIC(8, 4),
    -- 换手率（%）
    turnover_rate_f NUMERIC(8, 4),
    -- 换手率（自由流通股）
    -- 量价指标
    volume_ratio NUMERIC(8, 4),
    -- 量比
    -- 估值指标
    pe NUMERIC(12, 4),
    -- 市盈率（总市值/净利润，亏损的PE为空）
    pe_ttm NUMERIC(12, 4),
    -- 市盈率（TTM，亏损的PE为空）
    pb NUMERIC(12, 4),
    -- 市净率（总市值/净资产）
    ps NUMERIC(12, 4),
    -- 市销率
    ps_ttm NUMERIC(12, 4),
    -- 市销率（TTM）
    dv_ratio NUMERIC(8, 4),
    -- 股息率（%）
    dv_ttm NUMERIC(8, 4),
    -- 股息率（TTM）（%）
    -- 股本信息
    total_share NUMERIC(20, 2),
    -- 总股本（万股）
    float_share NUMERIC(20, 2),
    -- 流通股本（万股）
    free_share NUMERIC(20, 2),
    -- 自由流通股本（万）
    -- 市值信息
    total_mv NUMERIC(20, 2),
    -- 总市值（万元）
    circ_mv NUMERIC(20, 2),
    -- 流通市值（万元）
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    PRIMARY KEY (ts_code, trade_date),
    FOREIGN KEY (ts_code) REFERENCES stock.stock_basic(ts_code)
) PARTITION BY RANGE (trade_date);
-- ============================================
-- 2. 创建分区（按年分区）
-- ============================================
CREATE TABLE stock.stock_dailybasic_2015 PARTITION OF stock.stock_dailybasic FOR
VALUES
FROM ('2015-01-01') TO ('2016-01-01');
CREATE TABLE stock.stock_dailybasic_2016 PARTITION OF stock.stock_dailybasic FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');
CREATE TABLE stock.stock_dailybasic_2017 PARTITION OF stock.stock_dailybasic FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');
CREATE TABLE stock.stock_dailybasic_2018 PARTITION OF stock.stock_dailybasic FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');
CREATE TABLE stock.stock_dailybasic_2019 PARTITION OF stock.stock_dailybasic FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');
CREATE TABLE stock.stock_dailybasic_2020 PARTITION OF stock.stock_dailybasic FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');
CREATE TABLE stock.stock_dailybasic_2021 PARTITION OF stock.stock_dailybasic FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');
CREATE TABLE stock.stock_dailybasic_2022 PARTITION OF stock.stock_dailybasic FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');
CREATE TABLE stock.stock_dailybasic_2023 PARTITION OF stock.stock_dailybasic FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');
CREATE TABLE stock.stock_dailybasic_2024 PARTITION OF stock.stock_dailybasic FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');
CREATE TABLE stock.stock_dailybasic_2025 PARTITION OF stock.stock_dailybasic FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');
CREATE TABLE stock.stock_dailybasic_2026 PARTITION OF stock.stock_dailybasic FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');
-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE stock.stock_dailybasic IS '股票每日指标表 - 对应 Tushare Pro daily_basic 接口（分区表）';
COMMENT ON COLUMN stock.stock_dailybasic.ts_code IS 'TS股票代码，关联 stock.stock_basic';
COMMENT ON COLUMN stock.stock_dailybasic.trade_date IS '交易日期';
COMMENT ON COLUMN stock.stock_dailybasic.close IS '当日收盘价';
COMMENT ON COLUMN stock.stock_dailybasic.turnover_rate IS '换手率（%）';
COMMENT ON COLUMN stock.stock_dailybasic.turnover_rate_f IS '换手率（自由流通股）';
COMMENT ON COLUMN stock.stock_dailybasic.volume_ratio IS '量比';
COMMENT ON COLUMN stock.stock_dailybasic.pe IS '市盈率（总市值/净利润）';
COMMENT ON COLUMN stock.stock_dailybasic.pe_ttm IS '市盈率TTM';
COMMENT ON COLUMN stock.stock_dailybasic.pb IS '市净率（总市值/净资产）';
COMMENT ON COLUMN stock.stock_dailybasic.ps IS '市销率';
COMMENT ON COLUMN stock.stock_dailybasic.ps_ttm IS '市销率TTM';
COMMENT ON COLUMN stock.stock_dailybasic.dv_ratio IS '股息率（%）';
COMMENT ON COLUMN stock.stock_dailybasic.dv_ttm IS '股息率TTM（%）';
COMMENT ON COLUMN stock.stock_dailybasic.total_share IS '总股本（万股）';
COMMENT ON COLUMN stock.stock_dailybasic.float_share IS '流通股本（万股）';
COMMENT ON COLUMN stock.stock_dailybasic.free_share IS '自由流通股本（万）';
COMMENT ON COLUMN stock.stock_dailybasic.total_mv IS '总市值（万元）';
COMMENT ON COLUMN stock.stock_dailybasic.circ_mv IS '流通市值（万元）';
-- ============================================
-- 4. 索引设计
-- ============================================
CREATE INDEX idx_stock_dailybasic_ts_code ON stock.stock_dailybasic(ts_code);
CREATE INDEX idx_stock_dailybasic_trade_date ON stock.stock_dailybasic(trade_date);
CREATE INDEX idx_stock_dailybasic_ts_code_trade_date ON stock.stock_dailybasic(ts_code, trade_date);

