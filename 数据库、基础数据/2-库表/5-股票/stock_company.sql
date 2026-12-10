-- ============================================
-- Tushare Pro 上市公司基本信息表
-- 对应 API: stock_company
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建上市公司基本信息表
-- ============================================
CREATE TABLE stock.stock_company (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    ts_code VARCHAR(20) PRIMARY KEY,
    -- TS代码（如 000001.SZ）
    -- 公司信息
    com_name VARCHAR(200) NOT NULL,
    -- 公司全称
    com_id VARCHAR(50),
    -- 统一社会信用代码
    exchange VARCHAR(10),
    -- 交易所代码（SSE上交所/SZSE深交所/BSE北交所）
    -- 管理层信息
    chairman VARCHAR(100),
    -- 法人代表
    manager VARCHAR(100),
    -- 总经理
    secretary VARCHAR(100),
    -- 董秘
    -- 资本信息
    reg_capital NUMERIC(20, 2),
    -- 注册资本(万元)
    setup_date DATE,
    -- 注册日期
    -- 地理信息
    province VARCHAR(50),
    -- 所在省份
    city VARCHAR(50),
    -- 所在城市
    office VARCHAR(500),
    -- 办公室
    -- 联系信息
    website VARCHAR(200),
    -- 公司主页
    email VARCHAR(100),
    -- 电子邮件
    -- 业务信息
    employees INTEGER,
    -- 员工人数
    main_business TEXT,
    -- 主要业务及产品
    business_scope TEXT,
    -- 经营范围
    introduction TEXT,
    -- 公司介绍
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
COMMENT ON TABLE stock.stock_company IS '上市公司基本信息表 - 对应 Tushare Pro stock_company 接口';
COMMENT ON COLUMN stock.stock_company.id IS '自增ID';
COMMENT ON COLUMN stock.stock_company.ts_code IS 'TS代码，主键，关联 stock.stock_basic';
COMMENT ON COLUMN stock.stock_company.com_name IS '公司全称';
COMMENT ON COLUMN stock.stock_company.com_id IS '统一社会信用代码';
COMMENT ON COLUMN stock.stock_company.exchange IS '交易所代码：SSE-上交所/SZSE-深交所/BSE-北交所';
COMMENT ON COLUMN stock.stock_company.chairman IS '法人代表';
COMMENT ON COLUMN stock.stock_company.manager IS '总经理';
COMMENT ON COLUMN stock.stock_company.secretary IS '董秘';
COMMENT ON COLUMN stock.stock_company.reg_capital IS '注册资本(万元)';
COMMENT ON COLUMN stock.stock_company.setup_date IS '注册日期';
COMMENT ON COLUMN stock.stock_company.province IS '所在省份';
COMMENT ON COLUMN stock.stock_company.city IS '所在城市';
COMMENT ON COLUMN stock.stock_company.office IS '办公室';
COMMENT ON COLUMN stock.stock_company.website IS '公司主页';
COMMENT ON COLUMN stock.stock_company.email IS '电子邮件';
COMMENT ON COLUMN stock.stock_company.employees IS '员工人数';
COMMENT ON COLUMN stock.stock_company.main_business IS '主要业务及产品';
COMMENT ON COLUMN stock.stock_company.business_scope IS '经营范围';
COMMENT ON COLUMN stock.stock_company.introduction IS '公司介绍';
-- ============================================
-- 3. 索引设计
-- ============================================
-- 交易所索引
CREATE INDEX idx_stock_company_exchange ON stock.stock_company(exchange);
-- 省份索引
CREATE INDEX idx_stock_company_province ON stock.stock_company(province);
-- 城市索引
CREATE INDEX idx_stock_company_city ON stock.stock_company(city);
-- ============================================
-- 4. 使用示例查询
-- ============================================
/*
 -- 查询特定股票的公司信息
 SELECT ts_code, com_name, chairman, manager, province, city
 FROM stock.stock_company
 WHERE ts_code = '000001.SZ';
 
 -- 查询特定省份的上市公司
 SELECT ts_code, com_name, city, reg_capital
 FROM stock.stock_company
 WHERE province = '广东'
 ORDER BY reg_capital DESC;
 
 -- 查询特定交易所的上市公司
 SELECT ts_code, com_name, province, city
 FROM stock.stock_company
 WHERE exchange = 'SZSE'
 ORDER BY ts_code;
 */

