-- ============================================
-- Tushare Pro 财报披露日期表
-- 对应 API: disclosure_date
-- 数据库: PostgreSQL
-- ============================================
CREATE TABLE stock.disclosure_date (
    id BIGSERIAL,
    ts_code VARCHAR(20) NOT NULL,
    end_date DATE NOT NULL,
    -- 报告期（季度末日期）
    ann_date DATE,
    -- 最新披露公告日
    pre_date DATE,
    -- 预计披露日期
    actual_date DATE,
    -- 实际披露日期
    modify_date DATE,
    -- 披露日期修正记录
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (ts_code, end_date),
    FOREIGN KEY (ts_code) REFERENCES stock.stock_basic(ts_code)
);
COMMENT ON TABLE stock.disclosure_date IS '财报披露日期表 - 对应 Tushare Pro disclosure_date 接口';
COMMENT ON COLUMN stock.disclosure_date.ts_code IS 'TS股票代码，关联 stock.stock_basic';
COMMENT ON COLUMN stock.disclosure_date.end_date IS '报告期（季度末日期）';
COMMENT ON COLUMN stock.disclosure_date.ann_date IS '最新披露公告日';
COMMENT ON COLUMN stock.disclosure_date.pre_date IS '预计披露日期';
COMMENT ON COLUMN stock.disclosure_date.actual_date IS '实际披露日期';
COMMENT ON COLUMN stock.disclosure_date.modify_date IS '披露日期修正记录';
CREATE INDEX idx_disclosure_date_ts_code ON stock.disclosure_date(ts_code);
CREATE INDEX idx_disclosure_date_end_date ON stock.disclosure_date(end_date);
CREATE INDEX idx_disclosure_date_pre_date ON stock.disclosure_date(pre_date);

