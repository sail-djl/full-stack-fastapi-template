-- ============================================
-- Tushare Pro 期货合约信息表
-- 对应 API: fut_basic
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema
-- ============================================
-- 创建 futures schema（如果还没有）
CREATE SCHEMA IF NOT EXISTS futures;
COMMENT ON SCHEMA futures IS '期货数据模块';
-- ============================================
-- 2. 创建期货合约信息表
-- ============================================
CREATE TABLE futures.fut_basic (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    ts_code VARCHAR(20) PRIMARY KEY,
    -- TS合约代码（如 P0805.DCE, CU1811.SHF）
    -- 基本信息
    symbol VARCHAR(20) NOT NULL,
    -- 交易标识
    exchange VARCHAR(10) NOT NULL,
    -- 交易市场（CFFEX-中金所 DCE-大商所 CZCE-郑商所 SHFE-上期所 INE-上海国际能源交易中心 GFEX-广州期货交易所）
    name VARCHAR(100) NOT NULL,
    -- 中文简称
    fut_code VARCHAR(20),
    -- 合约产品代码（如 P、CU、AG、AP等）
    -- 合约规格信息
    multiplier NUMERIC(10, 4),
    -- 合约乘数(只适用于国债期货、指数期货)
    trade_unit VARCHAR(20),
    -- 交易计量单位
    per_unit NUMERIC(10, 4),
    -- 交易单位(每手)
    quote_unit VARCHAR(20),
    -- 报价单位
    quote_unit_desc VARCHAR(200),
    -- 最小报价单位说明
    d_mode_desc VARCHAR(200),
    -- 交割方式说明
    -- 日期信息
    list_date DATE,
    -- 上市日期
    delist_date DATE,
    -- 最后交易日期
    d_month VARCHAR(10),
    -- 交割月份
    last_ddate DATE,
    -- 最后交割日
    -- 其他信息
    trade_time_desc TEXT,
    -- 交易时间说明
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP -- 创建时间
);
-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE futures.fut_basic IS '期货合约信息表 - 对应 Tushare Pro fut_basic 接口';
COMMENT ON COLUMN futures.fut_basic.id IS '自增ID';
COMMENT ON COLUMN futures.fut_basic.ts_code IS 'TS合约代码，主键';
COMMENT ON COLUMN futures.fut_basic.symbol IS '交易标识';
COMMENT ON COLUMN futures.fut_basic.exchange IS '交易市场：CFFEX-中金所 DCE-大商所 CZCE-郑商所 SHFE-上期所 INE-上海国际能源交易中心 GFEX-广州期货交易所';
COMMENT ON COLUMN futures.fut_basic.name IS '中文简称';
COMMENT ON COLUMN futures.fut_basic.fut_code IS '合约产品代码（如 P、CU、AG、AP等）';
COMMENT ON COLUMN futures.fut_basic.multiplier IS '合约乘数(只适用于国债期货、指数期货)';
COMMENT ON COLUMN futures.fut_basic.trade_unit IS '交易计量单位';
COMMENT ON COLUMN futures.fut_basic.per_unit IS '交易单位(每手)';
COMMENT ON COLUMN futures.fut_basic.quote_unit IS '报价单位';
COMMENT ON COLUMN futures.fut_basic.quote_unit_desc IS '最小报价单位说明';
COMMENT ON COLUMN futures.fut_basic.d_mode_desc IS '交割方式说明';
COMMENT ON COLUMN futures.fut_basic.list_date IS '上市日期';
COMMENT ON COLUMN futures.fut_basic.delist_date IS '最后交易日期';
COMMENT ON COLUMN futures.fut_basic.d_month IS '交割月份';
COMMENT ON COLUMN futures.fut_basic.last_ddate IS '最后交割日';
COMMENT ON COLUMN futures.fut_basic.trade_time_desc IS '交易时间说明';
-- ============================================
-- 4. 索引设计
-- ============================================
-- 交易所索引（用于按交易所筛选）
CREATE INDEX idx_fut_basic_exchange ON futures.fut_basic(exchange);
-- 合约产品代码索引（用于按产品筛选）
CREATE INDEX idx_fut_basic_fut_code ON futures.fut_basic(fut_code);
-- 上市日期索引
CREATE INDEX idx_fut_basic_list_date ON futures.fut_basic(list_date);
-- 最后交易日期索引
CREATE INDEX idx_fut_basic_delist_date ON futures.fut_basic(delist_date);
-- ============================================
-- 5. 使用示例查询
-- ============================================
/*
 -- 查询大商所所有合约
 SELECT ts_code, symbol, name, fut_code, list_date, delist_date
 FROM futures.fut_basic 
 WHERE exchange = 'DCE'
 ORDER BY fut_code, list_date;
 
 -- 查询指定产品代码的所有合约
 SELECT ts_code, symbol, name, exchange, list_date, delist_date
 FROM futures.fut_basic 
 WHERE fut_code = 'P'
 ORDER BY list_date DESC;
 
 -- 查询当前有效的合约（未退市）
 SELECT ts_code, symbol, name, exchange, fut_code, list_date, delist_date
 FROM futures.fut_basic 
 WHERE delist_date IS NULL OR delist_date >= CURRENT_DATE
 ORDER BY exchange, fut_code, list_date;
 
 -- 查询上期所所有合约
 SELECT ts_code, symbol, name, fut_code, list_date, delist_date
 FROM futures.fut_basic
 WHERE exchange = 'SHFE'
 ORDER BY fut_code, list_date DESC;
 
 -- 查询特定交易所的特定产品
 SELECT ts_code, symbol, name, list_date, delist_date, trade_unit, per_unit
 FROM futures.fut_basic
 WHERE exchange = 'DCE' AND fut_code = 'Y'
 ORDER BY list_date DESC;
 */
