-- ============================================
-- Tushare Pro 期货日线行情表
-- 对应 API: fut_daily
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建期货日线行情表
-- ============================================
CREATE TABLE futures.fut_daily (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段（复合主键）
    ts_code VARCHAR(20) NOT NULL,
    -- TS合约代码
    trade_date DATE NOT NULL,
    -- 交易日期
    -- 价格数据
    pre_close NUMERIC(12, 4),
    -- 昨收盘价
    pre_settle NUMERIC(12, 4),
    -- 昨结算价
    open NUMERIC(12, 4),
    -- 开盘价
    high NUMERIC(12, 4),
    -- 最高价
    low NUMERIC(12, 4),
    -- 最低价
    close NUMERIC(12, 4),
    -- 收盘价
    settle NUMERIC(12, 4),
    -- 结算价
    -- 涨跌数据
    change1 NUMERIC(12, 4),
    -- 涨跌1 收盘价-昨结算价
    change2 NUMERIC(12, 4),
    -- 涨跌2 结算价-昨结算价
    -- 成交数据
    vol NUMERIC(20, 2),
    -- 成交量(手)
    amount NUMERIC(20, 2),
    -- 成交金额(万元)
    -- 持仓数据
    oi NUMERIC(20, 2),
    -- 持仓量(手)
    oi_chg NUMERIC(20, 2),
    -- 持仓量变化
    -- 其他数据
    delv_settle NUMERIC(12, 4),
    -- 交割结算价
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    PRIMARY KEY (ts_code, trade_date),
    FOREIGN KEY (ts_code) REFERENCES futures.fut_basic(ts_code)
) PARTITION BY RANGE (trade_date);
-- ============================================
-- 2. 创建分区（按年分区）
-- 数据追溯起点：2000年1月1日（期货数据历史较长）
-- ============================================
-- 2000-2010年分区（历史数据）
CREATE TABLE futures.fut_daily_2000_2010 PARTITION OF futures.fut_daily FOR
VALUES
FROM ('2000-01-01') TO ('2011-01-01');
-- 2011-2015年分区
CREATE TABLE futures.fut_daily_2011_2015 PARTITION OF futures.fut_daily FOR
VALUES
FROM ('2011-01-01') TO ('2016-01-01');
-- 2016年分区
CREATE TABLE futures.fut_daily_2016 PARTITION OF futures.fut_daily FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');
-- 2017年分区
CREATE TABLE futures.fut_daily_2017 PARTITION OF futures.fut_daily FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');
-- 2018年分区
CREATE TABLE futures.fut_daily_2018 PARTITION OF futures.fut_daily FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');
-- 2019年分区
CREATE TABLE futures.fut_daily_2019 PARTITION OF futures.fut_daily FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');
-- 2020年分区
CREATE TABLE futures.fut_daily_2020 PARTITION OF futures.fut_daily FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');
-- 2021年分区
CREATE TABLE futures.fut_daily_2021 PARTITION OF futures.fut_daily FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');
-- 2022年分区
CREATE TABLE futures.fut_daily_2022 PARTITION OF futures.fut_daily FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');
-- 2023年分区
CREATE TABLE futures.fut_daily_2023 PARTITION OF futures.fut_daily FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');
-- 2024年分区
CREATE TABLE futures.fut_daily_2024 PARTITION OF futures.fut_daily FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');
-- 2025年分区
CREATE TABLE futures.fut_daily_2025 PARTITION OF futures.fut_daily FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');
-- 2026年分区
CREATE TABLE futures.fut_daily_2026 PARTITION OF futures.fut_daily FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');
-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE futures.fut_daily IS '期货日线行情表 - 对应 Tushare Pro fut_daily 接口';
COMMENT ON COLUMN futures.fut_daily.id IS '自增ID';
COMMENT ON COLUMN futures.fut_daily.ts_code IS 'TS合约代码，关联 futures.fut_basic';
COMMENT ON COLUMN futures.fut_daily.trade_date IS '交易日期';
COMMENT ON COLUMN futures.fut_daily.pre_close IS '昨收盘价';
COMMENT ON COLUMN futures.fut_daily.pre_settle IS '昨结算价';
COMMENT ON COLUMN futures.fut_daily.open IS '开盘价';
COMMENT ON COLUMN futures.fut_daily.high IS '最高价';
COMMENT ON COLUMN futures.fut_daily.low IS '最低价';
COMMENT ON COLUMN futures.fut_daily.close IS '收盘价';
COMMENT ON COLUMN futures.fut_daily.settle IS '结算价';
COMMENT ON COLUMN futures.fut_daily.change1 IS '涨跌1 收盘价-昨结算价';
COMMENT ON COLUMN futures.fut_daily.change2 IS '涨跌2 结算价-昨结算价';
COMMENT ON COLUMN futures.fut_daily.vol IS '成交量(手)';
COMMENT ON COLUMN futures.fut_daily.amount IS '成交金额(万元)';
COMMENT ON COLUMN futures.fut_daily.oi IS '持仓量(手)';
COMMENT ON COLUMN futures.fut_daily.oi_chg IS '持仓量变化';
COMMENT ON COLUMN futures.fut_daily.delv_settle IS '交割结算价';
-- ============================================
-- 4. 索引设计
-- ============================================
-- 交易日期索引（用于时间范围查询）
CREATE INDEX idx_fut_daily_date ON futures.fut_daily(trade_date DESC);
-- 合约代码索引（用于按合约查询）
CREATE INDEX idx_fut_daily_code ON futures.fut_daily(ts_code);
-- 复合索引（合约代码+日期）
CREATE INDEX idx_fut_daily_code_date ON futures.fut_daily(ts_code, trade_date DESC);
-- ============================================
-- 5. 使用示例查询
-- ============================================
/*
 -- 查询指定合约的所有日线行情
 SELECT * 
 FROM futures.fut_daily 
 WHERE ts_code = 'CU1811.SHF'
 ORDER BY trade_date DESC
 LIMIT 100;
 
 -- 查询指定合约在日期范围内的行情
 SELECT ts_code, trade_date, open, high, low, close, settle, vol, amount, oi
 FROM futures.fut_daily
 WHERE ts_code = 'CU1811.SHF'
 AND trade_date >= '2018-01-01'
 AND trade_date <= '2018-11-13'
 ORDER BY trade_date DESC;
 
 -- 查询指定日期所有合约的行情
 SELECT ts_code, trade_date, open, high, low, close, settle, vol, amount
 FROM futures.fut_daily
 WHERE trade_date = '2018-11-13'
 ORDER BY ts_code;
 
 -- 查询指定交易所指定日期的所有合约行情
 SELECT d.ts_code, b.name, d.trade_date, d.close, d.settle, d.vol, d.oi
 FROM futures.fut_daily d
 JOIN futures.fut_basic b ON d.ts_code = b.ts_code
 WHERE b.exchange = 'DCE'
 AND d.trade_date = '2018-11-13'
 ORDER BY d.ts_code;
 
 -- 统计指定合约的行情数据量
 SELECT 
 ts_code,
 COUNT(*) as total_count,
 MIN(trade_date) as earliest_date,
 MAX(trade_date) as latest_date
 FROM futures.fut_daily
 WHERE ts_code = 'CU1811.SHF'
 GROUP BY ts_code;
 */
