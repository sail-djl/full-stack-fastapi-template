-- ============================================
-- Tushare Pro ETF基准指数列表表
-- 对应 API: etf_index
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建ETF基准指数列表表
-- ============================================
CREATE TABLE etf.etf_index (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    ts_code VARCHAR(20) PRIMARY KEY,
    -- 指数代码（如 000300.SH, 000001.SH）
    -- 基本信息
    indx_name VARCHAR(200) NOT NULL,
    -- 指数全称
    indx_csname VARCHAR(100),
    -- 指数简称
    -- 发布信息
    pub_party_name VARCHAR(200),
    -- 指数发布机构
    pub_date DATE,
    -- 指数发布日期
    -- 基准信息
    base_date DATE,
    -- 指数基日
    bp NUMERIC(10, 2),
    -- 指数基点(点)
    -- 调整信息
    adj_circle VARCHAR(100),
    -- 指数成份证券调整周期
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP -- 创建时间
);
-- ============================================
-- 2. 表注释
-- ============================================
COMMENT ON TABLE etf.etf_index IS 'ETF基准指数列表表 - 对应 Tushare Pro etf_index 接口';
COMMENT ON COLUMN etf.etf_index.id IS '自增ID';
COMMENT ON COLUMN etf.etf_index.ts_code IS '指数代码，主键';
COMMENT ON COLUMN etf.etf_index.indx_name IS '指数全称';
COMMENT ON COLUMN etf.etf_index.indx_csname IS '指数简称';
COMMENT ON COLUMN etf.etf_index.pub_party_name IS '指数发布机构';
COMMENT ON COLUMN etf.etf_index.pub_date IS '指数发布日期';
COMMENT ON COLUMN etf.etf_index.base_date IS '指数基日';
COMMENT ON COLUMN etf.etf_index.bp IS '指数基点(点)';
COMMENT ON COLUMN etf.etf_index.adj_circle IS '指数成份证券调整周期';
-- ============================================
-- 3. 索引设计
-- ============================================
-- 发布日期索引（用于按日期筛选）
CREATE INDEX idx_etf_index_pub_date ON etf.etf_index(pub_date);
-- 基日索引（用于按基日筛选）
CREATE INDEX idx_etf_index_base_date ON etf.etf_index(base_date);
-- 发布机构索引（用于按机构筛选）
CREATE INDEX idx_etf_index_pub_party ON etf.etf_index(pub_party_name);
-- ============================================
-- 4. 使用示例查询
-- ============================================
/*
 -- 查询所有ETF基准指数列表
 SELECT ts_code, indx_name, pub_date, bp
 FROM etf.etf_index
 ORDER BY pub_date DESC, ts_code;
 
 -- 查询指定发布机构的指数
 SELECT ts_code, indx_name, pub_date, bp
 FROM etf.etf_index
 WHERE pub_party_name LIKE '%中证%'
 ORDER BY pub_date DESC;
 
 -- 查询指定日期发布的指数
 SELECT ts_code, indx_name, pub_party_name, bp
 FROM etf.etf_index
 WHERE pub_date >= '2024-01-01'
 ORDER BY pub_date DESC;
 
 -- 查询指定基日的指数
 SELECT ts_code, indx_name, pub_date, base_date, bp
 FROM etf.etf_index
 WHERE base_date = '2010-05-28'
 ORDER BY ts_code;
 
 -- 统计各发布机构的指数数量
 SELECT 
 pub_party_name,
 COUNT(*) as index_count
 FROM etf.etf_index
 GROUP BY pub_party_name
 ORDER BY index_count DESC;
 */
-- ============================================
-- 5. 数据字典说明
-- ============================================
/*
 字段映射表（Tushare API → PostgreSQL）：
 
 | Tushare 字段 | PostgreSQL 字段 | 类型 | 说明 |
 |-------------|----------------|------|------|
 | ts_code | ts_code | VARCHAR(20) | 主键，指数代码 |
 | indx_name | indx_name | VARCHAR(200) | 指数全称 |
 | indx_csname | indx_csname | VARCHAR(100) | 指数简称 |
 | pub_party_name | pub_party_name | VARCHAR(200) | 指数发布机构 |
 | pub_date | pub_date | DATE | 指数发布日期（字符串转日期） |
 | base_date | base_date | DATE | 指数基日（字符串转日期） |
 | bp | bp | NUMERIC(10,2) | 指数基点(点) |
 | adj_circle | adj_circle | VARCHAR(100) | 指数成份证券调整周期 |
 
 数据特点：
 - 数据量相对较小，当前未超过2000个
 - 单次最多返回5000行数据
 - 指数代码可能包含不同的后缀（如：.SH、.CSI等）
 
 注意事项：
 - 需要8000积分才能调用此接口
 - 日期格式：YYYYMMDD（字符串转日期）
 - 指数代码格式：可能包含.SH、.CSI等后缀
 */