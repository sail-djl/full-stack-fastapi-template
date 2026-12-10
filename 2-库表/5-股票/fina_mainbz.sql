-- ============================================
-- Tushare Pro 主营业务构成表
-- 对应 API: fina_mainbz
-- 数据库: PostgreSQL
-- ============================================
DROP TABLE IF EXISTS stock.fina_mainbz;
CREATE TABLE stock.fina_mainbz (
    id BIGSERIAL,
    ts_code VARCHAR(20) NOT NULL,
    end_date DATE NOT NULL,
    bz_item VARCHAR(200) NOT NULL,
    -- 主营业务来源
    bz_sales NUMERIC(20, 2),
    -- 主营业务收入(元)
    bz_profit NUMERIC(20, 2),
    -- 主营业务利润(元)
    bz_cost NUMERIC(20, 2),
    -- 主营业务成本(元)
    curr_type VARCHAR(10),
    -- 货币代码
    update_flag VARCHAR(10),
    -- 是否更新
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (ts_code, end_date, bz_item),
    FOREIGN KEY (ts_code) REFERENCES stock.stock_basic(ts_code)
);
COMMENT ON TABLE stock.fina_mainbz IS '主营业务构成表 - 对应 Tushare Pro fina_mainbz 接口';
COMMENT ON COLUMN stock.fina_mainbz.ts_code IS 'TS股票代码，关联 stock.stock_basic';
COMMENT ON COLUMN stock.fina_mainbz.end_date IS '报告期（季度末日期）';
COMMENT ON COLUMN stock.fina_mainbz.bz_item IS '主营业务来源';
COMMENT ON COLUMN stock.fina_mainbz.bz_sales IS '主营业务收入(元)';
COMMENT ON COLUMN stock.fina_mainbz.bz_profit IS '主营业务利润(元)';
COMMENT ON COLUMN stock.fina_mainbz.bz_cost IS '主营业务成本(元)';
CREATE INDEX idx_fina_mainbz_ts_code ON stock.fina_mainbz(ts_code);
CREATE INDEX idx_fina_mainbz_end_date ON stock.fina_mainbz(end_date);