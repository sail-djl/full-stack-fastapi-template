-- ============================================
-- Tushare Pro 期货周/月线行情表
-- 对应 API: fut_weekly_monthly
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建期货周/月线行情表
-- ============================================
CREATE TABLE futures.fut_weekly_monthly (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段（复合主键）
    ts_code VARCHAR(20) NOT NULL,
    -- TS合约代码
    trade_date DATE NOT NULL,
    -- 交易日期（每周五或者月末日期）
    freq VARCHAR(10) NOT NULL,
    -- 频率(week周,month月)
    -- 日期信息
    end_date DATE,
    -- 计算截至日期
    -- 价格数据
    open NUMERIC(12, 4),
    -- (周/月)开盘价
    high NUMERIC(12, 4),
    -- (周/月)最高价
    low NUMERIC(12, 4),
    -- (周/月)最低价
    close NUMERIC(12, 4),
    -- (周/月)收盘价
    pre_close NUMERIC(12, 4),
    -- 前一(周/月)收盘价
    settle NUMERIC(12, 4),
    -- (周/月)结算价
    pre_settle NUMERIC(12, 4),
    -- 前一(周/月)结算价
    -- 涨跌数据
    change1 NUMERIC(12, 4),
    -- (周/月)涨跌1 收盘价-昨结算价
    change2 NUMERIC(12, 4),
    -- (周/月)涨跌2 结算价-昨结算价
    -- 成交数据
    vol NUMERIC(20, 2),
    -- (周/月)成交量(手)
    amount NUMERIC(20, 2),
    -- (周/月)成交金额(万元)
    -- 持仓数据
    oi NUMERIC(20, 2),
    -- (周/月)持仓量(手)
    oi_chg NUMERIC(20, 2),
    -- (周/月)持仓量变化
    -- 其他信息
    exchange VARCHAR(10),
    -- 交易所
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    PRIMARY KEY (ts_code, trade_date, freq),
    FOREIGN KEY (ts_code) REFERENCES futures.fut_basic(ts_code)
) PARTITION BY RANGE (trade_date);
-- ============================================
-- 2. 创建分区（按年分区）
-- 数据追溯起点：2000年1月1日
-- ============================================
-- 2000-2010年分区（历史数据）
CREATE TABLE futures.fut_weekly_monthly_2000_2010 PARTITION OF futures.fut_weekly_monthly FOR
VALUES
FROM ('2000-01-01') TO ('2011-01-01');
-- 2011-2015年分区
CREATE TABLE futures.fut_weekly_monthly_2011_2015 PARTITION OF futures.fut_weekly_monthly FOR
VALUES
FROM ('2011-01-01') TO ('2016-01-01');
-- 2016年分区
CREATE TABLE futures.fut_weekly_monthly_2016 PARTITION OF futures.fut_weekly_monthly FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');
-- 2017年分区
CREATE TABLE futures.fut_weekly_monthly_2017 PARTITION OF futures.fut_weekly_monthly FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');
-- 2018年分区
CREATE TABLE futures.fut_weekly_monthly_2018 PARTITION OF futures.fut_weekly_monthly FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');
-- 2019年分区
CREATE TABLE futures.fut_weekly_monthly_2019 PARTITION OF futures.fut_weekly_monthly FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');
-- 2020年分区
CREATE TABLE futures.fut_weekly_monthly_2020 PARTITION OF futures.fut_weekly_monthly FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');
-- 2021年分区
CREATE TABLE futures.fut_weekly_monthly_2021 PARTITION OF futures.fut_weekly_monthly FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');
-- 2022年分区
CREATE TABLE futures.fut_weekly_monthly_2022 PARTITION OF futures.fut_weekly_monthly FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');
-- 2023年分区
CREATE TABLE futures.fut_weekly_monthly_2023 PARTITION OF futures.fut_weekly_monthly FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');
-- 2024年分区
CREATE TABLE futures.fut_weekly_monthly_2024 PARTITION OF futures.fut_weekly_monthly FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');
-- 2025年分区
CREATE TABLE futures.fut_weekly_monthly_2025 PARTITION OF futures.fut_weekly_monthly FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');
-- 2026年分区
CREATE TABLE futures.fut_weekly_monthly_2026 PARTITION OF futures.fut_weekly_monthly FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');
-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE futures.fut_weekly_monthly IS '期货周/月线行情表 - 对应 Tushare Pro fut_weekly_monthly 接口';
COMMENT ON COLUMN futures.fut_weekly_monthly.id IS '自增ID';
COMMENT ON COLUMN futures.fut_weekly_monthly.ts_code IS 'TS合约代码，关联 futures.fut_basic';
COMMENT ON COLUMN futures.fut_weekly_monthly.trade_date IS '交易日期（每周五或者月末日期）';
COMMENT ON COLUMN futures.fut_weekly_monthly.freq IS '频率(week周,month月)';
COMMENT ON COLUMN futures.fut_weekly_monthly.end_date IS '计算截至日期';
COMMENT ON COLUMN futures.fut_weekly_monthly.open IS '(周/月)开盘价';
COMMENT ON COLUMN futures.fut_weekly_monthly.high IS '(周/月)最高价';
COMMENT ON COLUMN futures.fut_weekly_monthly.low IS '(周/月)最低价';
COMMENT ON COLUMN futures.fut_weekly_monthly.close IS '(周/月)收盘价';
COMMENT ON COLUMN futures.fut_weekly_monthly.pre_close IS '前一(周/月)收盘价';
COMMENT ON COLUMN futures.fut_weekly_monthly.settle IS '(周/月)结算价';
COMMENT ON COLUMN futures.fut_weekly_monthly.pre_settle IS '前一(周/月)结算价';
COMMENT ON COLUMN futures.fut_weekly_monthly.change1 IS '(周/月)涨跌1 收盘价-昨结算价';
COMMENT ON COLUMN futures.fut_weekly_monthly.change2 IS '(周/月)涨跌2 结算价-昨结算价';
COMMENT ON COLUMN futures.fut_weekly_monthly.vol IS '(周/月)成交量(手)';
COMMENT ON COLUMN futures.fut_weekly_monthly.amount IS '(周/月)成交金额(万元)';
COMMENT ON COLUMN futures.fut_weekly_monthly.oi IS '(周/月)持仓量(手)';
COMMENT ON COLUMN futures.fut_weekly_monthly.oi_chg IS '(周/月)持仓量变化';
COMMENT ON COLUMN futures.fut_weekly_monthly.exchange IS '交易所';
-- ============================================
-- 4. 索引设计
-- ============================================
-- 交易日期索引（用于时间范围查询）
CREATE INDEX idx_fut_weekly_monthly_date ON futures.fut_weekly_monthly(trade_date DESC);
-- 合约代码索引（用于按合约查询）
CREATE INDEX idx_fut_weekly_monthly_code ON futures.fut_weekly_monthly(ts_code);
-- 频率索引（用于按频率筛选）
CREATE INDEX idx_fut_weekly_monthly_freq ON futures.fut_weekly_monthly(freq);
-- 复合索引（合约代码+日期+频率）
CREATE INDEX idx_fut_weekly_monthly_code_date_freq ON futures.fut_weekly_monthly(ts_code, trade_date DESC, freq);
-- ============================================
-- 5. 使用示例查询
-- ============================================
/*
 -- 查询指定合约的周线行情
 SELECT * 
 FROM futures.fut_weekly_monthly 
 WHERE ts_code = 'CU1811.SHF'
 AND freq = 'week'
 ORDER BY trade_date DESC
 LIMIT 100;
 
 -- 查询指定合约的月线行情
 SELECT * 
 FROM futures.fut_weekly_monthly 
 WHERE ts_code = 'CU1811.SHF'
 AND freq = 'month'
 ORDER BY trade_date DESC;
 
 -- 查询指定合约在日期范围内的周线行情
 SELECT ts_code, trade_date, end_date, open, high, low, close, settle, vol, amount, oi
 FROM futures.fut_weekly_monthly
 WHERE ts_code = 'CU1811.SHF'
 AND freq = 'week'
 AND trade_date >= '2018-01-01'
 AND trade_date <= '2018-11-13'
 ORDER BY trade_date DESC;
 
 -- 查询指定日期所有合约的周线行情
 SELECT ts_code, trade_date, end_date, close, settle, vol, oi
 FROM futures.fut_weekly_monthly
 WHERE trade_date = '2018-11-09'
 AND freq = 'week'
 ORDER BY ts_code;
 
 -- 查询指定合约的月线行情（最近12个月）
 SELECT ts_code, trade_date, end_date, open, high, low, close, settle, vol, amount, oi
 FROM futures.fut_weekly_monthly
 WHERE ts_code = 'CU1811.SHF'
 AND freq = 'month'
 ORDER BY trade_date DESC
 LIMIT 12;
 
 -- 统计指定合约的周/月线数据量
 SELECT 
 ts_code,
 freq,
 COUNT(*) as total_count,
 MIN(trade_date) as earliest_date,
 MAX(trade_date) as latest_date
 FROM futures.fut_weekly_monthly
 WHERE ts_code = 'CU1811.SHF'
 GROUP BY ts_code, freq;
 */
