-- ============================================
-- Tushare Pro 期货交易日历表
-- 对应 API: trade_cal
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建期货交易日历表
-- ============================================
CREATE TABLE futures.trade_cal (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段（复合主键）
    exchange VARCHAR(10) NOT NULL,
    -- 交易所（SHFE-上期所 DCE-大商所 CFFEX-中金所 CZCE-郑商所 INE-上海国际能源交易所 GFEX-广州期货交易所）
    cal_date DATE NOT NULL,
    -- 日历日期
    -- 交易状态
    is_open SMALLINT NOT NULL,
    -- 是否交易 0休市 1交易
    -- 其他信息
    pretrade_date DATE,
    -- 上一个交易日
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    PRIMARY KEY (exchange, cal_date)
);
-- ============================================
-- 2. 表注释
-- ============================================
COMMENT ON TABLE futures.trade_cal IS '期货交易日历表 - 对应 Tushare Pro trade_cal 接口';
COMMENT ON COLUMN futures.trade_cal.id IS '自增ID';
COMMENT ON COLUMN futures.trade_cal.exchange IS '交易所：SHFE-上期所 DCE-大商所 CFFEX-中金所 CZCE-郑商所 INE-上海国际能源交易所 GFEX-广州期货交易所';
COMMENT ON COLUMN futures.trade_cal.cal_date IS '日历日期，主键';
COMMENT ON COLUMN futures.trade_cal.is_open IS '是否交易 0休市 1交易';
COMMENT ON COLUMN futures.trade_cal.pretrade_date IS '上一个交易日';
-- ============================================
-- 3. 索引设计
-- ============================================
-- 交易日期索引（用于时间范围查询）
CREATE INDEX idx_trade_cal_date ON futures.trade_cal(cal_date DESC);
-- 交易所索引（用于按交易所筛选）
CREATE INDEX idx_trade_cal_exchange ON futures.trade_cal(exchange);
-- 交易状态索引（用于筛选交易日）
CREATE INDEX idx_trade_cal_is_open ON futures.trade_cal(is_open);
-- 复合索引（交易所+日期+交易状态）
CREATE INDEX idx_trade_cal_exchange_date_open ON futures.trade_cal(exchange, cal_date DESC, is_open);
-- ============================================
-- 4. 使用示例查询
-- ============================================
/*
 -- 查询大商所指定日期范围的交易日历
 SELECT exchange, cal_date, is_open, pretrade_date
 FROM futures.trade_cal 
 WHERE exchange = 'DCE'
 AND cal_date >= '2018-01-01'
 AND cal_date <= '2018-12-31'
 ORDER BY cal_date;
 
 -- 查询所有交易所的交易日
 SELECT exchange, cal_date, is_open
 FROM futures.trade_cal 
 WHERE is_open = 1
 AND cal_date >= '2024-01-01'
 AND cal_date <= '2024-12-31'
 ORDER BY exchange, cal_date;
 
 -- 查询指定交易所的交易日数量统计
 SELECT 
 exchange,
 COUNT(*) as total_days,
 SUM(CASE WHEN is_open = 1 THEN 1 ELSE 0 END) as trading_days,
 SUM(CASE WHEN is_open = 0 THEN 1 ELSE 0 END) as non_trading_days
 FROM futures.trade_cal
 WHERE cal_date >= '2024-01-01'
 AND cal_date <= '2024-12-31'
 GROUP BY exchange;
 
 -- 查询指定日期所有交易所的交易状态
 SELECT exchange, cal_date, is_open, pretrade_date
 FROM futures.trade_cal
 WHERE cal_date = '2024-12-31'
 ORDER BY exchange;
 
 -- 查询指定交易所的下一个交易日
 SELECT cal_date, is_open, pretrade_date
 FROM futures.trade_cal
 WHERE exchange = 'DCE'
 AND cal_date > CURRENT_DATE
 AND is_open = 1
 ORDER BY cal_date
 LIMIT 1;
 */
-- ============================================
-- 5. 数据字典说明
-- ============================================
/*
 字段映射表（Tushare API → PostgreSQL）：
 
 | Tushare 字段 | PostgreSQL 字段 | 类型 | 说明 |
 |-------------|----------------|------|------|
 | exchange | exchange | VARCHAR(10) | 主键，交易所 |
 | cal_date | cal_date | DATE | 主键，日历日期（字符串转日期） |
 | is_open | is_open | SMALLINT | 是否交易 0休市 1交易 |
 | pretrade_date | pretrade_date | DATE | 上一个交易日（字符串转日期） |
 
 交易所代码说明：
 - SHFE: 上期所（上海期货交易所）
 - DCE: 大商所（大连商品交易所）
 - CFFEX: 中金所（中国金融期货交易所）
 - CZCE: 郑商所（郑州商品交易所）
 - INE: 上海国际能源交易所
 - GFEX: 广州期货交易所
 
 交易状态说明：
 - 0: 休市
 - 1: 交易
 
 注意事项：
 - 需2000积分才可以提取数据
 - 可以通过 exchange、start_date、end_date、is_open 等参数筛选
 - 不同交易所的交易日历可能略有不同
 */