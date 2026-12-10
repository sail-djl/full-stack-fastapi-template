-- ============================================
-- Tushare Pro 股票回购表
-- 对应 API: repurchase
-- 数据库: PostgreSQL
-- ============================================
CREATE TABLE stock.repurchase (
    id BIGSERIAL,
    ts_code VARCHAR(20) NOT NULL,
    ann_date DATE NOT NULL,
    -- 公告日期
    end_date DATE,
    -- 截止日期
    proc VARCHAR(50),
    -- 进度（进行中/完成等）
    exp_date DATE,
    -- 预计完成日期
    vol NUMERIC(20, 2),
    -- 回购股数（万股）
    amount NUMERIC(20, 2),
    -- 回购金额（万元）
    high_limit NUMERIC(12, 4),
    -- 回购价格上限
    low_limit NUMERIC(12, 4),
    -- 回购价格下限
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (ts_code, ann_date),
    FOREIGN KEY (ts_code) REFERENCES stock.stock_basic(ts_code)
);
COMMENT ON TABLE stock.repurchase IS '股票回购表 - 对应 Tushare Pro repurchase 接口';
COMMENT ON COLUMN stock.repurchase.ts_code IS 'TS股票代码，关联 stock.stock_basic';
COMMENT ON COLUMN stock.repurchase.ann_date IS '公告日期';
COMMENT ON COLUMN stock.repurchase.end_date IS '截止日期';
COMMENT ON COLUMN stock.repurchase.proc IS '进度（进行中/完成等）';
COMMENT ON COLUMN stock.repurchase.exp_date IS '预计完成日期';
COMMENT ON COLUMN stock.repurchase.vol IS '回购股数（万股）';
COMMENT ON COLUMN stock.repurchase.amount IS '回购金额（万元）';
COMMENT ON COLUMN stock.repurchase.high_limit IS '回购价格上限';
COMMENT ON COLUMN stock.repurchase.low_limit IS '回购价格下限';
CREATE INDEX idx_repurchase_ts_code ON stock.repurchase(ts_code);
CREATE INDEX idx_repurchase_ann_date ON stock.repurchase(ann_date);
CREATE INDEX idx_repurchase_proc ON stock.repurchase(proc);

