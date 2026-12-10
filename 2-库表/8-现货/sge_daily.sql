-- ============================================
-- Tushare Pro 上海黄金现货日行情表
-- 对应 API: sge_daily
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建上海黄金现货日行情表
-- ============================================
CREATE TABLE spot.sge_daily (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段（复合主键）
    ts_code VARCHAR(20) NOT NULL,
    -- 现货合约代码
    trade_date DATE NOT NULL,
    -- 交易日
    -- 价格数据
    close NUMERIC(12, 4),
    -- 收盘点(元/克)
    open NUMERIC(12, 4),
    -- 开盘点(元/克)
    high NUMERIC(12, 4),
    -- 最高点(元/克)
    low NUMERIC(12, 4),
    -- 最低点(元/克)
    price_avg NUMERIC(12, 4),
    -- 加权平均价(元/克)
    -- 涨跌数据
    change NUMERIC(12, 4),
    -- 涨跌点位(元/克)
    pct_change NUMERIC(10, 4),
    -- 涨跌幅
    -- 成交数据
    vol NUMERIC(20, 2),
    -- 成交量(千克)
    amount NUMERIC(20, 2),
    -- 成交金额(元)
    -- 持仓数据
    oi NUMERIC(20, 2),
    -- 市场持仓
    settle_vol NUMERIC(20, 2),
    -- 交收量
    settle_dire VARCHAR(50),
    -- 持仓方向
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    PRIMARY KEY (ts_code, trade_date),
    FOREIGN KEY (ts_code) REFERENCES spot.sge_basic(ts_code)
) PARTITION BY RANGE (trade_date);
-- ============================================
-- 2. 创建分区（按年分区）
-- 数据追溯起点：2000年1月1日（现货数据历史较长）
-- ============================================
-- 2000-2010年分区（历史数据）
CREATE TABLE spot.sge_daily_2000_2010 PARTITION OF spot.sge_daily FOR
VALUES
FROM ('2000-01-01') TO ('2011-01-01');
-- 2011-2015年分区
CREATE TABLE spot.sge_daily_2011_2015 PARTITION OF spot.sge_daily FOR
VALUES
FROM ('2011-01-01') TO ('2016-01-01');
-- 2016年分区
CREATE TABLE spot.sge_daily_2016 PARTITION OF spot.sge_daily FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');
-- 2017年分区
CREATE TABLE spot.sge_daily_2017 PARTITION OF spot.sge_daily FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');
-- 2018年分区
CREATE TABLE spot.sge_daily_2018 PARTITION OF spot.sge_daily FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');
-- 2019年分区
CREATE TABLE spot.sge_daily_2019 PARTITION OF spot.sge_daily FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');
-- 2020年分区
CREATE TABLE spot.sge_daily_2020 PARTITION OF spot.sge_daily FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');
-- 2021年分区
CREATE TABLE spot.sge_daily_2021 PARTITION OF spot.sge_daily FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');
-- 2022年分区
CREATE TABLE spot.sge_daily_2022 PARTITION OF spot.sge_daily FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');
-- 2023年分区
CREATE TABLE spot.sge_daily_2023 PARTITION OF spot.sge_daily FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');
-- 2024年分区
CREATE TABLE spot.sge_daily_2024 PARTITION OF spot.sge_daily FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');
-- 2025年分区
CREATE TABLE spot.sge_daily_2025 PARTITION OF spot.sge_daily FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');
-- 2026年分区
CREATE TABLE spot.sge_daily_2026 PARTITION OF spot.sge_daily FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');
-- 2027年分区
CREATE TABLE spot.sge_daily_2027 PARTITION OF spot.sge_daily FOR
VALUES
FROM ('2027-01-01') TO ('2028-01-01');
-- 2028年分区
CREATE TABLE spot.sge_daily_2028 PARTITION OF spot.sge_daily FOR
VALUES
FROM ('2028-01-01') TO ('2029-01-01');
-- 2029年分区
CREATE TABLE spot.sge_daily_2029 PARTITION OF spot.sge_daily FOR
VALUES
FROM ('2029-01-01') TO ('2030-01-01');
-- 2030年及以后分区（默认分区）
CREATE TABLE spot.sge_daily_default PARTITION OF spot.sge_daily FOR
VALUES
FROM ('2030-01-01') TO (MAXVALUE);
-- ============================================
-- 3. 添加表注释和字段注释
-- ============================================
COMMENT ON TABLE spot.sge_daily IS '上海黄金交易所现货合约日线行情表';
COMMENT ON COLUMN spot.sge_daily.id IS '自增ID';
COMMENT ON COLUMN spot.sge_daily.ts_code IS '现货合约代码';
COMMENT ON COLUMN spot.sge_daily.trade_date IS '交易日';
COMMENT ON COLUMN spot.sge_daily.close IS '收盘点(元/克)';
COMMENT ON COLUMN spot.sge_daily.open IS '开盘点(元/克)';
COMMENT ON COLUMN spot.sge_daily.high IS '最高点(元/克)';
COMMENT ON COLUMN spot.sge_daily.low IS '最低点(元/克)';
COMMENT ON COLUMN spot.sge_daily.price_avg IS '加权平均价(元/克)';
COMMENT ON COLUMN spot.sge_daily.change IS '涨跌点位(元/克)';
COMMENT ON COLUMN spot.sge_daily.pct_change IS '涨跌幅';
COMMENT ON COLUMN spot.sge_daily.vol IS '成交量(千克)';
COMMENT ON COLUMN spot.sge_daily.amount IS '成交金额(元)';
COMMENT ON COLUMN spot.sge_daily.oi IS '市场持仓';
COMMENT ON COLUMN spot.sge_daily.settle_vol IS '交收量';
COMMENT ON COLUMN spot.sge_daily.settle_dire IS '持仓方向';
COMMENT ON COLUMN spot.sge_daily.update_time IS '更新时间';
-- ============================================
-- 4. 创建索引
-- ============================================
-- 交易日期索引（用于时间范围查询）
CREATE INDEX idx_sge_daily_trade_date ON spot.sge_daily(trade_date);
-- 合约代码索引（用于按合约查询）
CREATE INDEX idx_sge_daily_ts_code ON spot.sge_daily(ts_code);
-- 复合索引（用于按合约和时间查询）
CREATE INDEX idx_sge_daily_ts_code_trade_date ON spot.sge_daily(ts_code, trade_date);
-- 更新时间索引
CREATE INDEX idx_sge_daily_update_time ON spot.sge_daily(update_time);