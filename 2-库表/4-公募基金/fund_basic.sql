-- ============================================
-- Tushare Pro 公募基金基础信息表
-- 对应 API: fund_basic
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema
-- ============================================
-- 创建 fund schema（如果还没有）
CREATE SCHEMA IF NOT EXISTS fund;
COMMENT ON SCHEMA fund IS '公募基金数据模块';
-- ============================================
-- 2. 创建公募基金基础信息表
-- ============================================
CREATE TABLE fund.fund_basic (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    ts_code VARCHAR(20) PRIMARY KEY,
    -- TS代码（如 512850.SH, 165509.SZ）
    -- 基本信息
    name VARCHAR(200) NOT NULL,
    -- 简称
    -- 机构信息
    management VARCHAR(200),
    -- 管理人
    custodian VARCHAR(200),
    -- 托管人
    trustee VARCHAR(200),
    -- 受托人
    -- 分类信息
    fund_type VARCHAR(50),
    -- 投资类型
    invest_type VARCHAR(100),
    -- 投资风格
    type VARCHAR(100),
    -- 基金类型
    -- 日期信息
    found_date DATE,
    -- 成立日期
    due_date DATE,
    -- 到期日期
    list_date DATE,
    -- 上市时间
    issue_date DATE,
    -- 发行日期
    delist_date DATE,
    -- 退市日期
    purc_startdate DATE,
    -- 日常申购起始日
    redm_startdate DATE,
    -- 日常赎回起始日
    -- 状态信息
    status VARCHAR(1),
    -- 存续状态（D摘牌 I发行 L上市中）
    market VARCHAR(1),
    -- 交易市场（E场内 O场外）
    -- 费用信息
    m_fee NUMERIC(8, 4),
    -- 管理费
    c_fee NUMERIC(8, 4),
    -- 托管费
    -- 规模信息
    issue_amount NUMERIC(20, 4),
    -- 发行份额(亿)
    -- 其他信息
    duration_year NUMERIC(8, 2),
    -- 存续期
    p_value NUMERIC(10, 4),
    -- 面值
    min_amount NUMERIC(12, 4),
    -- 起点金额(万元)
    exp_return NUMERIC(8, 4),
    -- 预期收益率
    benchmark VARCHAR(500),
    -- 业绩比较基准
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP -- 创建时间
);
-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE fund.fund_basic IS '公募基金基础信息表 - 对应 Tushare Pro fund_basic 接口';
COMMENT ON COLUMN fund.fund_basic.id IS '自增ID';
COMMENT ON COLUMN fund.fund_basic.ts_code IS 'TS代码，主键';
COMMENT ON COLUMN fund.fund_basic.name IS '简称';
COMMENT ON COLUMN fund.fund_basic.management IS '管理人';
COMMENT ON COLUMN fund.fund_basic.custodian IS '托管人';
COMMENT ON COLUMN fund.fund_basic.trustee IS '受托人';
COMMENT ON COLUMN fund.fund_basic.fund_type IS '投资类型';
COMMENT ON COLUMN fund.fund_basic.invest_type IS '投资风格';
COMMENT ON COLUMN fund.fund_basic.type IS '基金类型';
COMMENT ON COLUMN fund.fund_basic.found_date IS '成立日期';
COMMENT ON COLUMN fund.fund_basic.due_date IS '到期日期';
COMMENT ON COLUMN fund.fund_basic.list_date IS '上市时间';
COMMENT ON COLUMN fund.fund_basic.issue_date IS '发行日期';
COMMENT ON COLUMN fund.fund_basic.delist_date IS '退市日期';
COMMENT ON COLUMN fund.fund_basic.purc_startdate IS '日常申购起始日';
COMMENT ON COLUMN fund.fund_basic.redm_startdate IS '日常赎回起始日';
COMMENT ON COLUMN fund.fund_basic.status IS '存续状态（D摘牌 I发行 L上市中）';
COMMENT ON COLUMN fund.fund_basic.market IS '交易市场（E场内 O场外）';
COMMENT ON COLUMN fund.fund_basic.m_fee IS '管理费';
COMMENT ON COLUMN fund.fund_basic.c_fee IS '托管费';
COMMENT ON COLUMN fund.fund_basic.issue_amount IS '发行份额(亿)';
COMMENT ON COLUMN fund.fund_basic.duration_year IS '存续期';
COMMENT ON COLUMN fund.fund_basic.p_value IS '面值';
COMMENT ON COLUMN fund.fund_basic.min_amount IS '起点金额(万元)';
COMMENT ON COLUMN fund.fund_basic.exp_return IS '预期收益率';
COMMENT ON COLUMN fund.fund_basic.benchmark IS '业绩比较基准';
-- ============================================
-- 4. 索引设计
-- ============================================
-- 交易市场索引（用于按市场筛选）
CREATE INDEX idx_fund_basic_market ON fund.fund_basic(market);
-- 存续状态索引（用于按状态筛选）
CREATE INDEX idx_fund_basic_status ON fund.fund_basic(status);
-- 管理人索引（用于按管理人筛选）
CREATE INDEX idx_fund_basic_management ON fund.fund_basic(management);
-- 投资类型索引
CREATE INDEX idx_fund_basic_fund_type ON fund.fund_basic(fund_type);
-- 上市日期索引
CREATE INDEX idx_fund_basic_list_date ON fund.fund_basic(list_date);
-- ============================================
-- 5. 使用示例查询
-- ============================================
/*
 -- 查询所有上市的基金列表
 SELECT ts_code, name, management, fund_type, market
 FROM fund.fund_basic 
 WHERE status = 'L'
 ORDER BY market, ts_code;
 
 -- 查询场内基金
 SELECT ts_code, name, management, fund_type
 FROM fund.fund_basic 
 WHERE market = 'E' AND status = 'L'
 ORDER BY list_date DESC;
 
 -- 查询场外基金
 SELECT ts_code, name, management, fund_type
 FROM fund.fund_basic 
 WHERE market = 'O' AND status = 'L'
 ORDER BY found_date DESC;
 
 -- 查询指定管理人管理的所有基金
 SELECT ts_code, name, fund_type, market, status
 FROM fund.fund_basic 
 WHERE management = '易方达基金'
 ORDER BY market, ts_code;
 
 -- 查询股票型基金
 SELECT ts_code, name, management, market
 FROM fund.fund_basic
 WHERE fund_type = '股票型' AND status = 'L'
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
 | name | name | VARCHAR(200) | 简称 |
 | management | management | VARCHAR(200) | 管理人 |
 | custodian | custodian | VARCHAR(200) | 托管人 |
 | trustee | trustee | VARCHAR(200) | 受托人 |
 | fund_type | fund_type | VARCHAR(50) | 投资类型 |
 | invest_type | invest_type | VARCHAR(100) | 投资风格 |
 | type | type | VARCHAR(100) | 基金类型 |
 | found_date | found_date | DATE | 成立日期（字符串转日期） |
 | due_date | due_date | DATE | 到期日期（字符串转日期） |
 | list_date | list_date | DATE | 上市时间（字符串转日期） |
 | issue_date | issue_date | DATE | 发行日期（字符串转日期） |
 | delist_date | delist_date | DATE | 退市日期（字符串转日期） |
 | purc_startdate | purc_startdate | DATE | 日常申购起始日（字符串转日期） |
 | redm_startdate | redm_startdate | DATE | 日常赎回起始日（字符串转日期） |
 | status | status | VARCHAR(1) | 存续状态（D摘牌 I发行 L上市中） |
 | market | market | VARCHAR(1) | 交易市场（E场内 O场外） |
 | issue_amount | issue_amount | NUMERIC(20,4) | 发行份额(亿) |
 | m_fee | m_fee | NUMERIC(8,4) | 管理费 |
 | c_fee | c_fee | NUMERIC(8,4) | 托管费 |
 | duration_year | duration_year | NUMERIC(8,2) | 存续期 |
 | p_value | p_value | NUMERIC(10,4) | 面值 |
 | min_amount | min_amount | NUMERIC(12,4) | 起点金额(万元) |
 | exp_return | exp_return | NUMERIC(8,4) | 预期收益率 |
 | benchmark | benchmark | VARCHAR(500) | 业绩比较基准 |
 
 存续状态说明：
 - D: 摘牌（已退市）
 - I: 发行（正在发行中）
 - L: 上市中（已上市交易）
 
 交易市场说明：
 - E: 场内基金（在交易所交易的基金，如ETF、LOF等）
 - O: 场外基金（不在交易所交易的基金，如普通开放式基金）
 
 投资类型说明：
 - 股票型
 - 混合型
 - 债券型
 - 货币型
 - 等等...
 */













