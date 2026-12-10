-- ============================================
-- Tushare Pro 申万行业日线行情表
-- 对应 API: sw_daily
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建申万行业日线行情表
-- ============================================
CREATE TABLE index.sw_daily (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段（复合主键）
    ts_code VARCHAR(20) NOT NULL,
    -- 指数代码（申万行业代码）
    trade_date DATE NOT NULL,
    -- 交易日期
    name VARCHAR(100),
    -- 指数名称
    -- 行情数据
    open NUMERIC(12, 4),
    -- 开盘点位
    low NUMERIC(12, 4),
    -- 最低点位
    high NUMERIC(12, 4),
    -- 最高点位
    close NUMERIC(12, 4),
    -- 收盘点位
    change NUMERIC(12, 4),
    -- 涨跌点位
    pct_change NUMERIC(8, 4),
    -- 涨跌幅
    vol NUMERIC(20, 2),
    -- 成交量（万股）
    amount NUMERIC(20, 2),
    -- 成交额（万元）
    -- 估值指标
    pe NUMERIC(10, 4),
    -- 市盈率
    pb NUMERIC(10, 4),
    -- 市净率
    -- 市值数据
    float_mv NUMERIC(20, 2),
    -- 流通市值（万元）
    total_mv NUMERIC(20, 2),
    -- 总市值（万元）
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    PRIMARY KEY (ts_code, trade_date)
) PARTITION BY RANGE (trade_date);
-- ============================================
-- 2. 创建分区（按年分区）
-- 数据追溯起点：2015年1月1日
-- ============================================
-- 2015年分区（数据追溯起点）
CREATE TABLE index.sw_daily_2015 PARTITION OF index.sw_daily FOR
VALUES
FROM ('2015-01-01') TO ('2016-01-01');
-- 2016年分区
CREATE TABLE index.sw_daily_2016 PARTITION OF index.sw_daily FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');
-- 2017年分区
CREATE TABLE index.sw_daily_2017 PARTITION OF index.sw_daily FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');
-- 2018年分区
CREATE TABLE index.sw_daily_2018 PARTITION OF index.sw_daily FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');
-- 2019年分区
CREATE TABLE index.sw_daily_2019 PARTITION OF index.sw_daily FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');
-- 2020年分区
CREATE TABLE index.sw_daily_2020 PARTITION OF index.sw_daily FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');
-- 2021年分区
CREATE TABLE index.sw_daily_2021 PARTITION OF index.sw_daily FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');
-- 2022年分区
CREATE TABLE index.sw_daily_2022 PARTITION OF index.sw_daily FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');
-- 2023年分区
CREATE TABLE index.sw_daily_2023 PARTITION OF index.sw_daily FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');
-- 2024年分区
CREATE TABLE index.sw_daily_2024 PARTITION OF index.sw_daily FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');
-- 2025年分区
CREATE TABLE index.sw_daily_2025 PARTITION OF index.sw_daily FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');
-- 2026年分区
CREATE TABLE index.sw_daily_2026 PARTITION OF index.sw_daily FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');
-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE index.sw_daily IS '申万行业日线行情表 - 对应 Tushare Pro sw_daily 接口';
COMMENT ON COLUMN index.sw_daily.id IS '自增ID';
COMMENT ON COLUMN index.sw_daily.ts_code IS '指数代码（申万行业代码）';
COMMENT ON COLUMN index.sw_daily.trade_date IS '交易日期';
COMMENT ON COLUMN index.sw_daily.name IS '指数名称';
COMMENT ON COLUMN index.sw_daily.open IS '开盘点位';
COMMENT ON COLUMN index.sw_daily.low IS '最低点位';
COMMENT ON COLUMN index.sw_daily.high IS '最高点位';
COMMENT ON COLUMN index.sw_daily.close IS '收盘点位';
COMMENT ON COLUMN index.sw_daily.change IS '涨跌点位';
COMMENT ON COLUMN index.sw_daily.pct_change IS '涨跌幅';
COMMENT ON COLUMN index.sw_daily.vol IS '成交量（万股）';
COMMENT ON COLUMN index.sw_daily.amount IS '成交额（万元）';
COMMENT ON COLUMN index.sw_daily.pe IS '市盈率';
COMMENT ON COLUMN index.sw_daily.pb IS '市净率';
COMMENT ON COLUMN index.sw_daily.float_mv IS '流通市值（万元）';
COMMENT ON COLUMN index.sw_daily.total_mv IS '总市值（万元）';
-- ============================================
-- 4. 索引设计
-- ============================================
-- 交易日期索引（用于时间范围查询）
CREATE INDEX idx_sw_daily_date ON index.sw_daily(trade_date DESC);
-- 指数代码索引（用于按指数查询）
CREATE INDEX idx_sw_daily_code ON index.sw_daily(ts_code);
-- ============================================
-- 5. 使用示例查询
-- ============================================
/*
 -- 查询指定申万行业指数的所有日线行情
 SELECT * 
 FROM index.sw_daily 
 WHERE ts_code = '801010.SI'
 ORDER BY trade_date DESC
 LIMIT 100;
 
 -- 查询指定日期所有申万行业指数的行情
 SELECT ts_code, name, open, close, vol, pe, pb
 FROM index.sw_daily
 WHERE trade_date = '2024-01-15'
 ORDER BY ts_code;
 
 -- 查询指定申万行业指数在日期范围内的行情
 SELECT ts_code, name, trade_date, open, close, high, low, vol, pe, pb
 FROM index.sw_daily
 WHERE ts_code = '801010.SI'
 AND trade_date >= '2024-01-01'
 AND trade_date <= '2024-12-31'
 ORDER BY trade_date DESC;
 
 -- 查询多个申万行业指数的最新行情
 SELECT d.ts_code, d.name, d.trade_date, d.close, d.pct_change, d.pe, d.pb
 FROM index.sw_daily d
 WHERE d.trade_date = (
 SELECT MAX(trade_date) 
 FROM index.sw_daily 
 WHERE ts_code = d.ts_code
 )
 ORDER BY d.ts_code;
 
 -- 统计指定申万行业指数的行情数据量
 SELECT 
 ts_code,
 name,
 COUNT(*) as total_count,
 MIN(trade_date) as earliest_date,
 MAX(trade_date) as latest_date
 FROM index.sw_daily
 WHERE ts_code = '801010.SI'
 GROUP BY ts_code, name;
 */
