-- ============================================
-- Tushare Pro 指数周线行情表
-- 对应 API: index_weekly
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建指数周线行情表
-- ============================================
CREATE TABLE index.index_weekly (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段（复合主键）
    ts_code VARCHAR(20) NOT NULL,
    -- TS指数代码
    trade_date DATE NOT NULL,
    -- 交易日（周线结束日期）
    -- 行情数据
    close NUMERIC(12, 4),
    -- 收盘点位
    open NUMERIC(12, 4),
    -- 开盘点位
    high NUMERIC(12, 4),
    -- 最高点位
    low NUMERIC(12, 4),
    -- 最低点位
    pre_close NUMERIC(12, 4),
    -- 昨日收盘点
    change NUMERIC(12, 4),
    -- 涨跌点位
    pct_chg NUMERIC(8, 4),
    -- 涨跌幅
    vol NUMERIC(20, 2),
    -- 成交量（手）
    amount NUMERIC(20, 2),
    -- 成交额（千元）
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    PRIMARY KEY (ts_code, trade_date),
    FOREIGN KEY (ts_code) REFERENCES index.index_basic(ts_code)
) PARTITION BY RANGE (trade_date);

-- ============================================
-- 2. 创建分区（按年分区）
-- 数据追溯起点：2015年1月1日
-- ============================================
-- 2015年分区（数据追溯起点）
CREATE TABLE index.index_weekly_2015 PARTITION OF index.index_weekly FOR
VALUES
FROM ('2015-01-01') TO ('2016-01-01');

-- 2016年分区
CREATE TABLE index.index_weekly_2016 PARTITION OF index.index_weekly FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');

-- 2017年分区
CREATE TABLE index.index_weekly_2017 PARTITION OF index.index_weekly FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');

-- 2018年分区
CREATE TABLE index.index_weekly_2018 PARTITION OF index.index_weekly FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');

-- 2019年分区
CREATE TABLE index.index_weekly_2019 PARTITION OF index.index_weekly FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');

-- 2020年分区
CREATE TABLE index.index_weekly_2020 PARTITION OF index.index_weekly FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');

-- 2021年分区
CREATE TABLE index.index_weekly_2021 PARTITION OF index.index_weekly FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');

-- 2022年分区
CREATE TABLE index.index_weekly_2022 PARTITION OF index.index_weekly FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');

-- 2023年分区
CREATE TABLE index.index_weekly_2023 PARTITION OF index.index_weekly FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');

-- 2024年分区
CREATE TABLE index.index_weekly_2024 PARTITION OF index.index_weekly FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');

-- 2025年分区
CREATE TABLE index.index_weekly_2025 PARTITION OF index.index_weekly FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');

-- 2026年分区
CREATE TABLE index.index_weekly_2026 PARTITION OF index.index_weekly FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');

-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE index.index_weekly IS '指数周线行情表 - 对应 Tushare Pro index_weekly 接口';
COMMENT ON COLUMN index.index_weekly.id IS '自增ID';
COMMENT ON COLUMN index.index_weekly.ts_code IS 'TS指数代码，关联 index.index_basic';
COMMENT ON COLUMN index.index_weekly.trade_date IS '交易日（周线结束日期）';
COMMENT ON COLUMN index.index_weekly.close IS '收盘点位';
COMMENT ON COLUMN index.index_weekly.open IS '开盘点位';
COMMENT ON COLUMN index.index_weekly.high IS '最高点位';
COMMENT ON COLUMN index.index_weekly.low IS '最低点位';
COMMENT ON COLUMN index.index_weekly.pre_close IS '昨日收盘点';
COMMENT ON COLUMN index.index_weekly.change IS '涨跌点位';
COMMENT ON COLUMN index.index_weekly.pct_chg IS '涨跌幅';
COMMENT ON COLUMN index.index_weekly.vol IS '成交量（手）';
COMMENT ON COLUMN index.index_weekly.amount IS '成交额（千元）';

-- ============================================
-- 4. 索引设计
-- ============================================
-- 交易日期索引（用于时间范围查询）
CREATE INDEX idx_index_weekly_date ON index.index_weekly(trade_date DESC);
-- 指数代码索引（用于按指数查询）
CREATE INDEX idx_index_weekly_code ON index.index_weekly(ts_code);

-- ============================================
-- 5. 使用示例查询
-- ============================================
/*
 -- 查询指定指数的所有周线行情
 SELECT * 
 FROM index.index_weekly 
 WHERE ts_code = '000001.SH'
 ORDER BY trade_date DESC
 LIMIT 100;
 
 -- 查询指定指数在日期范围内的周线行情
 SELECT ts_code, trade_date, close, open, high, low, vol, amount
 FROM index.index_weekly
 WHERE ts_code = '000001.SH'
 AND trade_date >= '2024-01-01'
 AND trade_date <= '2024-12-31'
 ORDER BY trade_date DESC;
 
 -- 查询多个指数的最新周线行情
 SELECT w.ts_code, b.name, w.trade_date, w.close, w.pct_chg
 FROM index.index_weekly w
 JOIN index.index_basic b ON w.ts_code = b.ts_code
 WHERE w.trade_date = (
 SELECT MAX(trade_date) 
 FROM index.index_weekly 
 WHERE ts_code = w.ts_code
 )
 ORDER BY w.ts_code;
 
 -- 统计指定指数的周线数据量
 SELECT 
 ts_code,
 COUNT(*) as total_count,
 MIN(trade_date) as earliest_date,
 MAX(trade_date) as latest_date
 FROM index.index_weekly
 WHERE ts_code = '000001.SH'
 GROUP BY ts_code;
 */

-- ============================================
-- 6. 数据字典说明
-- ============================================
/*
 字段映射表（Tushare API → PostgreSQL）：
 
 | Tushare 字段 | PostgreSQL 字段 | 类型 | 说明 |
 |-------------|----------------|------|------|
 | ts_code | ts_code | VARCHAR(20) | 主键，TS指数代码 |
 | trade_date | trade_date | DATE | 主键，交易日（字符串转日期） |
 | close | close | NUMERIC(12,4) | 收盘点位 |
 | open | open | NUMERIC(12,4) | 开盘点位 |
 | high | high | NUMERIC(12,4) | 最高点位 |
 | low | low | NUMERIC(12,4) | 最低点位 |
 | pre_close | pre_close | NUMERIC(12,4) | 昨日收盘点 |
 | change | change | NUMERIC(12,4) | 涨跌点位 |
 | pct_chg | pct_chg | NUMERIC(8,4) | 涨跌幅 |
 | vol | vol | NUMERIC(20,2) | 成交量（手） |
 | amount | amount | NUMERIC(20,2) | 成交额（千元） |
 
 数据特点：
 - 时间序列数据，数据量较大
 - 使用分区表按年份分区，提高查询性能
 - 复合主键 (ts_code, trade_date) 确保唯一性
 - 外键关联到 index.index_basic 表
 - 数据追溯起点：2015年1月1日
 
 注意事项：
 - 单次调取最多 1000 行记录
 - 可以通过设置 start_date 和 end_date 日期范围来分批获取历史数据
 - 总量不限制，可多次调用获取完整数据
 - 用户需要至少 600 积分才可以调取
 - 积分越多频次越高
 */






