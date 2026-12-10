-- ============================================
-- Tushare Pro 申万行业成分构成表（分级）
-- 对应 API: index_member_all
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建申万行业成分构成表
-- ============================================
CREATE TABLE index.index_member_all (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段（复合主键）
    l1_code VARCHAR(20) NOT NULL,
    -- 一级行业代码
    l1_name VARCHAR(100),
    -- 一级行业名称
    l2_code VARCHAR(20) NOT NULL,
    -- 二级行业代码
    l2_name VARCHAR(100),
    -- 二级行业名称
    l3_code VARCHAR(20) NOT NULL,
    -- 三级行业代码
    l3_name VARCHAR(100),
    -- 三级行业名称
    ts_code VARCHAR(20) NOT NULL,
    -- 成分股票代码
    name VARCHAR(100),
    -- 成分股票名称
    in_date DATE,
    -- 纳入日期
    out_date DATE,
    -- 剔除日期
    is_new VARCHAR(1) NOT NULL DEFAULT 'Y',
    -- 是否最新（Y-是，N-否）
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    PRIMARY KEY (l3_code, ts_code, is_new)
);

-- ============================================
-- 2. 表注释
-- ============================================
COMMENT ON TABLE index.index_member_all IS '申万行业成分构成表（分级） - 对应 Tushare Pro index_member_all 接口';
COMMENT ON COLUMN index.index_member_all.id IS '自增ID';
COMMENT ON COLUMN index.index_member_all.l1_code IS '一级行业代码';
COMMENT ON COLUMN index.index_member_all.l1_name IS '一级行业名称';
COMMENT ON COLUMN index.index_member_all.l2_code IS '二级行业代码';
COMMENT ON COLUMN index.index_member_all.l2_name IS '二级行业名称';
COMMENT ON COLUMN index.index_member_all.l3_code IS '三级行业代码';
COMMENT ON COLUMN index.index_member_all.l3_name IS '三级行业名称';
COMMENT ON COLUMN index.index_member_all.ts_code IS '成分股票代码';
COMMENT ON COLUMN index.index_member_all.name IS '成分股票名称';
COMMENT ON COLUMN index.index_member_all.in_date IS '纳入日期';
COMMENT ON COLUMN index.index_member_all.out_date IS '剔除日期';
COMMENT ON COLUMN index.index_member_all.is_new IS '是否最新（Y-是，N-否）';

-- ============================================
-- 3. 索引设计
-- ============================================
-- 一级行业代码索引
CREATE INDEX idx_index_member_all_l1_code ON index.index_member_all(l1_code);
-- 二级行业代码索引
CREATE INDEX idx_index_member_all_l2_code ON index.index_member_all(l2_code);
-- 三级行业代码索引
CREATE INDEX idx_index_member_all_l3_code ON index.index_member_all(l3_code);
-- 股票代码索引
CREATE INDEX idx_index_member_all_ts_code ON index.index_member_all(ts_code);
-- 是否最新索引
CREATE INDEX idx_index_member_all_is_new ON index.index_member_all(is_new);
-- 纳入日期索引
CREATE INDEX idx_index_member_all_in_date ON index.index_member_all(in_date);
-- 剔除日期索引
CREATE INDEX idx_index_member_all_out_date ON index.index_member_all(out_date);

-- ============================================
-- 4. 使用示例查询
-- ============================================
/*
 -- 查询黄金分类的所有成分股（最新）
 SELECT l1_name, l2_name, l3_name, ts_code, name, in_date, out_date
 FROM index.index_member_all
 WHERE l3_code = '850531.SI' AND is_new = 'Y'
 ORDER BY in_date DESC;
 
 -- 查询000001.SZ所属行业（最新）
 SELECT l1_code, l1_name, l2_code, l2_name, l3_code, l3_name, in_date, out_date
 FROM index.index_member_all
 WHERE ts_code = '000001.SZ' AND is_new = 'Y';
 
 -- 查询一级行业下的所有成分股
 SELECT l2_name, l3_name, ts_code, name, in_date
 FROM index.index_member_all
 WHERE l1_code = '801050.SI' AND is_new = 'Y'
 ORDER BY l2_code, l3_code, ts_code;
 
 -- 查询二级行业下的所有成分股
 SELECT l3_name, ts_code, name, in_date, out_date
 FROM index.index_member_all
 WHERE l2_code = '801053.SI' AND is_new = 'Y'
 ORDER BY l3_code, ts_code;
 
 -- 统计各三级行业的成分股数量
 SELECT 
 l1_name,
 l2_name,
 l3_name,
 COUNT(*) as stock_count
 FROM index.index_member_all
 WHERE is_new = 'Y'
 GROUP BY l1_name, l2_name, l3_name
 ORDER BY l1_name, l2_name, l3_name;
 
 -- 查询历史成分股（已剔除）
 SELECT l3_name, ts_code, name, in_date, out_date
 FROM index.index_member_all
 WHERE l3_code = '850531.SI' AND is_new = 'N'
 ORDER BY out_date DESC;
 
 -- 查询特定日期纳入的成分股
 SELECT l3_name, ts_code, name, in_date
 FROM index.index_member_all
 WHERE in_date = '2024-01-15' AND is_new = 'Y'
 ORDER BY l3_code, ts_code;
 */

-- ============================================
-- 5. 数据字典说明
-- ============================================
/*
 字段映射表（Tushare API → PostgreSQL）：
 
 | Tushare 字段 | PostgreSQL 字段 | 类型 | 说明 |
 |-------------|----------------|------|------|
 | l1_code | l1_code | VARCHAR(20) | 一级行业代码 |
 | l1_name | l1_name | VARCHAR(100) | 一级行业名称 |
 | l2_code | l2_code | VARCHAR(20) | 二级行业代码 |
 | l2_name | l2_name | VARCHAR(100) | 二级行业名称 |
 | l3_code | l3_code | VARCHAR(20) | 三级行业代码 |
 | l3_name | l3_name | VARCHAR(100) | 三级行业名称 |
 | ts_code | ts_code | VARCHAR(20) | 成分股票代码 |
 | name | name | VARCHAR(100) | 成分股票名称 |
 | in_date | in_date | DATE | 纳入日期（字符串转日期） |
 | out_date | out_date | DATE | 剔除日期（字符串转日期） |
 | is_new | is_new | VARCHAR(1) | 是否最新（Y-是，N-否） |
 | l1_code | - | - | 查询参数，不存储 |
 | l2_code | - | - | 查询参数，不存储 |
 | l3_code | - | - | 查询参数，不存储 |
 | ts_code | - | - | 查询参数，不存储 |
 | is_new | - | - | 查询参数，默认Y |
 
 数据特点：
 - 成分股关系数据，数据量较大
 - 复合主键 (l3_code, ts_code, is_new) 确保唯一性
 - 支持按三级分类提取申万行业成分
 - 支持按股票代码提取所属分类
 - 支持查询历史成分股（is_new = 'N'）和最新成分股（is_new = 'Y'）
 
 注意事项：
 - 单次最大 2000 行，总量不限制
 - 用户需 2000 积分可调取
 - 可以通过 l1_code/l2_code/l3_code 参数筛选不同级别的行业
 - 可以通过 ts_code 参数查询特定股票所属行业
 - 可以通过 is_new 参数筛选最新或历史成分股
 - 数据会随着行业分类调整而更新
 */






