-- ============================================
-- Tushare Pro 可转债基本信息表
-- 对应 API: cb_basic
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema
-- ============================================
-- 创建 bond schema（如果还没有）
CREATE SCHEMA IF NOT EXISTS bond;
COMMENT ON SCHEMA bond IS '债券数据模块';
-- ============================================
-- 2. 创建可转债基本信息表
-- ============================================
CREATE TABLE bond.cb_basic (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    ts_code VARCHAR(20) PRIMARY KEY,
    -- 转债代码
    -- 基本信息
    bond_full_name VARCHAR(200),
    -- 转债名称
    bond_short_name VARCHAR(100),
    -- 转债简称
    cb_code VARCHAR(20),
    -- 转股申报代码
    stk_code VARCHAR(20),
    -- 正股代码
    stk_short_name VARCHAR(100),
    -- 正股简称
    -- 发行信息
    maturity NUMERIC(10, 2),
    -- 发行期限（年）
    par NUMERIC(12, 4),
    -- 面值
    issue_price NUMERIC(12, 4),
    -- 发行价格
    issue_size NUMERIC(20, 2),
    -- 发行总额（元）
    remain_size NUMERIC(20, 2),
    -- 债券余额（元）
    -- 日期信息
    value_date DATE,
    -- 起息日期
    maturity_date DATE,
    -- 到期日期
    list_date DATE,
    -- 上市日期
    delist_date DATE,
    -- 摘牌日
    exchange VARCHAR(10),
    -- 上市地点
    conv_start_date DATE,
    -- 转股起始日
    conv_end_date DATE,
    -- 转股截止日
    conv_stop_date DATE,
    -- 停止转股日(提前到期)
    -- 利率信息
    rate_type VARCHAR(50),
    -- 利率类型
    coupon_rate NUMERIC(10, 4),
    -- 票面利率（%）
    add_rate NUMERIC(10, 4),
    -- 补偿利率（%）
    pay_per_year INTEGER,
    -- 年付息次数
    rate_clause TEXT,
    -- 利率说明
    -- 转股信息
    first_conv_price NUMERIC(12, 4),
    -- 初始转股价
    conv_price NUMERIC(12, 4),
    -- 最新转股价
    conv_clause TEXT,
    -- 转股条款
    -- 其他条款
    put_clause TEXT,
    -- 赎回条款
    maturity_put_price VARCHAR(100),
    -- 到期赎回价格(含税)
    call_clause TEXT,
    -- 回售条款
    reset_clause TEXT,
    -- 特别向下修正条款
    -- 担保信息
    guarantor VARCHAR(200),
    -- 担保人
    guarantee_type VARCHAR(100),
    -- 担保方式
    -- 评级信息
    issue_rating VARCHAR(50),
    -- 发行信用等级
    newest_rating VARCHAR(50),
    -- 最新信用等级
    rating_comp VARCHAR(200),
    -- 最新评级机构
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    CONSTRAINT cb_basic_ts_code_check CHECK (
        ts_code IS NOT NULL
        AND ts_code != ''
    )
);
-- ============================================
-- 3. 添加表注释和字段注释
-- ============================================
COMMENT ON TABLE bond.cb_basic IS '可转债基本信息表';
COMMENT ON COLUMN bond.cb_basic.id IS '自增ID';
COMMENT ON COLUMN bond.cb_basic.ts_code IS '转债代码';
COMMENT ON COLUMN bond.cb_basic.bond_full_name IS '转债名称';
COMMENT ON COLUMN bond.cb_basic.bond_short_name IS '转债简称';
COMMENT ON COLUMN bond.cb_basic.cb_code IS '转股申报代码';
COMMENT ON COLUMN bond.cb_basic.stk_code IS '正股代码';
COMMENT ON COLUMN bond.cb_basic.stk_short_name IS '正股简称';
COMMENT ON COLUMN bond.cb_basic.maturity IS '发行期限（年）';
COMMENT ON COLUMN bond.cb_basic.par IS '面值';
COMMENT ON COLUMN bond.cb_basic.issue_price IS '发行价格';
COMMENT ON COLUMN bond.cb_basic.issue_size IS '发行总额（元）';
COMMENT ON COLUMN bond.cb_basic.remain_size IS '债券余额（元）';
COMMENT ON COLUMN bond.cb_basic.value_date IS '起息日期';
COMMENT ON COLUMN bond.cb_basic.maturity_date IS '到期日期';
COMMENT ON COLUMN bond.cb_basic.list_date IS '上市日期';
COMMENT ON COLUMN bond.cb_basic.delist_date IS '摘牌日';
COMMENT ON COLUMN bond.cb_basic.exchange IS '上市地点';
COMMENT ON COLUMN bond.cb_basic.conv_start_date IS '转股起始日';
COMMENT ON COLUMN bond.cb_basic.conv_end_date IS '转股截止日';
COMMENT ON COLUMN bond.cb_basic.conv_stop_date IS '停止转股日(提前到期)';
COMMENT ON COLUMN bond.cb_basic.rate_type IS '利率类型';
COMMENT ON COLUMN bond.cb_basic.coupon_rate IS '票面利率（%）';
COMMENT ON COLUMN bond.cb_basic.add_rate IS '补偿利率（%）';
COMMENT ON COLUMN bond.cb_basic.pay_per_year IS '年付息次数';
COMMENT ON COLUMN bond.cb_basic.rate_clause IS '利率说明';
COMMENT ON COLUMN bond.cb_basic.first_conv_price IS '初始转股价';
COMMENT ON COLUMN bond.cb_basic.conv_price IS '最新转股价';
COMMENT ON COLUMN bond.cb_basic.conv_clause IS '转股条款';
COMMENT ON COLUMN bond.cb_basic.put_clause IS '赎回条款';
COMMENT ON COLUMN bond.cb_basic.maturity_put_price IS '到期赎回价格(含税)';
COMMENT ON COLUMN bond.cb_basic.call_clause IS '回售条款';
COMMENT ON COLUMN bond.cb_basic.reset_clause IS '特别向下修正条款';
COMMENT ON COLUMN bond.cb_basic.guarantor IS '担保人';
COMMENT ON COLUMN bond.cb_basic.guarantee_type IS '担保方式';
COMMENT ON COLUMN bond.cb_basic.issue_rating IS '发行信用等级';
COMMENT ON COLUMN bond.cb_basic.newest_rating IS '最新信用等级';
COMMENT ON COLUMN bond.cb_basic.rating_comp IS '最新评级机构';
COMMENT ON COLUMN bond.cb_basic.update_time IS '更新时间';
-- ============================================
-- 4. 创建索引
-- ============================================
-- 正股代码索引
CREATE INDEX idx_cb_basic_stk_code ON bond.cb_basic(stk_code);
-- 上市地点索引
CREATE INDEX idx_cb_basic_exchange ON bond.cb_basic(exchange);
-- 上市日期索引
CREATE INDEX idx_cb_basic_list_date ON bond.cb_basic(list_date);
-- 到期日期索引
CREATE INDEX idx_cb_basic_maturity_date ON bond.cb_basic(maturity_date);
-- 更新时间索引
CREATE INDEX idx_cb_basic_update_time ON bond.cb_basic(update_time);