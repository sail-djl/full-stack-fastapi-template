-- ============================================
-- Tushare Pro 指数基础信息表
-- 对应 API: index_basic
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema
-- ============================================
-- 创建 index schema（如果还没有）
CREATE SCHEMA IF NOT EXISTS index;
COMMENT ON SCHEMA index IS '指数数据模块';
-- ============================================
-- 2. 创建指数基础信息表
-- ============================================
CREATE TABLE index.index_basic (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    ts_code VARCHAR(20) PRIMARY KEY,
    -- TS代码（如 801010.SI, 000001.SH）
    -- 基本信息
    name VARCHAR(100) NOT NULL,
    -- 指数简称（如 农林牧渔）
    fullname VARCHAR(200),
    -- 指数全称
    -- 市场信息
    market VARCHAR(10),
    -- 市场代码（MSCI/CSI/SSE/SZSE/CICC/SW/OTH）
    publisher VARCHAR(100),
    -- 发布方（如 申万、中证指数有限公司）
    -- 分类信息
    index_type VARCHAR(50),
    -- 指数风格
    category VARCHAR(100),
    -- 指数类别（如 一级行业指数、二级行业指数）
    -- 基准信息
    base_date DATE,
    -- 基期（如 1999-12-30）
    base_point NUMERIC(10, 2),
    -- 基点（如 1000.0）
    -- 日期信息
    list_date DATE,
    -- 发布日期
    exp_date DATE,
    -- 终止日期（可为空，表示未终止）
    -- 其他信息
    weight_rule VARCHAR(100),
    -- 加权方式
    desc_text TEXT,
    -- 描述信息（接口字段为 desc，避免关键字冲突）
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP -- 创建时间
);
-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE index.index_basic IS '指数基础信息表 - 对应 Tushare Pro index_basic 接口';
COMMENT ON COLUMN index.index_basic.id IS '自增ID';
COMMENT ON COLUMN index.index_basic.ts_code IS 'TS代码，主键';
COMMENT ON COLUMN index.index_basic.name IS '指数简称';
COMMENT ON COLUMN index.index_basic.fullname IS '指数全称';
COMMENT ON COLUMN index.index_basic.market IS '市场代码：MSCI-MSCI指数/CSI-中证指数/SSE-上交所指数/SZSE-深交所指数/CICC-中金指数/SW-申万指数/OTH-其他指数';
COMMENT ON COLUMN index.index_basic.publisher IS '发布方';
COMMENT ON COLUMN index.index_basic.index_type IS '指数风格';
COMMENT ON COLUMN index.index_basic.category IS '指数类别';
COMMENT ON COLUMN index.index_basic.base_date IS '基期';
COMMENT ON COLUMN index.index_basic.base_point IS '基点';
COMMENT ON COLUMN index.index_basic.list_date IS '发布日期';
COMMENT ON COLUMN index.index_basic.exp_date IS '终止日期（空表示未终止）';
COMMENT ON COLUMN index.index_basic.weight_rule IS '加权方式';
COMMENT ON COLUMN index.index_basic.desc_text IS '描述信息';
-- ============================================
-- 4. 索引设计（简化版）
-- ============================================
-- 市场索引（用于按市场筛选）
CREATE INDEX idx_index_basic_market ON index.index_basic(market);
-- 指数类别索引（用于按类别筛选）
CREATE INDEX idx_index_basic_category ON index.index_basic(category);
-- ============================================
-- 5. 使用示例查询
-- ============================================
/*
 -- 查询所有申万指数
 SELECT ts_code, name, category 
 FROM index.index_basic 
 WHERE market = 'SW'
 ORDER BY category, ts_code;
 
 -- 查询一级行业指数
 SELECT ts_code, name, publisher 
 FROM index.index_basic 
 WHERE category = '一级行业指数'
 ORDER BY ts_code;
 
 -- 查询特定指数详情
 SELECT * 
 FROM index.index_basic 
 WHERE ts_code = '801010.SI';
 
 -- 查询已终止的指数
 SELECT ts_code, name, list_date, exp_date 
 FROM index.index_basic 
 WHERE exp_date IS NOT NULL
 ORDER BY exp_date DESC;
 
 -- 查询上交所指数
 SELECT ts_code, name, category, list_date
 FROM index.index_basic
 WHERE market = 'SSE'
 ORDER BY list_date DESC;
 */
-- ============================================
-- 6. 数据字典说明
-- ============================================
/*
 字段映射表（Tushare API → PostgreSQL）：
 
 | Tushare 字段 | PostgreSQL 字段 | 类型 | 说明 |
 |-------------|----------------|------|------|
 | ts_code | ts_code | VARCHAR(20) | 主键，TS代码 |
 | name | name | VARCHAR(100) | 指数简称 |
 | fullname | fullname | VARCHAR(200) | 指数全称 |
 | market | market | VARCHAR(10) | 市场代码 |
 | publisher | publisher | VARCHAR(100) | 发布方 |
 | index_type | index_type | VARCHAR(50) | 指数风格 |
 | category | category | VARCHAR(100) | 指数类别 |
 | base_date | base_date | DATE | 基期（字符串转日期） |
 | base_point | base_point | NUMERIC(10,2) | 基点 |
 | list_date | list_date | DATE | 发布日期 |
 | weight_rule | weight_rule | VARCHAR(100) | 加权方式 |
 | desc | desc_text | TEXT | 描述（避免关键字冲突） |
 | exp_date | exp_date | DATE | 终止日期 |
 
 市场代码说明：
 - MSCI: MSCI指数
 - CSI: 中证指数
 - SSE: 上交所指数
 - SZSE: 深交所指数
 - CICC: 中金指数
 - SW: 申万指数
 - OTH: 其他指数
 
 指数类别示例：
 - 主题指数
 - 规模指数
 - 策略指数
 - 风格指数
 - 综合指数
 - 成长指数
 - 价值指数
 - 一级行业指数
 - 二级行业指数
 - 等等...
 */