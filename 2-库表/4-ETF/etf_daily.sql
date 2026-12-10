-- ============================================
-- Tushare Pro ETF日线行情表
-- 对应 API: fund_daily
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建ETF日线行情表
-- ============================================
CREATE TABLE etf.etf_daily (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段（复合主键）
    ts_code VARCHAR(20) NOT NULL,
    -- TS代码
    trade_date DATE NOT NULL,
    -- 交易日
    -- 行情数据
    open NUMERIC(12, 4),
    -- 开盘价(元)
    high NUMERIC(12, 4),
    -- 最高价(元)
    low NUMERIC(12, 4),
    -- 最低价(元)
    close NUMERIC(12, 4),
    -- 收盘价(元)
    pre_close NUMERIC(12, 4),
    -- 昨收盘价(元)
    change NUMERIC(12, 4),
    -- 涨跌额(元)
    pct_chg NUMERIC(8, 4),
    -- 涨跌幅(%)
    vol NUMERIC(20, 2),
    -- 成交量(手)
    amount NUMERIC(20, 2),
    -- 成交额(千元)
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    PRIMARY KEY (ts_code, trade_date),
    FOREIGN KEY (ts_code) REFERENCES etf.etf_basic(ts_code)
) PARTITION BY RANGE (trade_date);
-- ============================================
-- 2. 创建分区（按年分区）
-- 数据追溯起点：2015年1月1日（历史超过10年）
-- ============================================
-- 2015年分区（数据追溯起点）
CREATE TABLE etf.etf_daily_2015 PARTITION OF etf.etf_daily FOR
VALUES
FROM ('2015-01-01') TO ('2016-01-01');
-- 2016年分区
CREATE TABLE etf.etf_daily_2016 PARTITION OF etf.etf_daily FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');
-- 2017年分区
CREATE TABLE etf.etf_daily_2017 PARTITION OF etf.etf_daily FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');
-- 2018年分区
CREATE TABLE etf.etf_daily_2018 PARTITION OF etf.etf_daily FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');
-- 2019年分区
CREATE TABLE etf.etf_daily_2019 PARTITION OF etf.etf_daily FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');
-- 2020年分区
CREATE TABLE etf.etf_daily_2020 PARTITION OF etf.etf_daily FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');
-- 2021年分区
CREATE TABLE etf.etf_daily_2021 PARTITION OF etf.etf_daily FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');
-- 2022年分区
CREATE TABLE etf.etf_daily_2022 PARTITION OF etf.etf_daily FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');
-- 2023年分区
CREATE TABLE etf.etf_daily_2023 PARTITION OF etf.etf_daily FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');
-- 2024年分区
CREATE TABLE etf.etf_daily_2024 PARTITION OF etf.etf_daily FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');
-- 2025年分区
CREATE TABLE etf.etf_daily_2025 PARTITION OF etf.etf_daily FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');
-- 2026年分区
CREATE TABLE etf.etf_daily_2026 PARTITION OF etf.etf_daily FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');
-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE etf.etf_daily IS 'ETF日线行情表 - 对应 Tushare Pro fund_daily 接口';
COMMENT ON COLUMN etf.etf_daily.id IS '自增ID';
COMMENT ON COLUMN etf.etf_daily.ts_code IS 'TS代码，关联 etf.etf_basic';
COMMENT ON COLUMN etf.etf_daily.trade_date IS '交易日';
COMMENT ON COLUMN etf.etf_daily.open IS '开盘价(元)';
COMMENT ON COLUMN etf.etf_daily.high IS '最高价(元)';
COMMENT ON COLUMN etf.etf_daily.low IS '最低价(元)';
COMMENT ON COLUMN etf.etf_daily.close IS '收盘价(元)';
COMMENT ON COLUMN etf.etf_daily.pre_close IS '昨收盘价(元)';
COMMENT ON COLUMN etf.etf_daily.change IS '涨跌额(元)';
COMMENT ON COLUMN etf.etf_daily.pct_chg IS '涨跌幅(%)';
COMMENT ON COLUMN etf.etf_daily.vol IS '成交量(手)';
COMMENT ON COLUMN etf.etf_daily.amount IS '成交额(千元)';
-- ============================================
-- 4. 索引设计
-- ============================================
-- 交易日期索引（用于时间范围查询）
CREATE INDEX idx_etf_daily_date ON etf.etf_daily(trade_date DESC);
-- ETF代码索引（用于按ETF查询）
CREATE INDEX idx_etf_daily_code ON etf.etf_daily(ts_code);
-- ============================================
-- 5. 使用示例查询
-- ============================================
/*
 -- 查询指定ETF的所有日线行情
 SELECT * 
 FROM etf.etf_daily 
 WHERE ts_code = '510330.SH'
 ORDER BY trade_date DESC
 LIMIT 100;
 
 -- 查询指定ETF在日期范围内的行情
 SELECT ts_code, trade_date, open, high, low, close, vol, amount
 FROM etf.etf_daily
 WHERE ts_code = '510330.SH'
 AND trade_date >= '2025-01-01'
 AND trade_date <= '2025-06-18'
 ORDER BY trade_date DESC;
 
 -- 查询多个ETF的最新行情
 SELECT d.ts_code, b.extname, d.trade_date, d.close, d.pct_chg
 FROM etf.etf_daily d
 JOIN etf.etf_basic b ON d.ts_code = b.ts_code
 WHERE d.trade_date = (
 SELECT MAX(trade_date) 
 FROM etf.etf_daily 
 WHERE ts_code = d.ts_code
 )
 ORDER BY d.ts_code;
 
 -- 统计指定ETF的行情数据量
 SELECT 
 ts_code,
 COUNT(*) as total_count,
 MIN(trade_date) as earliest_date,
 MAX(trade_date) as latest_date
 FROM etf.etf_daily
 WHERE ts_code = '510330.SH'
 GROUP BY ts_code;
 */
-- ============================================
-- 6. 数据字典说明
-- ============================================
/*
 字段映射表（Tushare API → PostgreSQL）：
 
 | Tushare 字段 | PostgreSQL 字段 | 类型 | 说明 |
 |-------------|----------------|------|------|
 | ts_code | ts_code | VARCHAR(20) | 主键，TS代码 |
 | trade_date | trade_date | DATE | 主键，交易日（字符串转日期） |
 | open | open | NUMERIC(12,4) | 开盘价(元) |
 | high | high | NUMERIC(12,4) | 最高价(元) |
 | low | low | NUMERIC(12,4) | 最低价(元) |
 | close | close | NUMERIC(12,4) | 收盘价(元) |
 | pre_close | pre_close | NUMERIC(12,4) | 昨收盘价(元) |
 | change | change | NUMERIC(12,4) | 涨跌额(元) |
 | pct_chg | pct_chg | NUMERIC(8,4) | 涨跌幅(%) |
 | vol | vol | NUMERIC(20,2) | 成交量(手) |
 | amount | amount | NUMERIC(20,2) | 成交额(千元) |
 
 数据特点：
 - 时间序列数据，数据量较大
 - 使用分区表按年份分区，提高查询性能
 - 复合主键 (ts_code, trade_date) 确保唯一性
 - 外键关联到 etf.etf_basic 表
 - 数据追溯起点：2015年1月1日，历史超过10年
 
 注意事项：
 - 单次调取最多 2000 行记录
 - 可以通过设置 start_date 和 end_date 日期范围补全历史数据
 - 需要至少2000积分才能调用，5000积分频次更高
 - 数据为每日收盘后的成交数据
 */