-- ============================================
-- 6. 数据字典说明
-- ============================================
/*
 字段映射表（Tushare API → PostgreSQL）：
 
 | Tushare 字段 | PostgreSQL 字段 | 类型 | 说明 |
 |-------------|----------------|------|------|
 | ts_code | ts_code | VARCHAR(20) | 主键，TS合约代码 |
 | symbol | symbol | VARCHAR(20) | 交易标识 |
 | exchange | exchange | VARCHAR(10) | 交易市场 |
 | name | name | VARCHAR(100) | 中文简称 |
 | fut_code | fut_code | VARCHAR(20) | 合约产品代码 |
 | multiplier | multiplier | NUMERIC(10,4) | 合约乘数 |
 | trade_unit | trade_unit | VARCHAR(20) | 交易计量单位 |
 | per_unit | per_unit | NUMERIC(10,4) | 交易单位(每手) |
 | quote_unit | quote_unit | VARCHAR(20) | 报价单位 |
 | quote_unit_desc | quote_unit_desc | VARCHAR(200) | 最小报价单位说明 |
 | d_mode_desc | d_mode_desc | VARCHAR(200) | 交割方式说明 |
 | list_date | list_date | DATE | 上市日期（字符串转日期） |
 | delist_date | delist_date | DATE | 最后交易日期（字符串转日期） |
 | d_month | d_month | VARCHAR(10) | 交割月份 |
 | last_ddate | last_ddate | DATE | 最后交割日（字符串转日期） |
 | trade_time_desc | trade_time_desc | TEXT | 交易时间说明 |
 
 交易所代码说明：
 - CFFEX: 中金所（中国金融期货交易所）
 - DCE: 大商所（大连商品交易所）
 - CZCE: 郑商所（郑州商品交易所）
 - SHFE: 上期所（上海期货交易所）
 - INE: 上海国际能源交易中心
 - GFEX: 广州期货交易所
 
 合约类型说明：
 - 1: 普通合约
 - 2: 主力与连续合约
 
 注意事项：
 - 单次最大10000条
 - 需要至少2000积分才可以调取
 - 可以通过 exchange、fut_type、fut_code、list_date 等参数筛选
 */