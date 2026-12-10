-- ============================================
-- Tushare Pro 可转债发行表
-- 对应 API: cb_issue
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建可转债发行表
-- ============================================
CREATE TABLE bond.cb_issue (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段（复合主键）
    ts_code VARCHAR(20) NOT NULL,
    -- 转债代码
    ann_date DATE NOT NULL,
    -- 发行公告日
    -- 发行信息
    res_ann_date DATE,
    -- 发行结果公告日
    plan_issue_size NUMERIC(20, 2),
    -- 计划发行总额（元）
    issue_size NUMERIC(20, 2),
    -- 发行总额（元）
    issue_price NUMERIC(12, 4),
    -- 发行价格
    issue_type VARCHAR(50),
    -- 发行方式
    issue_cost NUMERIC(20, 2),
    -- 发行费用（元）
    -- 网上发行信息
    onl_code VARCHAR(20),
    -- 网上申购代码
    onl_name VARCHAR(100),
    -- 网上申购简称
    onl_date DATE,
    -- 网上发行日期
    onl_size NUMERIC(20, 2),
    -- 网上发行总额（张）
    onl_pch_vol NUMERIC(20, 2),
    -- 网上发行有效申购数量（张）
    onl_pch_num INTEGER,
    -- 网上发行有效申购户数
    onl_pch_excess NUMERIC(20, 4),
    -- 网上发行超额认购倍数
    onl_winning_rate NUMERIC(10, 6),
    -- 网上发行中签率（%）
    -- 老股东配售信息
    shd_ration_code VARCHAR(20),
    -- 老股东配售代码
    shd_ration_name VARCHAR(100),
    -- 老股东配售简称
    shd_ration_date DATE,
    -- 老股东配售日
    shd_ration_record_date DATE,
    -- 老股东配售股权登记日
    shd_ration_pay_date DATE,
    -- 老股东配售缴款日
    shd_ration_price NUMERIC(12, 4),
    -- 老股东配售价格
    shd_ration_ratio NUMERIC(10, 6),
    -- 老股东配售比例
    shd_ration_size NUMERIC(20, 2),
    -- 老股东配售数量（张）
    shd_ration_vol NUMERIC(20, 2),
    -- 老股东配售有效申购数量（张）
    shd_ration_num INTEGER,
    -- 老股东配售有效申购户数
    shd_ration_excess NUMERIC(20, 4),
    -- 老股东配售超额认购倍数
    -- 网下发行信息
    offl_size NUMERIC(20, 2),
    -- 网下发行总额（张）
    offl_deposit NUMERIC(10, 4),
    -- 网下发行定金比例（%）
    offl_pch_vol NUMERIC(20, 2),
    -- 网下发行有效申购数量（张）
    offl_pch_num INTEGER,
    -- 网下发行有效申购户数
    offl_pch_excess NUMERIC(20, 4),
    -- 网下发行超额认购倍数
    offl_winning_rate NUMERIC(10, 6),
    -- 网下发行中签率
    -- 承销信息
    lead_underwriter VARCHAR(200),
    -- 主承销商
    lead_underwriter_vol NUMERIC(20, 2),
    -- 主承销商包销数量（张）
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    PRIMARY KEY (ts_code, ann_date),
    FOREIGN KEY (ts_code) REFERENCES bond.cb_basic(ts_code)
);
-- ============================================
-- 3. 添加表注释和字段注释
-- ============================================
COMMENT ON TABLE bond.cb_issue IS '可转债发行表';
COMMENT ON COLUMN bond.cb_issue.id IS '自增ID';
COMMENT ON COLUMN bond.cb_issue.ts_code IS '转债代码';
COMMENT ON COLUMN bond.cb_issue.ann_date IS '发行公告日';
COMMENT ON COLUMN bond.cb_issue.res_ann_date IS '发行结果公告日';
COMMENT ON COLUMN bond.cb_issue.plan_issue_size IS '计划发行总额（元）';
COMMENT ON COLUMN bond.cb_issue.issue_size IS '发行总额（元）';
COMMENT ON COLUMN bond.cb_issue.issue_price IS '发行价格';
COMMENT ON COLUMN bond.cb_issue.issue_type IS '发行方式';
COMMENT ON COLUMN bond.cb_issue.issue_cost IS '发行费用（元）';
COMMENT ON COLUMN bond.cb_issue.onl_code IS '网上申购代码';
COMMENT ON COLUMN bond.cb_issue.onl_name IS '网上申购简称';
COMMENT ON COLUMN bond.cb_issue.onl_date IS '网上发行日期';
COMMENT ON COLUMN bond.cb_issue.onl_size IS '网上发行总额（张）';
COMMENT ON COLUMN bond.cb_issue.onl_pch_vol IS '网上发行有效申购数量（张）';
COMMENT ON COLUMN bond.cb_issue.onl_pch_num IS '网上发行有效申购户数';
COMMENT ON COLUMN bond.cb_issue.onl_pch_excess IS '网上发行超额认购倍数';
COMMENT ON COLUMN bond.cb_issue.onl_winning_rate IS '网上发行中签率（%）';
COMMENT ON COLUMN bond.cb_issue.shd_ration_code IS '老股东配售代码';
COMMENT ON COLUMN bond.cb_issue.shd_ration_name IS '老股东配售简称';
COMMENT ON COLUMN bond.cb_issue.shd_ration_date IS '老股东配售日';
COMMENT ON COLUMN bond.cb_issue.shd_ration_record_date IS '老股东配售股权登记日';
COMMENT ON COLUMN bond.cb_issue.shd_ration_pay_date IS '老股东配售缴款日';
COMMENT ON COLUMN bond.cb_issue.shd_ration_price IS '老股东配售价格';
COMMENT ON COLUMN bond.cb_issue.shd_ration_ratio IS '老股东配售比例';
COMMENT ON COLUMN bond.cb_issue.shd_ration_size IS '老股东配售数量（张）';
COMMENT ON COLUMN bond.cb_issue.shd_ration_vol IS '老股东配售有效申购数量（张）';
COMMENT ON COLUMN bond.cb_issue.shd_ration_num IS '老股东配售有效申购户数';
COMMENT ON COLUMN bond.cb_issue.shd_ration_excess IS '老股东配售超额认购倍数';
COMMENT ON COLUMN bond.cb_issue.offl_size IS '网下发行总额（张）';
COMMENT ON COLUMN bond.cb_issue.offl_deposit IS '网下发行定金比例（%）';
COMMENT ON COLUMN bond.cb_issue.offl_pch_vol IS '网下发行有效申购数量（张）';
COMMENT ON COLUMN bond.cb_issue.offl_pch_num IS '网下发行有效申购户数';
COMMENT ON COLUMN bond.cb_issue.offl_pch_excess IS '网下发行超额认购倍数';
COMMENT ON COLUMN bond.cb_issue.offl_winning_rate IS '网下发行中签率';
COMMENT ON COLUMN bond.cb_issue.lead_underwriter IS '主承销商';
COMMENT ON COLUMN bond.cb_issue.lead_underwriter_vol IS '主承销商包销数量（张）';
COMMENT ON COLUMN bond.cb_issue.update_time IS '更新时间';
-- ============================================
-- 4. 创建索引
-- ============================================
-- 公告日期索引
CREATE INDEX idx_cb_issue_ann_date ON bond.cb_issue(ann_date);
-- 转债代码索引
CREATE INDEX idx_cb_issue_ts_code ON bond.cb_issue(ts_code);
-- 复合索引（用于按转债和公告日期查询）
CREATE INDEX idx_cb_issue_ts_code_ann_date ON bond.cb_issue(ts_code, ann_date);
-- 更新时间索引
CREATE INDEX idx_cb_issue_update_time ON bond.cb_issue(update_time);