-- ============================================
-- 6. 数据字典说明
-- ============================================
/*
 字段映射表（Tushare API → PostgreSQL）：
 
 | Tushare 字段 | PostgreSQL 字段 | 类型 | 说明 |
 |-------------|----------------|------|------|
 | ts_code | ts_code | VARCHAR(20) | 主键，指数代码（申万行业代码） |
 | trade_date | trade_date | DATE | 主键，交易日期（字符串转日期） |
 | name | name | VARCHAR(100) | 指数名称 |
 | open | open | NUMERIC(12,4) | 开盘点位 |
 | low | low | NUMERIC(12,4) | 最低点位 |
 | high | high | NUMERIC(12,4) | 最高点位 |
 | close | close | NUMERIC(12,4) | 收盘点位 |
 | change | change | NUMERIC(12,4) | 涨跌点位 |
 | pct_change | pct_change | NUMERIC(8,4) | 涨跌幅 |
 | vol | vol | NUMERIC(20,2) | 成交量（万股） |
 | amount | amount | NUMERIC(20,2) | 成交额（万元） |
 | pe | pe | NUMERIC(10,4) | 市盈率 |
 | pb | pb | NUMERIC(10,4) | 市净率 |
 | float_mv | float_mv | NUMERIC(20,2) | 流通市值（万元） |
 | total_mv | total_mv | NUMERIC(20,2) | 总市值（万元） |
 
 数据特点：
 - 时间序列数据，数据量较大
 - 使用分区表按年份分区，提高查询性能
 - 复合主键 (ts_code, trade_date) 确保唯一性
 - 默认是申万2021版行情
 - 数据追溯起点：2015年1月1日
 
 注意事项：
 - 单次最大 4000 行数据
 - 可通过指数代码和日期参数循环提取
 - 5000 积分可调取
 - 可以通过 ts_code 参数指定行业代码
 - 可以通过 trade_date 参数获取指定日期的所有申万行业指数数据
 - 可以通过 start_date 和 end_date 参数指定日期范围
 */