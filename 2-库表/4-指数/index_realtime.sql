-- ============================================
-- Tushare Pro 交易所指数实时日线表
-- 对应 API: rt_idx_k
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建交易所指数实时日线表
-- ============================================
CREATE TABLE index.index_realtime (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    ts_code VARCHAR(20) NOT NULL,
    -- TS指数代码
    name VARCHAR(100),
    -- 指数名称
    trade_time TIMESTAMP NOT NULL,
    -- 交易时间
    -- 行情数据
    close NUMERIC(12, 4),
    -- 现价
    pre_close NUMERIC(12, 4),
    -- 昨收
    high NUMERIC(12, 4),
    -- 最高价
    open NUMERIC(12, 4),
    -- 开盘价
    low NUMERIC(12, 4),
    -- 最低价
    vol NUMERIC(20, 2),
    -- 成交量
    amount NUMERIC(20, 2),
    -- 成交金额（元）
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    PRIMARY KEY (ts_code, trade_time),
    FOREIGN KEY (ts_code) REFERENCES index.index_basic(ts_code)
) PARTITION BY RANGE (trade_time);

-- ============================================
-- 2. 创建分区（按月分区，实时数据通常只保留最近几个月）
-- ============================================
-- 2024年1月分区
CREATE TABLE index.index_realtime_202401 PARTITION OF index.index_realtime FOR
VALUES
FROM ('2024-01-01') TO ('2024-02-01');

-- 2024年2月分区
CREATE TABLE index.index_realtime_202402 PARTITION OF index.index_realtime FOR
VALUES
FROM ('2024-02-01') TO ('2024-03-01');

-- 2024年3月分区
CREATE TABLE index.index_realtime_202403 PARTITION OF index.index_realtime FOR
VALUES
FROM ('2024-03-01') TO ('2024-04-01');

-- 2024年4月分区
CREATE TABLE index.index_realtime_202404 PARTITION OF index.index_realtime FOR
VALUES
FROM ('2024-04-01') TO ('2024-05-01');

-- 2024年5月分区
CREATE TABLE index.index_realtime_202405 PARTITION OF index.index_realtime FOR
VALUES
FROM ('2024-05-01') TO ('2024-06-01');

-- 2024年6月分区
CREATE TABLE index.index_realtime_202406 PARTITION OF index.index_realtime FOR
VALUES
FROM ('2024-06-01') TO ('2024-07-01');

-- 2024年7月分区
CREATE TABLE index.index_realtime_202407 PARTITION OF index.index_realtime FOR
VALUES
FROM ('2024-07-01') TO ('2024-08-01');

-- 2024年8月分区
CREATE TABLE index.index_realtime_202408 PARTITION OF index.index_realtime FOR
VALUES
FROM ('2024-08-01') TO ('2024-09-01');

-- 2024年9月分区
CREATE TABLE index.index_realtime_202409 PARTITION OF index.index_realtime FOR
VALUES
FROM ('2024-09-01') TO ('2024-10-01');

-- 2024年10月分区
CREATE TABLE index.index_realtime_202410 PARTITION OF index.index_realtime FOR
VALUES
FROM ('2024-10-01') TO ('2024-11-01');

-- 2024年11月分区
CREATE TABLE index.index_realtime_202411 PARTITION OF index.index_realtime FOR
VALUES
FROM ('2024-11-01') TO ('2024-12-01');

-- 2024年12月分区
CREATE TABLE index.index_realtime_202412 PARTITION OF index.index_realtime FOR
VALUES
FROM ('2024-12-01') TO ('2025-01-01');

-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE index.index_realtime IS '交易所指数实时日线表 - 对应 Tushare Pro rt_idx_k 接口';
COMMENT ON COLUMN index.index_realtime.id IS '自增ID';
COMMENT ON COLUMN index.index_realtime.ts_code IS 'TS指数代码，关联 index.index_basic';
COMMENT ON COLUMN index.index_realtime.name IS '指数名称';
COMMENT ON COLUMN index.index_realtime.trade_time IS '交易时间';
COMMENT ON COLUMN index.index_realtime.close IS '现价';
COMMENT ON COLUMN index.index_realtime.pre_close IS '昨收';
COMMENT ON COLUMN index.index_realtime.high IS '最高价';
COMMENT ON COLUMN index.index_realtime.open IS '开盘价';
COMMENT ON COLUMN index.index_realtime.low IS '最低价';
COMMENT ON COLUMN index.index_realtime.vol IS '成交量';
COMMENT ON COLUMN index.index_realtime.amount IS '成交金额（元）';

-- ============================================
-- 4. 索引设计
-- ============================================
-- 交易时间索引（用于时间范围查询）
CREATE INDEX idx_index_realtime_time ON index.index_realtime(trade_time DESC);
-- 指数代码索引（用于按指数查询）
CREATE INDEX idx_index_realtime_code ON index.index_realtime(ts_code);

-- ============================================
-- 5. 使用示例查询
-- ============================================
/*
 -- 查询指定指数的最新实时行情
 SELECT * 
 FROM index.index_realtime 
 WHERE ts_code = '000001.SH'
 ORDER BY trade_time DESC
 LIMIT 100;
 
 -- 查询指定指数在时间范围内的实时行情
 SELECT ts_code, name, trade_time, close, vol, amount
 FROM index.index_realtime
 WHERE ts_code = '000001.SH'
 AND trade_time >= '2024-01-15 09:30:00'
 AND trade_time <= '2024-01-15 15:00:00'
 ORDER BY trade_time DESC;
 
 -- 查询多个指数的最新实时行情
 SELECT r.ts_code, b.name, r.trade_time, r.close, r.vol
 FROM index.index_realtime r
 JOIN index.index_basic b ON r.ts_code = b.ts_code
 WHERE r.trade_time = (
 SELECT MAX(trade_time) 
 FROM index.index_realtime 
 WHERE ts_code = r.ts_code
 )
 ORDER BY r.ts_code;
 */

-- ============================================
-- 6. 数据字典说明
-- ============================================
/*
 字段映射表（Tushare API → PostgreSQL）：
 
 | Tushare 字段 | PostgreSQL 字段 | 类型 | 说明 |
 |-------------|----------------|------|------|
 | ts_code | ts_code | VARCHAR(20) | 主键，TS指数代码 |
 | name | name | VARCHAR(100) | 指数名称 |
 | trade_time | trade_time | TIMESTAMP | 主键，交易时间（字符串转时间戳） |
 | close | close | NUMERIC(12,4) | 现价 |
 | pre_close | pre_close | NUMERIC(12,4) | 昨收 |
 | high | high | NUMERIC(12,4) | 最高价 |
 | open | open | NUMERIC(12,4) | 开盘价 |
 | low | low | NUMERIC(12,4) | 最低价 |
 | vol | vol | NUMERIC(20,2) | 成交量 |
 | amount | amount | NUMERIC(20,2) | 成交金额（元） |
 
 数据特点：
 - 实时数据，数据量较大
 - 使用分区表按月分区，提高查询性能
 - 复合主键 (ts_code, trade_time) 确保唯一性
 - 外键关联到 index.index_basic 表
 - 支持通配符方式批量获取（如 0*.SH、3*.SZ）
 
 注意事项：
 - 本接口是单独开权限的数据，需要单独申请权限
 - 支持按代码或代码通配符一次性提取全部交易所指数实时日k线行情
 - 实时数据建议定期清理历史数据，只保留最近几个月的数据
 */






