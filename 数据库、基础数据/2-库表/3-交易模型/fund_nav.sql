-- ============================================
-- Tushare Pro 公募基金净值表
-- 对应 API: fund_nav
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建公募基金净值表
-- ============================================
CREATE TABLE fund.fund_nav (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段（复合主键）
    ts_code VARCHAR(20) NOT NULL,
    -- TS代码
    nav_date DATE NOT NULL,
    -- 净值日期
    -- 日期信息
    ann_date DATE,
    -- 公告日期
    -- 净值数据
    unit_nav NUMERIC(12, 4),
    -- 单位净值
    accum_nav NUMERIC(12, 4),
    -- 累计净值
    accum_div NUMERIC(12, 4),
    -- 累计分红
    adj_nav NUMERIC(12, 4),
    -- 复权单位净值
    -- 涨跌幅字段
    pct_chg NUMERIC(8, 4),
    -- 涨跌幅(%) - 相对于前一交易日的涨跌幅
    -- 资产数据
    net_asset NUMERIC(20, 2),
    -- 资产净值
    total_netasset NUMERIC(20, 2),
    -- 合计资产净值
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    PRIMARY KEY (ts_code, nav_date),
    FOREIGN KEY (ts_code) REFERENCES fund.fund_basic(ts_code)
) PARTITION BY RANGE (nav_date);
-- ============================================
-- 2. 创建分区（按年分区）
-- 数据追溯起点：2015年1月1日
-- ============================================
-- 2015年分区（数据追溯起点）
CREATE TABLE fund.fund_nav_2015 PARTITION OF fund.fund_nav FOR
VALUES
FROM ('2015-01-01') TO ('2016-01-01');
-- 2016年分区
CREATE TABLE fund.fund_nav_2016 PARTITION OF fund.fund_nav FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');
-- 2017年分区
CREATE TABLE fund.fund_nav_2017 PARTITION OF fund.fund_nav FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');
-- 2018年分区
CREATE TABLE fund.fund_nav_2018 PARTITION OF fund.fund_nav FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');
-- 2019年分区
CREATE TABLE fund.fund_nav_2019 PARTITION OF fund.fund_nav FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');
-- 2020年分区
CREATE TABLE fund.fund_nav_2020 PARTITION OF fund.fund_nav FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');
-- 2021年分区
CREATE TABLE fund.fund_nav_2021 PARTITION OF fund.fund_nav FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');
-- 2022年分区
CREATE TABLE fund.fund_nav_2022 PARTITION OF fund.fund_nav FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');
-- 2023年分区
CREATE TABLE fund.fund_nav_2023 PARTITION OF fund.fund_nav FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');
-- 2024年分区
CREATE TABLE fund.fund_nav_2024 PARTITION OF fund.fund_nav FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');
-- 2025年分区
CREATE TABLE fund.fund_nav_2025 PARTITION OF fund.fund_nav FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');
-- 2026年分区
CREATE TABLE fund.fund_nav_2026 PARTITION OF fund.fund_nav FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');
-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE fund.fund_nav IS '公募基金净值表 - 对应 Tushare Pro fund_nav 接口';
COMMENT ON COLUMN fund.fund_nav.id IS '自增ID';
COMMENT ON COLUMN fund.fund_nav.ts_code IS 'TS代码，关联 fund.fund_basic';
COMMENT ON COLUMN fund.fund_nav.nav_date IS '净值日期';
COMMENT ON COLUMN fund.fund_nav.ann_date IS '公告日期';
COMMENT ON COLUMN fund.fund_nav.unit_nav IS '单位净值';
COMMENT ON COLUMN fund.fund_nav.accum_nav IS '累计净值';
COMMENT ON COLUMN fund.fund_nav.accum_div IS '累计分红';
COMMENT ON COLUMN fund.fund_nav.adj_nav IS '复权单位净值';
COMMENT ON COLUMN fund.fund_nav.pct_chg IS '涨跌幅(%) - 相对于前一交易日的涨跌幅';
COMMENT ON COLUMN fund.fund_nav.net_asset IS '资产净值';
COMMENT ON COLUMN fund.fund_nav.total_netasset IS '合计资产净值';
-- ============================================
-- 4. 索引设计
-- ============================================
-- 净值日期索引（用于时间范围查询）
CREATE INDEX idx_fund_nav_date ON fund.fund_nav(nav_date DESC);
-- 基金代码索引（用于按基金查询）
CREATE INDEX idx_fund_nav_code ON fund.fund_nav(ts_code);
-- 公告日期索引
CREATE INDEX idx_fund_nav_ann_date ON fund.fund_nav(ann_date);
-- ============================================
-- 5. 使用示例查询
-- ============================================
/*
 -- 查询指定基金的所有净值数据
 SELECT * 
 FROM fund.fund_nav 
 WHERE ts_code = '165509.SZ'
 ORDER BY nav_date DESC
 LIMIT 100;
 
 -- 查询指定基金在日期范围内的净值（包含涨跌幅）
 SELECT ts_code, nav_date, ann_date, unit_nav, accum_nav, adj_nav, pct_chg
 FROM fund.fund_nav
 WHERE ts_code = '165509.SZ'
 AND nav_date >= '2018-10-01'
 AND nav_date <= '2018-10-31'
 ORDER BY nav_date DESC;
 
 -- 查询多个基金的最新净值（包含涨跌幅）
 SELECT n.ts_code, b.name, n.nav_date, n.unit_nav, n.accum_nav, n.pct_chg
 FROM fund.fund_nav n
 JOIN fund.fund_basic b ON n.ts_code = b.ts_code
 WHERE n.nav_date = (
 SELECT MAX(nav_date) 
 FROM fund.fund_nav 
 WHERE ts_code = n.ts_code
 )
 ORDER BY n.ts_code;
 
 -- 统计指定基金的净值数据量
 SELECT 
 ts_code,
 COUNT(*) as total_count,
 MIN(nav_date) as earliest_date,
 MAX(nav_date) as latest_date
 FROM fund.fund_nav
 WHERE ts_code = '165509.SZ'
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
 | nav_date | nav_date | DATE | 主键，净值日期（字符串转日期） |
 | ann_date | ann_date | DATE | 公告日期（字符串转日期） |
 | unit_nav | unit_nav | NUMERIC(12,4) | 单位净值 |
 | accum_nav | accum_nav | NUMERIC(12,4) | 累计净值 |
 | accum_div | accum_div | NUMERIC(12,4) | 累计分红 |
 | net_asset | net_asset | NUMERIC(20,2) | 资产净值 |
 | total_netasset | total_netasset | NUMERIC(20,2) | 合计资产净值 |
 | adj_nav | adj_nav | NUMERIC(12,4) | 复权单位净值 |
 | pct_chg | pct_chg | NUMERIC(8,4) | 涨跌幅(%) - 相对于前一交易日的涨跌幅 |
 
 数据特点：
 - 时间序列数据，数据量较大
 - 使用分区表按年份分区，提高查询性能
 - 复合主键 (ts_code, nav_date) 确保唯一性
 - 外键关联到 fund.fund_basic 表
 - 数据追溯起点：2015年1月1日
 
 注意事项：
 - 净值数据通常每日更新一次
 - 场内基金和场外基金的净值计算方式可能不同
 - 部分字段可能为空（如 accum_div、net_asset 等）
 - 可以通过设置 start_date 和 end_date 日期范围补全历史数据
 - 需要至少2000积分才能调用此接口
 */