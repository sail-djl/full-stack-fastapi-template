-- ============================================
-- Tushare Pro IPO新股列表表
-- 对应 API: new_share
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建IPO新股列表表
-- ============================================
CREATE TABLE stock.new_share (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    ts_code VARCHAR(20) PRIMARY KEY,
    -- TS股票代码（如 002939.SZ）
    sub_code VARCHAR(20),
    -- 申购代码
    name VARCHAR(100) NOT NULL,
    -- 名称
    -- 日期信息
    ipo_date DATE,
    -- 上网发行日期
    issue_date DATE,
    -- 上市日期
    -- 发行信息
    amount NUMERIC(20, 2),
    -- 发行总量（万股）
    market_amount NUMERIC(20, 2),
    -- 上网发行总量（万股）
    price NUMERIC(10, 2),
    -- 发行价格
    pe NUMERIC(10, 2),
    -- 市盈率
    limit_amount NUMERIC(20, 2),
    -- 个人申购上限（万股）
    funds NUMERIC(20, 4),
    -- 募集资金（亿元）
    ballot NUMERIC(8, 4),
    -- 中签率
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 创建时间
    FOREIGN KEY (ts_code) REFERENCES stock.stock_basic(ts_code)
);
-- ============================================
-- 2. 表注释
-- ============================================
COMMENT ON TABLE stock.new_share IS 'IPO新股列表表 - 对应 Tushare Pro new_share 接口';
COMMENT ON COLUMN stock.new_share.id IS '自增ID';
COMMENT ON COLUMN stock.new_share.ts_code IS 'TS股票代码，主键，关联 stock.stock_basic';
COMMENT ON COLUMN stock.new_share.sub_code IS '申购代码';
COMMENT ON COLUMN stock.new_share.name IS '名称';
COMMENT ON COLUMN stock.new_share.ipo_date IS '上网发行日期';
COMMENT ON COLUMN stock.new_share.issue_date IS '上市日期';
COMMENT ON COLUMN stock.new_share.amount IS '发行总量（万股）';
COMMENT ON COLUMN stock.new_share.market_amount IS '上网发行总量（万股）';
COMMENT ON COLUMN stock.new_share.price IS '发行价格';
COMMENT ON COLUMN stock.new_share.pe IS '市盈率';
COMMENT ON COLUMN stock.new_share.limit_amount IS '个人申购上限（万股）';
COMMENT ON COLUMN stock.new_share.funds IS '募集资金（亿元）';
COMMENT ON COLUMN stock.new_share.ballot IS '中签率';
-- ============================================
-- 3. 索引设计
-- ============================================
-- 发行日期索引
CREATE INDEX idx_new_share_ipo_date ON stock.new_share(ipo_date);
-- 上市日期索引
CREATE INDEX idx_new_share_issue_date ON stock.new_share(issue_date);
-- ============================================
-- 4. 使用示例查询
-- ============================================
/*
 -- 查询特定时间段的新股
 SELECT ts_code, name, ipo_date, issue_date, price, pe, funds
 FROM stock.new_share
 WHERE ipo_date >= '2024-01-01' AND ipo_date <= '2024-12-31'
 ORDER BY ipo_date DESC;
 
 -- 查询即将上市的新股
 SELECT ts_code, name, ipo_date, issue_date, price
 FROM stock.new_share
 WHERE issue_date >= CURRENT_DATE
 ORDER BY issue_date;
 */

