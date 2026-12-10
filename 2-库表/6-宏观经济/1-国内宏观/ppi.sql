-- ============================================
-- Tushare Pro PPI工业生产者出厂价格指数表
-- 对应 API: cn_ppi
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema（如果还没有）
-- ============================================
CREATE SCHEMA IF NOT EXISTS macro;
COMMENT ON SCHEMA macro IS '宏观经济数据模块';

-- ============================================
-- 2. 创建 PPI工业生产者出厂价格指数表
-- ============================================
CREATE TABLE macro.ppi (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    month VARCHAR(10) PRIMARY KEY,
    -- 月份 YYYYMM
    -- 全部工业品
    ppi_yoy NUMERIC(10, 4),
    -- PPI：全部工业品：当月同比
    ppi_mom NUMERIC(10, 4),
    -- PPI：全部工业品：环比
    ppi_accu NUMERIC(10, 4),
    -- PPI：全部工业品：累计同比
    -- 生产资料
    ppi_mp_yoy NUMERIC(10, 4),
    -- PPI：生产资料：当月同比
    ppi_mp_mom NUMERIC(10, 4),
    -- PPI：生产资料：环比
    ppi_mp_accu NUMERIC(10, 4),
    -- PPI：生产资料：累计同比
    -- 生产资料：采掘业
    ppi_mp_qm_yoy NUMERIC(10, 4),
    -- PPI：生产资料：采掘业：当月同比
    ppi_mp_qm_mom NUMERIC(10, 4),
    -- PPI：生产资料：采掘业：环比
    ppi_mp_qm_accu NUMERIC(10, 4),
    -- PPI：生产资料：采掘业：累计同比
    -- 生产资料：原料业
    ppi_mp_rm_yoy NUMERIC(10, 4),
    -- PPI：生产资料：原料业：当月同比
    ppi_mp_rm_mom NUMERIC(10, 4),
    -- PPI：生产资料：原料业：环比
    ppi_mp_rm_accu NUMERIC(10, 4),
    -- PPI：生产资料：原料业：累计同比
    -- 生产资料：加工业
    ppi_mp_p_yoy NUMERIC(10, 4),
    -- PPI：生产资料：加工业：当月同比
    ppi_mp_p_mom NUMERIC(10, 4),
    -- PPI：生产资料：加工业：环比
    ppi_mp_p_accu NUMERIC(10, 4),
    -- PPI：生产资料：加工业：累计同比
    -- 生活资料
    ppi_cg_yoy NUMERIC(10, 4),
    -- PPI：生活资料：当月同比
    ppi_cg_mom NUMERIC(10, 4),
    -- PPI：生活资料：环比
    ppi_cg_accu NUMERIC(10, 4),
    -- PPI：生活资料：累计同比
    -- 生活资料：食品类
    ppi_cg_f_yoy NUMERIC(10, 4),
    -- PPI：生活资料：食品类：当月同比
    ppi_cg_f_mom NUMERIC(10, 4),
    -- PPI：生活资料：食品类：环比
    ppi_cg_f_accu NUMERIC(10, 4),
    -- PPI：生活资料：食品类：累计同比
    -- 生活资料：衣着类
    ppi_cg_c_yoy NUMERIC(10, 4),
    -- PPI：生活资料：衣着类：当月同比
    ppi_cg_c_mom NUMERIC(10, 4),
    -- PPI：生活资料：衣着类：环比
    ppi_cg_c_accu NUMERIC(10, 4),
    -- PPI：生活资料：衣着类：累计同比
    -- 生活资料：一般日用品类
    ppi_cg_adu_yoy NUMERIC(10, 4),
    -- PPI：生活资料：一般日用品类：当月同比
    ppi_cg_adu_mom NUMERIC(10, 4),
    -- PPI：生活资料：一般日用品类：环比
    ppi_cg_adu_accu NUMERIC(10, 4),
    -- PPI：生活资料：一般日用品类：累计同比
    -- 生活资料：耐用消费品类
    ppi_cg_dcg_yoy NUMERIC(10, 4),
    -- PPI：生活资料：耐用消费品类：当月同比
    ppi_cg_dcg_mom NUMERIC(10, 4),
    -- PPI：生活资料：耐用消费品类：环比
    ppi_cg_dcg_accu NUMERIC(10, 4),
    -- PPI：生活资料：耐用消费品类：累计同比
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    -- 创建时间
);

