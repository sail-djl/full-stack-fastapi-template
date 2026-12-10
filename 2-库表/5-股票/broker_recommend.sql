-- ============================================
-- Tushare Pro 券商每月荐股表
-- 对应 API: broker_recommend
-- 数据库: PostgreSQL
-- ============================================
CREATE TABLE stock.broker_recommend (
    id BIGSERIAL,
    month VARCHAR(6) NOT NULL,
    -- 月度（YYYYMM）
    broker VARCHAR(100) NOT NULL,
    -- 券商
    ts_code VARCHAR(20) NOT NULL,
    -- TS股票代码
    name VARCHAR(100),
    -- 股票简称
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (month, broker, ts_code),
    FOREIGN KEY (ts_code) REFERENCES stock.stock_basic(ts_code)
);
COMMENT ON TABLE stock.broker_recommend IS '券商每月荐股表 - 对应 Tushare Pro broker_recommend 接口';
COMMENT ON COLUMN stock.broker_recommend.month IS '月度（YYYYMM格式）';
COMMENT ON COLUMN stock.broker_recommend.broker IS '券商名称';
COMMENT ON COLUMN stock.broker_recommend.ts_code IS 'TS股票代码，关联 stock.stock_basic';
COMMENT ON COLUMN stock.broker_recommend.name IS '股票简称';
CREATE INDEX idx_broker_recommend_month ON stock.broker_recommend(month);
CREATE INDEX idx_broker_recommend_broker ON stock.broker_recommend(broker);
CREATE INDEX idx_broker_recommend_ts_code ON stock.broker_recommend(ts_code);

