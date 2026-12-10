-- ============================================
-- Tushare Pro 股东增减持表
-- 对应 API: stk_holdertrade
-- 数据库: PostgreSQL
-- ============================================
CREATE TABLE stock.stk_holdertrade (
    id BIGSERIAL,
    ts_code VARCHAR(20) NOT NULL,
    ann_date DATE NOT NULL,
    holder_name VARCHAR(200) NOT NULL,
    -- 股东名称
    holder_type VARCHAR(1),
    -- 股东类型（G高管/P个人/C公司）
    in_de VARCHAR(2),
    -- 类型（IN增持/DE减持）
    change_vol NUMERIC(20, 2),
    -- 变动数量
    change_ratio NUMERIC(8, 4),
    -- 占流通比例（%）
    after_share NUMERIC(20, 2),
    -- 变动后持股
    after_ratio NUMERIC(8, 4),
    -- 变动后占流通比例（%）
    avg_price NUMERIC(12, 4),
    -- 平均价格
    total_share NUMERIC(20, 2),
    -- 持股总数
    begin_date DATE,
    -- 增减持开始日期
    close_date DATE,
    -- 增减持结束日期
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (ts_code, ann_date, holder_name, in_de),
    FOREIGN KEY (ts_code) REFERENCES stock.stock_basic(ts_code)
);
COMMENT ON TABLE stock.stk_holdertrade IS '股东增减持表 - 对应 Tushare Pro stk_holdertrade 接口';
COMMENT ON COLUMN stock.stk_holdertrade.ts_code IS 'TS股票代码，关联 stock.stock_basic';
COMMENT ON COLUMN stock.stk_holdertrade.ann_date IS '公告日期';
COMMENT ON COLUMN stock.stk_holdertrade.holder_name IS '股东名称';
COMMENT ON COLUMN stock.stk_holdertrade.holder_type IS '股东类型：G-高管/P-个人/C-公司';
COMMENT ON COLUMN stock.stk_holdertrade.in_de IS '类型：IN-增持/DE-减持';
COMMENT ON COLUMN stock.stk_holdertrade.change_vol IS '变动数量';
COMMENT ON COLUMN stock.stk_holdertrade.change_ratio IS '占流通比例（%）';
COMMENT ON COLUMN stock.stk_holdertrade.after_share IS '变动后持股';
COMMENT ON COLUMN stock.stk_holdertrade.after_ratio IS '变动后占流通比例（%）';
COMMENT ON COLUMN stock.stk_holdertrade.avg_price IS '平均价格';
COMMENT ON COLUMN stock.stk_holdertrade.total_share IS '持股总数';
COMMENT ON COLUMN stock.stk_holdertrade.begin_date IS '增减持开始日期';
COMMENT ON COLUMN stock.stk_holdertrade.close_date IS '增减持结束日期';
CREATE INDEX idx_stk_holdertrade_ts_code ON stock.stk_holdertrade(ts_code);
CREATE INDEX idx_stk_holdertrade_ann_date ON stock.stk_holdertrade(ann_date);
CREATE INDEX idx_stk_holdertrade_in_de ON stock.stk_holdertrade(in_de);
CREATE INDEX idx_stk_holdertrade_holder_type ON stock.stk_holdertrade(holder_type);