-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE macro.ppi IS 'PPI工业生产者出厂价格指数表 - 对应 Tushare Pro cn_ppi 接口';
COMMENT ON COLUMN macro.ppi.id IS '自增ID';
COMMENT ON COLUMN macro.ppi.month IS '月份，主键（YYYYMM）';
COMMENT ON COLUMN macro.ppi.ppi_yoy IS 'PPI：全部工业品：当月同比（%）';
COMMENT ON COLUMN macro.ppi.ppi_mom IS 'PPI：全部工业品：环比（%）';
COMMENT ON COLUMN macro.ppi.ppi_accu IS 'PPI：全部工业品：累计同比（%）';
COMMENT ON COLUMN macro.ppi.ppi_mp_yoy IS 'PPI：生产资料：当月同比（%）';
COMMENT ON COLUMN macro.ppi.ppi_mp_mom IS 'PPI：生产资料：环比（%）';
COMMENT ON COLUMN macro.ppi.ppi_mp_accu IS 'PPI：生产资料：累计同比（%）';
COMMENT ON COLUMN macro.ppi.ppi_mp_qm_yoy IS 'PPI：生产资料：采掘业：当月同比（%）';
COMMENT ON COLUMN macro.ppi.ppi_mp_qm_mom IS 'PPI：生产资料：采掘业：环比（%）';
COMMENT ON COLUMN macro.ppi.ppi_mp_qm_accu IS 'PPI：生产资料：采掘业：累计同比（%）';
COMMENT ON COLUMN macro.ppi.ppi_mp_rm_yoy IS 'PPI：生产资料：原料业：当月同比（%）';
COMMENT ON COLUMN macro.ppi.ppi_mp_rm_mom IS 'PPI：生产资料：原料业：环比（%）';
COMMENT ON COLUMN macro.ppi.ppi_mp_rm_accu IS 'PPI：生产资料：原料业：累计同比（%）';
COMMENT ON COLUMN macro.ppi.ppi_mp_p_yoy IS 'PPI：生产资料：加工业：当月同比（%）';
COMMENT ON COLUMN macro.ppi.ppi_mp_p_mom IS 'PPI：生产资料：加工业：环比（%）';
COMMENT ON COLUMN macro.ppi.ppi_mp_p_accu IS 'PPI：生产资料：加工业：累计同比（%）';
COMMENT ON COLUMN macro.ppi.ppi_cg_yoy IS 'PPI：生活资料：当月同比（%）';
COMMENT ON COLUMN macro.ppi.ppi_cg_mom IS 'PPI：生活资料：环比（%）';
COMMENT ON COLUMN macro.ppi.ppi_cg_accu IS 'PPI：生活资料：累计同比（%）';
COMMENT ON COLUMN macro.ppi.ppi_cg_f_yoy IS 'PPI：生活资料：食品类：当月同比（%）';
COMMENT ON COLUMN macro.ppi.ppi_cg_f_mom IS 'PPI：生活资料：食品类：环比（%）';
COMMENT ON COLUMN macro.ppi.ppi_cg_f_accu IS 'PPI：生活资料：食品类：累计同比（%）';
COMMENT ON COLUMN macro.ppi.ppi_cg_c_yoy IS 'PPI：生活资料：衣着类：当月同比（%）';
COMMENT ON COLUMN macro.ppi.ppi_cg_c_mom IS 'PPI：生活资料：衣着类：环比（%）';
COMMENT ON COLUMN macro.ppi.ppi_cg_c_accu IS 'PPI：生活资料：衣着类：累计同比（%）';
COMMENT ON COLUMN macro.ppi.ppi_cg_adu_yoy IS 'PPI：生活资料：一般日用品类：当月同比（%）';
COMMENT ON COLUMN macro.ppi.ppi_cg_adu_mom IS 'PPI：生活资料：一般日用品类：环比（%）';
COMMENT ON COLUMN macro.ppi.ppi_cg_adu_accu IS 'PPI：生活资料：一般日用品类：累计同比（%）';
COMMENT ON COLUMN macro.ppi.ppi_cg_dcg_yoy IS 'PPI：生活资料：耐用消费品类：当月同比（%）';
COMMENT ON COLUMN macro.ppi.ppi_cg_dcg_mom IS 'PPI：生活资料：耐用消费品类：环比（%）';
COMMENT ON COLUMN macro.ppi.ppi_cg_dcg_accu IS 'PPI：生活资料：耐用消费品类：累计同比（%）';
COMMENT ON COLUMN macro.ppi.update_time IS '更新时间';
COMMENT ON COLUMN macro.ppi.create_time IS '创建时间';

-- ============================================
-- 4. 索引设计
-- ============================================
-- 月份索引（已为主键，自动创建）
-- 创建时间索引
CREATE INDEX idx_ppi_create_time ON macro.ppi(create_time);
-- 更新时间索引
CREATE INDEX idx_ppi_update_time ON macro.ppi(update_time);


