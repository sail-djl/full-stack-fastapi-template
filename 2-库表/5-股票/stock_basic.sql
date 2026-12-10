-- ============================================
-- Tushare Pro 股票基础信息表
-- 对应 API: stock_basic
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema
-- ============================================
-- 创建 stock schema（如果还没有）
CREATE SCHEMA IF NOT EXISTS stock;
COMMENT ON SCHEMA stock IS '股票数据模块';
-- ============================================
-- 2. 创建股票基础信息表
-- ============================================
CREATE TABLE stock.stock_basic (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    ts_code VARCHAR(20) PRIMARY KEY,
    -- TS代码（如 000001.SZ, 600000.SH）
    -- 基本信息
    symbol VARCHAR(10) NOT NULL,
    -- 股票代码（如 000001）
    name VARCHAR(100) NOT NULL,
    -- 股票名称（如 平安银行）
    area VARCHAR(50),
    -- 地域
    industry VARCHAR(100),
    -- 所属行业
    fullname VARCHAR(200),
    -- 股票全称
    enname VARCHAR(500),
    -- 英文全称
    cnspell VARCHAR(50),
    -- 拼音缩写
    -- 市场信息
    market VARCHAR(20),
    -- 市场类型（主板/创业板/科创板/CDR/北交所）
    exchange VARCHAR(10),
    -- 交易所代码（SSE上交所/SZSE深交所/BSE北交所）
    curr_type VARCHAR(10),
    -- 交易货币
    -- 状态信息
    list_status VARCHAR(1) DEFAULT 'L',
    -- 上市状态（L上市/D退市/P暂停上市）
    -- 日期信息
    list_date DATE,
    -- 上市日期
    delist_date DATE,
    -- 退市日期
    -- 其他信息
    is_hs VARCHAR(1),
    -- 是否沪深港通标的（N否/H沪股通/S深股通）
    act_name VARCHAR(200),
    -- 实控人名称
    act_ent_type VARCHAR(100),
    -- 实控人企业性质
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP -- 创建时间
);
-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE stock.stock_basic IS '股票基础信息表 - 对应 Tushare Pro stock_basic 接口';
COMMENT ON COLUMN stock.stock_basic.id IS '自增ID';
COMMENT ON COLUMN stock.stock_basic.ts_code IS 'TS代码，主键（如 000001.SZ）';
COMMENT ON COLUMN stock.stock_basic.symbol IS '股票代码（如 000001）';
COMMENT ON COLUMN stock.stock_basic.name IS '股票名称';
COMMENT ON COLUMN stock.stock_basic.area IS '地域';
COMMENT ON COLUMN stock.stock_basic.industry IS '所属行业';
COMMENT ON COLUMN stock.stock_basic.fullname IS '股票全称';
COMMENT ON COLUMN stock.stock_basic.enname IS '英文全称';
COMMENT ON COLUMN stock.stock_basic.cnspell IS '拼音缩写';
COMMENT ON COLUMN stock.stock_basic.market IS '市场类型：主板/创业板/科创板/CDR/北交所';
COMMENT ON COLUMN stock.stock_basic.exchange IS '交易所代码：SSE-上交所/SZSE-深交所/BSE-北交所';
COMMENT ON COLUMN stock.stock_basic.curr_type IS '交易货币';
COMMENT ON COLUMN stock.stock_basic.list_status IS '上市状态：L-上市/D-退市/P-暂停上市';
COMMENT ON COLUMN stock.stock_basic.list_date IS '上市日期';
COMMENT ON COLUMN stock.stock_basic.delist_date IS '退市日期';
COMMENT ON COLUMN stock.stock_basic.is_hs IS '是否沪深港通标的：N-否/H-沪股通/S-深股通';
COMMENT ON COLUMN stock.stock_basic.act_name IS '实控人名称';
COMMENT ON COLUMN stock.stock_basic.act_ent_type IS '实控人企业性质';
-- ============================================
-- 4. 索引设计
-- ============================================
-- 市场类型索引
CREATE INDEX idx_stock_basic_market ON stock.stock_basic(market);
-- 交易所索引
CREATE INDEX idx_stock_basic_exchange ON stock.stock_basic(exchange);
-- 上市状态索引
CREATE INDEX idx_stock_basic_list_status ON stock.stock_basic(list_status);
-- 行业索引
CREATE INDEX idx_stock_basic_industry ON stock.stock_basic(industry);
-- 股票代码索引（用于快速查询）
CREATE INDEX idx_stock_basic_symbol ON stock.stock_basic(symbol);
-- 上市日期索引
CREATE INDEX idx_stock_basic_list_date ON stock.stock_basic(list_date);
-- ============================================
-- 5. 使用示例查询
-- ============================================
/*
 -- 查询所有上市股票
 SELECT ts_code, symbol, name, industry, market, exchange
 FROM stock.stock_basic
 WHERE list_status = 'L'
 ORDER BY ts_code;
 
 -- 查询特定交易所的股票
 SELECT ts_code, symbol, name, industry
 FROM stock.stock_basic
 WHERE exchange = 'SSE' AND list_status = 'L'
 ORDER BY list_date DESC;
 
 -- 查询创业板股票
 SELECT ts_code, symbol, name, industry, list_date
 FROM stock.stock_basic
 WHERE market = '创业板' AND list_status = 'L'
 ORDER BY list_date DESC;
 
 -- 查询沪深港通标的
 SELECT ts_code, symbol, name, is_hs
 FROM stock.stock_basic
 WHERE is_hs IN ('H', 'S') AND list_status = 'L'
 ORDER BY ts_code;
 
 -- 查询特定行业的股票
 SELECT ts_code, symbol, name, market, exchange
 FROM stock.stock_basic
 WHERE industry = '银行' AND list_status = 'L'
 ORDER BY ts_code;
 */