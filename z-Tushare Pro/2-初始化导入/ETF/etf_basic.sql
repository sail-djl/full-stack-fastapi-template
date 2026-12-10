-- ============================================
-- Tushare Pro ETF基础信息表
-- 对应 API: etf_basic
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema
-- ============================================
-- 创建 etf schema（如果还没有）
CREATE SCHEMA IF NOT EXISTS etf;
COMMENT ON SCHEMA etf IS 'ETF数据模块';
-- ============================================
-- 2. 创建ETF基础信息表
-- ============================================
CREATE TABLE etf.etf_basic (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    ts_code VARCHAR(20) PRIMARY KEY,
    -- TS代码（如 510330.SH, 159919.SZ）
    -- 基本信息
    csname VARCHAR(100) NOT NULL,
    -- ETF中文简称
    extname VARCHAR(200),
    -- ETF扩位简称(对应交易所简称)
    cname VARCHAR(300),
    -- 基金中文全称
    -- 基准指数信息
    index_code VARCHAR(20),
    -- ETF基准指数代码
    index_name VARCHAR(200),
    -- ETF基准指数中文全称
    -- 日期信息
    setup_date DATE,
    -- 设立日期
    list_date DATE,
    -- 上市日期
    -- 状态信息
    list_status VARCHAR(1),
    -- 存续状态（L上市 D退市 P待上市）
    exchange VARCHAR(2),
    -- 交易所（上交所SH 深交所SZ）
    -- 机构信息
    mgr_name VARCHAR(100),
    -- 基金管理人简称
    custod_name VARCHAR(200),
    -- 基金托管人名称
    -- 费用信息
    mgt_fee NUMERIC(8, 4),
    -- 基金管理人收取的费用
    -- 类型信息
    etf_type VARCHAR(50),
    -- 基金投资通道类型（境内、QDII）
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP -- 创建时间
);
-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE etf.etf_basic IS 'ETF基础信息表 - 对应 Tushare Pro etf_basic 接口';
COMMENT ON COLUMN etf.etf_basic.id IS '自增ID';
COMMENT ON COLUMN etf.etf_basic.ts_code IS 'TS代码，主键';
COMMENT ON COLUMN etf.etf_basic.csname IS 'ETF中文简称';
COMMENT ON COLUMN etf.etf_basic.extname IS 'ETF扩位简称(对应交易所简称)';
COMMENT ON COLUMN etf.etf_basic.cname IS '基金中文全称';
COMMENT ON COLUMN etf.etf_basic.index_code IS 'ETF基准指数代码';
COMMENT ON COLUMN etf.etf_basic.index_name IS 'ETF基准指数中文全称';
COMMENT ON COLUMN etf.etf_basic.setup_date IS '设立日期';
COMMENT ON COLUMN etf.etf_basic.list_date IS '上市日期';
COMMENT ON COLUMN etf.etf_basic.list_status IS '存续状态（L上市 D退市 P待上市）';
COMMENT ON COLUMN etf.etf_basic.exchange IS '交易所（上交所SH 深交所SZ）';
COMMENT ON COLUMN etf.etf_basic.mgr_name IS '基金管理人简称';
COMMENT ON COLUMN etf.etf_basic.custod_name IS '基金托管人名称';
COMMENT ON COLUMN etf.etf_basic.mgt_fee IS '基金管理人收取的费用';
COMMENT ON COLUMN etf.etf_basic.etf_type IS '基金投资通道类型（境内、QDII）';
-- ============================================
-- 4. 索引设计
-- ============================================
-- 交易所索引（用于按交易所筛选）
CREATE INDEX idx_etf_basic_exchange ON etf.etf_basic(exchange);
-- 上市状态索引（用于按状态筛选）
CREATE INDEX idx_etf_basic_list_status ON etf.etf_basic(list_status);
-- 基准指数代码索引（用于按跟踪指数筛选）
CREATE INDEX idx_etf_basic_index_code ON etf.etf_basic(index_code);
-- 管理人索引（用于按管理人筛选）
CREATE INDEX idx_etf_basic_mgr_name ON etf.etf_basic(mgr_name);
-- 上市日期索引
CREATE INDEX idx_etf_basic_list_date ON etf.etf_basic(list_date);
-- ============================================
-- 5. 使用示例查询
-- ============================================
/*
 -- 查询所有上市的ETF列表
 SELECT ts_code, extname, index_code, index_name, exchange, mgr_name
 FROM etf.etf_basic 
 WHERE list_status = 'L'
 ORDER BY exchange, ts_code;
 
 -- 查询指定管理人管理的所有ETF
 SELECT ts_code, extname, index_code, index_name, exchange, etf_type
 FROM etf.etf_basic 
 WHERE mgr_name = '嘉实基金' AND list_status = 'L'
 ORDER BY exchange, ts_code;
 
 -- 查询跟踪特定指数的所有ETF
 SELECT ts_code, extname, index_code, index_name, exchange, mgr_name
 FROM etf.etf_basic 
 WHERE index_code = '000300.SH' AND list_status = 'L'
 ORDER BY exchange, ts_code;
 
 -- 查询上交所所有上市的ETF
 SELECT ts_code, extname, index_code, index_name, exchange, mgr_name
 FROM etf.etf_basic
 WHERE exchange = 'SH' AND list_status = 'L'
 ORDER BY list_date DESC;
 
 -- 查询QDII类型的ETF
 SELECT ts_code, extname, index_code, index_name, exchange, mgr_name
 FROM etf.etf_basic
 WHERE etf_type = 'QDII' AND list_status = 'L'
 ORDER BY ts_code;
 */
-- ============================================
-- 6. 数据字典说明
-- ============================================
/*
 字段映射表（Tushare API → PostgreSQL）：
 
 | Tushare 字段 | PostgreSQL 字段 | 类型 | 说明 |
 |-------------|----------------|------|------|
 | ts_code | ts_code | VARCHAR(20) | 主键，TS代码 |
 | csname | csname | VARCHAR(100) | ETF中文简称 |
 | extname | extname | VARCHAR(200) | ETF扩位简称 |
 | cname | cname | VARCHAR(300) | 基金中文全称 |
 | index_code | index_code | VARCHAR(20) | ETF基准指数代码 |
 | index_name | index_name | VARCHAR(200) | ETF基准指数中文全称 |
 | setup_date | setup_date | DATE | 设立日期（字符串转日期） |
 | list_date | list_date | DATE | 上市日期（字符串转日期） |
 | list_status | list_status | VARCHAR(1) | 存续状态（L上市 D退市 P待上市） |
 | exchange | exchange | VARCHAR(2) | 交易所（SH上交所 SZ深交所） |
 | mgr_name | mgr_name | VARCHAR(100) | 基金管理人简称 |
 | custod_name | custod_name | VARCHAR(200) | 基金托管人名称 |
 | mgt_fee | mgt_fee | NUMERIC(8,4) | 基金管理人收取的费用 |
 | etf_type | etf_type | VARCHAR(50) | 基金投资通道类型（境内、QDII） |
 
 上市状态说明：
 - L: 上市
 - D: 退市
 - P: 待上市
 
 交易所代码说明：
 - SH: 上交所
 - SZ: 深交所
 
 ETF类型说明：
 - 境内: 境内ETF
 - QDII: QDII类型ETF
 */