-- ============================================
-- Tushare Pro 申万行业分类表
-- 对应 API: index_classify
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建申万行业分类表
-- ============================================
DROP TABLE IF EXISTS index.index_classify;
CREATE TABLE index.index_classify (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    index_code VARCHAR(20) PRIMARY KEY,
    -- 指数代码（如 801010, 801016, 850111）
    industry_name VARCHAR(100) NOT NULL,
    -- 行业名称
    parent_code VARCHAR(20),
    -- 父级代码（一级为0）
    level VARCHAR(2),
    -- 行业层级（L1/L2/L3）
    industry_code VARCHAR(20),
    -- 行业代码（如 110000, 110100, 110101）
    is_pub VARCHAR(1),
    -- 是否发布了指数（1-是，0-否）
    src VARCHAR(10) NOT NULL DEFAULT 'SW2021',
    -- 行业分类（SW申万，SW2014/SW2021）
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP -- 创建时间
);
-- ============================================
-- 2. 表注释
-- ============================================
COMMENT ON TABLE index.index_classify IS '申万行业分类表 - 对应 Tushare Pro index_classify 接口';
COMMENT ON COLUMN index.index_classify.id IS '自增ID';
COMMENT ON COLUMN index.index_classify.index_code IS '指数代码，主键（如 801010, 801016, 850111）';
COMMENT ON COLUMN index.index_classify.industry_name IS '行业名称';
COMMENT ON COLUMN index.index_classify.parent_code IS '父级代码（一级为0）';
COMMENT ON COLUMN index.index_classify.level IS '行业层级（L1-一级行业/L2-二级行业/L3-三级行业）';
COMMENT ON COLUMN index.index_classify.industry_code IS '行业代码（如 110000, 110100, 110101）';
COMMENT ON COLUMN index.index_classify.is_pub IS '是否发布了指数（1-是，0-否）';
COMMENT ON COLUMN index.index_classify.src IS '行业分类（SW申万，SW2014/SW2021）';
-- ============================================
-- 3. 索引设计
-- ============================================
-- 行业代码索引（用于按行业代码查询）
CREATE INDEX idx_index_classify_industry_code ON index.index_classify(industry_code);
-- 父级代码索引（用于层级查询）
CREATE INDEX idx_index_classify_parent_code ON index.index_classify(parent_code);
-- 行业层级索引
CREATE INDEX idx_index_classify_level ON index.index_classify(level);
-- 版本索引
CREATE INDEX idx_index_classify_src ON index.index_classify(src);
-- 是否发布索引
CREATE INDEX idx_index_classify_is_pub ON index.index_classify(is_pub);
-- ============================================
-- 4. 使用示例查询
-- ============================================
/*
 -- 查询申万2021年一级行业列表
 SELECT index_code, industry_code, industry_name, level, is_pub
 FROM index.index_classify
 WHERE src = 'SW2021' AND level = 'L1'
 ORDER BY index_code;
 
 -- 查询申万2021年二级行业列表
 SELECT index_code, industry_code, industry_name, parent_code, level, is_pub
 FROM index.index_classify
 WHERE src = 'SW2021' AND level = 'L2'
 ORDER BY parent_code, index_code;
 
 -- 查询申万2021年三级行业列表
 SELECT index_code, industry_code, industry_name, parent_code, level, is_pub
 FROM index.index_classify
 WHERE src = 'SW2021' AND level = 'L3'
 ORDER BY parent_code, index_code;
 
 -- 查询特定父级下的所有子分类
 SELECT index_code, industry_code, industry_name, parent_code, level, is_pub
 FROM index.index_classify
 WHERE src = 'SW2021' AND parent_code = '0'
 ORDER BY index_code;
 
 -- 查询已发布的行业分类
 SELECT index_code, industry_code, industry_name, level, is_pub
 FROM index.index_classify
 WHERE src = 'SW2021' AND is_pub = '1'
 ORDER BY level, parent_code, index_code;
 
 -- 统计各版本行业数量
 SELECT 
 src,
 COUNT(*) as total_count,
 COUNT(CASE WHEN level = 'L1' THEN 1 END) as l1_count,
 COUNT(CASE WHEN level = 'L2' THEN 1 END) as l2_count,
 COUNT(CASE WHEN level = 'L3' THEN 1 END) as l3_count
 FROM index.index_classify
 GROUP BY src;
 */
-- ============================================
-- 5. 数据字典说明
-- ============================================
/*
 字段映射表（Tushare API → PostgreSQL）：
 
 | Tushare 字段 | PostgreSQL 字段 | 类型 | 说明 |
 |-------------|----------------|------|------|
 | index_code | index_code | VARCHAR(20) | 主键，指数代码 |
 | industry_name | industry_name | VARCHAR(100) | 行业名称 |
 | parent_code | parent_code | VARCHAR(20) | 父级代码（一级为0） |
 | level | level | VARCHAR(2) | 行业层级（L1/L2/L3） |
 | industry_code | industry_code | VARCHAR(20) | 行业代码 |
 | is_pub | is_pub | VARCHAR(1) | 是否发布了指数（1-是，0-否） |
 | src | src | VARCHAR(10) | 行业分类（SW申万，SW2014/SW2021） |
 | index_code | - | - | 查询参数，不存储 |
 | level | - | - | 查询参数，也可存储 |
 | parent_code | - | - | 查询参数，也可存储 |
 
 数据特点：
 - 分类数据，数据量相对较小
 - 支持两个版本：SW2014（28个一级分类，104个二级分类，227个三级分类）
 和 SW2021（31个一级分类，134个二级分类，346个三级分类）
 - 主键为指数代码（index_code）
 - 通过 parent_code 字段表示行业层级关系（一级的 parent_code 为 '0'）
 - 通过 level 字段标识行业层级（L1/L2/L3）
 
 注意事项：
 - 用户需 2000 积分可以调取
 - 可以通过 level 参数（L1/L2/L3）筛选不同级别的行业
 - 可以通过 parent_code 参数查询特定父级下的子分类
 - 可以通过 index_code 参数查询特定指数代码
 - 可以通过 src 参数（SW2014/SW2021）选择不同版本
 - 数据相对稳定，不需要频繁更新
 */