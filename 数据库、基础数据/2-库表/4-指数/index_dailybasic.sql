-- ============================================
-- Tushare Pro 大盘指数每日指标表
-- 对应 API: index_dailybasic
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建大盘指数每日指标表
-- ============================================
CREATE TABLE index.index_dailybasic (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段（复合主键）
    ts_code VARCHAR(20) NOT NULL,
    -- TS指数代码
    trade_date DATE NOT NULL,
    -- 交易日
    -- 市值数据
    total_mv NUMERIC(20, 2),
    -- 当日总市值（元）
    float_mv NUMERIC(20, 2),
    -- 当日流通市值（元）
    -- 股本数据
    total_share NUMERIC(20, 2),
    -- 当日总股本（股）
    float_share NUMERIC(20, 2),
    -- 当日流通股本（股）
    free_share NUMERIC(20, 2),
    -- 当日自由流通股本（股）
    -- 换手率
    turnover_rate NUMERIC(8, 4),
    -- 换手率
    turnover_rate_f NUMERIC(8, 4),
    -- 换手率(基于自由流通股本)
    -- 估值指标
    pe NUMERIC(10, 4),
    -- 市盈率
    pe_ttm NUMERIC(10, 4),
    -- 市盈率TTM
    pb NUMERIC(10, 4),
    -- 市净率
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
CREATE TABLE index.index_dailybasic_2015 PARTITION OF index.index_dailybasic FOR
VALUES
FROM ('2015-01-01') TO ('2016-01-01');
-- 2016年分区
CREATE TABLE index.index_dailybasic_2016 PARTITION OF index.index_dailybasic FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');
-- 2017年分区
CREATE TABLE index.index_dailybasic_2017 PARTITION OF index.index_dailybasic FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');
-- 2018年分区
CREATE TABLE index.index_dailybasic_2018 PARTITION OF index.index_dailybasic FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');
-- 2019年分区
CREATE TABLE index.index_dailybasic_2019 PARTITION OF index.index_dailybasic FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');
-- 2020年分区
CREATE TABLE index.index_dailybasic_2020 PARTITION OF index.index_dailybasic FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');
-- 2021年分区
CREATE TABLE index.index_dailybasic_2021 PARTITION OF index.index_dailybasic FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');
-- 2022年分区
CREATE TABLE index.index_dailybasic_2022 PARTITION OF index.index_dailybasic FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');
-- 2023年分区
CREATE TABLE index.index_dailybasic_2023 PARTITION OF index.index_dailybasic FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');
-- 2024年分区
CREATE TABLE index.index_dailybasic_2024 PARTITION OF index.index_dailybasic FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');
-- 2025年分区
CREATE TABLE index.index_dailybasic_2025 PARTITION OF index.index_dailybasic FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');
-- 2026年分区
CREATE TABLE index.index_dailybasic_2026 PARTITION OF index.index_dailybasic FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');
-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE index.index_dailybasic IS '大盘指数每日指标表 - 对应 Tushare Pro index_dailybasic 接口';
COMMENT ON COLUMN index.index_dailybasic.id IS '自增ID';
COMMENT ON COLUMN index.index_dailybasic.ts_code IS 'TS指数代码，关联 index.index_basic';
COMMENT ON COLUMN index.index_dailybasic.trade_date IS '交易日';
COMMENT ON COLUMN index.index_dailybasic.total_mv IS '当日总市值（元）';
COMMENT ON COLUMN index.index_dailybasic.float_mv IS '当日流通市值（元）';
COMMENT ON COLUMN index.index_dailybasic.total_share IS '当日总股本（股）';
COMMENT ON COLUMN index.index_dailybasic.float_share IS '当日流通股本（股）';
COMMENT ON COLUMN index.index_dailybasic.free_share IS '当日自由流通股本（股）';
COMMENT ON COLUMN index.index_dailybasic.turnover_rate IS '换手率';
COMMENT ON COLUMN index.index_dailybasic.turnover_rate_f IS '换手率(基于自由流通股本)';
COMMENT ON COLUMN index.index_dailybasic.pe IS '市盈率';
COMMENT ON COLUMN index.index_dailybasic.pe_ttm IS '市盈率TTM';
COMMENT ON COLUMN index.index_dailybasic.pb IS '市净率';
-- ============================================
-- 4. 索引设计
-- ============================================
-- 交易日期索引（用于时间范围查询）
CREATE INDEX idx_index_dailybasic_date ON index.index_dailybasic(trade_date DESC);
-- 指数代码索引（用于按指数查询）
CREATE INDEX idx_index_dailybasic_code ON index.index_dailybasic(ts_code);
-- ============================================
-- 5. 使用示例查询
-- ============================================
/*
 -- 查询指定指数的所有每日指标
 SELECT * 
 FROM index.index_dailybasic 
 WHERE ts_code = '000001.SH'
 ORDER BY trade_date DESC
 LIMIT 100;
 
 -- 查询指定指数在日期范围内的指标
 SELECT ts_code, trade_date, total_mv, float_mv, pe, pb, turnover_rate
 FROM index.index_dailybasic
 WHERE ts_code = '000001.SH'
 AND trade_date >= '2024-01-01'
 AND trade_date <= '2024-12-31'
 ORDER BY trade_date DESC;
 
 -- 查询多个指数的最新指标
 SELECT d.ts_code, b.name, d.trade_date, d.pe, d.pb, d.turnover_rate
 FROM index.index_dailybasic d
 JOIN index.index_basic b ON d.ts_code = b.ts_code
 WHERE d.trade_date = (
 SELECT MAX(trade_date) 
 FROM index.index_dailybasic 
 WHERE ts_code = d.ts_code
 )
 ORDER BY d.ts_code;
 
 -- 统计指定指数的指标数据量
 SELECT 
 ts_code,
 COUNT(*) as total_count,
 MIN(trade_date) as earliest_date,
 MAX(trade_date) as latest_date
 FROM index.index_dailybasic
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
 | total_mv | total_mv | NUMERIC(20,2) | 当日总市值（元） |
 | float_mv | float_mv | NUMERIC(20,2) | 当日流通市值（元） |
 | total_share | total_share | NUMERIC(20,2) | 当日总股本（股） |
 | float_share | float_share | NUMERIC(20,2) | 当日流通股本（股） |
 | free_share | free_share | NUMERIC(20,2) | 当日自由流通股本（股） |
 | turnover_rate | turnover_rate | NUMERIC(8,4) | 换手率 |
 | turnover_rate_f | turnover_rate_f | NUMERIC(8,4) | 换手率(基于自由流通股本) |
 | pe | pe | NUMERIC(10,4) | 市盈率 |
 | pe_ttm | pe_ttm | NUMERIC(10,4) | 市盈率TTM |
 | pb | pb | NUMERIC(10,4) | 市净率 |
 
 数据特点：
 - 时间序列数据，数据量较大
 - 使用分区表按年份分区，提高查询性能
 - 复合主键 (ts_code, trade_date) 确保唯一性
 - 外键关联到 index.index_basic 表
 - 数据追溯起点：2015年1月1日
 
 注意事项：
 - 单次调取最多 3000 条记录
 - 可以通过设置 start_date 和 end_date 日期范围补全历史数据
 - 需要至少 400 积分才可以调取
 - 目前只提供上证综指，深证成指，上证50，中证500，中小板指，创业板指的每日指标数据
 - 数据历史：从2004年1月开始提供，但本表数据追溯起点为2015年
 */
