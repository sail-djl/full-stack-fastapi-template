-- ============================================
-- Tushare Pro 国际指数表
-- 对应 API: index_global
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建国际指数表
-- ============================================
CREATE TABLE index.index_global (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段（复合主键）
    ts_code VARCHAR(20) NOT NULL,
    -- TS指数代码（如 XIN9, HSI, DJI, SPX等）
    trade_date DATE NOT NULL,
    -- 交易日
    -- 行情数据
    open NUMERIC(12, 4),
    -- 开盘点位
    close NUMERIC(12, 4),
    -- 收盘点位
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
    swing NUMERIC(8, 4),
    -- 振幅
    vol NUMERIC(20, 2),
    -- 成交量（大部分无此项数据）
    amount NUMERIC(20, 2),
    -- 成交额（大部分无此项数据）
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
CREATE TABLE index.index_global_2015 PARTITION OF index.index_global FOR
VALUES
FROM ('2015-01-01') TO ('2016-01-01');

-- 2016年分区
CREATE TABLE index.index_global_2016 PARTITION OF index.index_global FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');

-- 2017年分区
CREATE TABLE index.index_global_2017 PARTITION OF index.index_global FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');

-- 2018年分区
CREATE TABLE index.index_global_2018 PARTITION OF index.index_global FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');

-- 2019年分区
CREATE TABLE index.index_global_2019 PARTITION OF index.index_global FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');

-- 2020年分区
CREATE TABLE index.index_global_2020 PARTITION OF index.index_global FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');

-- 2021年分区
CREATE TABLE index.index_global_2021 PARTITION OF index.index_global FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');

-- 2022年分区
CREATE TABLE index.index_global_2022 PARTITION OF index.index_global FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');

-- 2023年分区
CREATE TABLE index.index_global_2023 PARTITION OF index.index_global FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');

-- 2024年分区
CREATE TABLE index.index_global_2024 PARTITION OF index.index_global FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');

-- 2025年分区
CREATE TABLE index.index_global_2025 PARTITION OF index.index_global FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');

-- 2026年分区
CREATE TABLE index.index_global_2026 PARTITION OF index.index_global FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');

-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE index.index_global IS '国际指数表 - 对应 Tushare Pro index_global 接口';
COMMENT ON COLUMN index.index_global.id IS '自增ID';
COMMENT ON COLUMN index.index_global.ts_code IS 'TS指数代码（如 XIN9-富时中国A50, HSI-恒生指数, DJI-道琼斯, SPX-标普500等）';
COMMENT ON COLUMN index.index_global.trade_date IS '交易日';
COMMENT ON COLUMN index.index_global.open IS '开盘点位';
COMMENT ON COLUMN index.index_global.close IS '收盘点位';
COMMENT ON COLUMN index.index_global.high IS '最高点位';
COMMENT ON COLUMN index.index_global.low IS '最低点位';
COMMENT ON COLUMN index.index_global.pre_close IS '昨日收盘点';
COMMENT ON COLUMN index.index_global.change IS '涨跌点位';
COMMENT ON COLUMN index.index_global.pct_chg IS '涨跌幅';
COMMENT ON COLUMN index.index_global.swing IS '振幅';
COMMENT ON COLUMN index.index_global.vol IS '成交量（大部分无此项数据）';
COMMENT ON COLUMN index.index_global.amount IS '成交额（大部分无此项数据）';

-- ============================================
-- 4. 索引设计
-- ============================================
-- 交易日期索引（用于时间范围查询）
CREATE INDEX idx_index_global_date ON index.index_global(trade_date DESC);
-- 指数代码索引（用于按指数查询）
CREATE INDEX idx_index_global_code ON index.index_global(ts_code);

-- ============================================
-- 5. 使用示例查询
-- ============================================
/*
 -- 查询指定国际指数的所有日线行情
 SELECT * 
 FROM index.index_global 
 WHERE ts_code = 'XIN9'
 ORDER BY trade_date DESC
 LIMIT 100;
 
 -- 查询指定国际指数在日期范围内的行情
 SELECT ts_code, trade_date, open, close, high, low, pct_chg, swing
 FROM index.index_global
 WHERE ts_code = 'XIN9'
 AND trade_date >= '2024-01-01'
 AND trade_date <= '2024-12-31'
 ORDER BY trade_date DESC;
 
 -- 查询多个国际指数的最新行情
 SELECT g.ts_code, g.trade_date, g.close, g.pct_chg, g.swing
 FROM index.index_global g
 WHERE g.trade_date = (
 SELECT MAX(trade_date) 
 FROM index.index_global 
 WHERE ts_code = g.ts_code
 )
 ORDER BY g.ts_code;
 
 -- 查询指定日期的所有国际指数行情
 SELECT ts_code, trade_date, open, close, pct_chg
 FROM index.index_global
 WHERE trade_date = '2024-01-15'
 ORDER BY ts_code;
 
 -- 统计指定国际指数的行情数据量
 SELECT 
 ts_code,
 COUNT(*) as total_count,
 MIN(trade_date) as earliest_date,
 MAX(trade_date) as latest_date
 FROM index.index_global
 WHERE ts_code = 'XIN9'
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
 | open | open | NUMERIC(12,4) | 开盘点位 |
 | close | close | NUMERIC(12,4) | 收盘点位 |
 | high | high | NUMERIC(12,4) | 最高点位 |
 | low | low | NUMERIC(12,4) | 最低点位 |
 | pre_close | pre_close | NUMERIC(12,4) | 昨日收盘点 |
 | change | change | NUMERIC(12,4) | 涨跌点位 |
 | pct_chg | pct_chg | NUMERIC(8,4) | 涨跌幅 |
 | swing | swing | NUMERIC(8,4) | 振幅 |
 | vol | vol | NUMERIC(20,2) | 成交量（大部分无此项数据） |
 | amount | amount | NUMERIC(20,2) | 成交额（大部分无此项数据） |
 
 TS指数代码对照表：
 - XIN9: 富时中国A50指数 (富时A50)
 - HSI: 恒生指数
 - HKTECH: 恒生科技指数
 - HKAH: 恒生AH股H指数
 - DJI: 道琼斯工业指数
 - SPX: 标普500指数
 - IXIC: 纳斯达克指数
 - FTSE: 富时100指数
 - FCHI: 法国CAC40指数
 - GDAXI: 德国DAX指数
 - N225: 日经225指数
 - KS11: 韩国综合指数
 - AS51: 澳大利亚标普200指数
 - SENSEX: 印度孟买SENSEX指数
 - IBOVESPA: 巴西IBOVESPA指数
 - RTS: 俄罗斯RTS指数
 - TWII: 台湾加权指数
 - CKLSE: 马来西亚指数
 - SPTSX: 加拿大S&P/TSX指数
 - CSX5P: STOXX欧洲50指数
 - RUT: 罗素2000指数
 
 数据特点：
 - 时间序列数据，数据量较大
 - 使用分区表按年份分区，提高查询性能
 - 复合主键 (ts_code, trade_date) 确保唯一性
 - 数据追溯起点：2015年1月1日
 - 大部分指数无成交量和成交额数据
 
 注意事项：
 - 单次最大提取 4000 行情数据，可循环获取，总量不限制
 - 用户积 6000 积分可调取，积分越高频次越高
 - 可以通过 ts_code 参数指定指数代码
 - 可以通过 trade_date 参数获取指定日期的所有国际指数数据
 - 可以通过 start_date 和 end_date 参数指定日期范围
 - vol 和 amount 字段大部分指数无数据，查询时需要注意
 */