-- ============================================
-- 6. 数据字典说明
-- ============================================
/*
 字段映射表（Tushare API → PostgreSQL）：
 
 | Tushare 字段 | PostgreSQL 字段 | 类型 | 说明 |
 |-------------|----------------|------|------|
 | ts_code | ts_code | VARCHAR(20) | 主键，TS合约代码 |
 | trade_date | trade_date | DATE | 主键，交易日期（字符串转日期） |
 | pre_close | pre_close | NUMERIC(12,4) | 昨收盘价 |
 | pre_settle | pre_settle | NUMERIC(12,4) | 昨结算价 |
 | open | open | NUMERIC(12,4) | 开盘价 |
 | high | high | NUMERIC(12,4) | 最高价 |
 | low | low | NUMERIC(12,4) | 最低价 |
 | close | close | NUMERIC(12,4) | 收盘价 |
 | settle | settle | NUMERIC(12,4) | 结算价 |
 | change1 | change1 | NUMERIC(12,4) | 涨跌1 收盘价-昨结算价 |
 | change2 | change2 | NUMERIC(12,4) | 涨跌2 结算价-昨结算价 |
 | vol | vol | NUMERIC(20,2) | 成交量(手) |
 | amount | amount | NUMERIC(20,2) | 成交金额(万元) |
 | oi | oi | NUMERIC(20,2) | 持仓量(手) |
 | oi_chg | oi_chg | NUMERIC(20,2) | 持仓量变化 |
 | delv_settle | delv_settle | NUMERIC(12,4) | 交割结算价 |
 
 数据特点：
 - 时间序列数据，数据量较大
 - 使用分区表按年份分区，提高查询性能
 - 复合主键 (ts_code, trade_date) 确保唯一性
 - 外键关联到 futures.fut_basic 表
 - 期货数据历史较长，从2000年开始分区
 
 注意事项：
 - 单次最大2000条，总量不限制
 - 需要至少2000积分才可以调取
 - 可以通过 trade_date、ts_code、exchange、start_date、end_date 等参数筛选
 - 期货有结算价概念，与股票不同
 - 持仓量（oi）是期货特有的指标
 */