-- ============================================
-- 6. 数据字典说明
-- ============================================
/*
 字段映射表（Tushare API → PostgreSQL）：
 
 | Tushare 字段 | PostgreSQL 字段 | 类型 | 说明 |
 |-------------|----------------|------|------|
 | ts_code | ts_code | VARCHAR(20) | 主键，TS合约代码 |
 | trade_date | trade_date | DATE | 主键，交易日期（每周五或者月末日期，字符串转日期） |
 | freq | freq | VARCHAR(10) | 主键，频率(week周,month月) |
 | end_date | end_date | DATE | 计算截至日期（字符串转日期） |
 | open | open | NUMERIC(12,4) | (周/月)开盘价 |
 | high | high | NUMERIC(12,4) | (周/月)最高价 |
 | low | low | NUMERIC(12,4) | (周/月)最低价 |
 | close | close | NUMERIC(12,4) | (周/月)收盘价 |
 | pre_close | pre_close | NUMERIC(12,4) | 前一(周/月)收盘价 |
 | settle | settle | NUMERIC(12,4) | (周/月)结算价 |
 | pre_settle | pre_settle | NUMERIC(12,4) | 前一(周/月)结算价 |
 | vol | vol | NUMERIC(20,2) | (周/月)成交量(手) |
 | amount | amount | NUMERIC(20,2) | (周/月)成交金额(万元) |
 | oi | oi | NUMERIC(20,2) | (周/月)持仓量(手) |
 | oi_chg | oi_chg | NUMERIC(20,2) | (周/月)持仓量变化 |
 | change1 | change1 | NUMERIC(12,4) | (周/月)涨跌1 收盘价-昨结算价 |
 | change2 | change2 | NUMERIC(12,4) | (周/月)涨跌2 结算价-昨结算价 |
 | exchange | exchange | VARCHAR(10) | 交易所 |
 
 数据特点：
 - 时间序列数据，数据量较大
 - 使用分区表按年份分区，提高查询性能
 - 复合主键 (ts_code, trade_date, freq) 确保唯一性
 - 外键关联到 futures.fut_basic 表
 - 支持周线和月线两种频率
 
 频率说明：
 - week: 周线（每周五的数据）
 - month: 月线（每月末的数据）
 
 注意事项：
 - 单次最大6000条
 - 每日更新
 - 可以通过 ts_code、trade_date、start_date、end_date、freq、exchange 等参数筛选
 - trade_date 为每周五（周线）或月末日期（月线）
 - end_date 为计算截至日期
 */