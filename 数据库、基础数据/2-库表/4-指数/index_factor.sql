-- ============================================
-- Tushare Pro 指数技术因子表（专业版）
-- 对应 API: idx_factor_pro
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建指数技术因子表
-- ============================================
CREATE TABLE index.index_factor (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段（复合主键）
    ts_code VARCHAR(20) NOT NULL,
    -- TS指数代码（大盘指数 申万指数 中信指数）
    trade_date DATE NOT NULL,
    -- 交易日期
    -- 基础行情数据
    open NUMERIC(12, 4),
    -- 开盘价
    high NUMERIC(12, 4),
    -- 最高价
    low NUMERIC(12, 4),
    -- 最低价
    close NUMERIC(12, 4),
    -- 收盘价
    pre_close NUMERIC(12, 4),
    -- 昨收价
    change NUMERIC(12, 4),
    -- 涨跌额
    pct_change NUMERIC(8, 4),
    -- 涨跌幅（未复权）
    vol NUMERIC(20, 2),
    -- 成交量（手）
    amount NUMERIC(20, 2),
    -- 成交额（千元）
    -- ASI指标
    asi_bfq NUMERIC(12, 4),
    -- 振动升降指标-OPEN, CLOSE, HIGH, LOW, M1=26, M2=10
    asit_bfq NUMERIC(12, 4),
    -- 振动升降指标-OPEN, CLOSE, HIGH, LOW, M1=26, M2=10
    -- ATR指标
    atr_bfq NUMERIC(12, 4),
    -- 真实波动N日平均值-CLOSE, HIGH, LOW, N=20
    -- BBI指标
    bbi_bfq NUMERIC(12, 4),
    -- BBI多空指标-CLOSE, M1=3, M2=6, M3=12, M4=20
    -- BIAS指标
    bias1_bfq NUMERIC(12, 4),
    -- BIAS乖离率-CLOSE, L1=6, L2=12, L3=24
    bias2_bfq NUMERIC(12, 4),
    -- BIAS乖离率-CLOSE, L1=6, L2=12, L3=24
    bias3_bfq NUMERIC(12, 4),
    -- BIAS乖离率-CLOSE, L1=6, L2=12, L3=24
    -- BOLL指标
    boll_lower_bfq NUMERIC(12, 4),
    -- BOLL指标，布林带-CLOSE, N=20, P=2
    boll_mid_bfq NUMERIC(12, 4),
    -- BOLL指标，布林带-CLOSE, N=20, P=2
    boll_upper_bfq NUMERIC(12, 4),
    -- BOLL指标，布林带-CLOSE, N=20, P=2
    -- BRAR指标
    brar_ar_bfq NUMERIC(12, 4),
    -- BRAR情绪指标-OPEN, CLOSE, HIGH, LOW, M1=26
    brar_br_bfq NUMERIC(12, 4),
    -- BRAR情绪指标-OPEN, CLOSE, HIGH, LOW, M1=26
    -- CCI指标
    cci_bfq NUMERIC(12, 4),
    -- 顺势指标又叫CCI指标-CLOSE, HIGH, LOW, N=14
    -- CR指标
    cr_bfq NUMERIC(12, 4),
    -- CR价格动量指标-CLOSE, HIGH, LOW, N=20
    -- DFMA指标
    dfma_dif_bfq NUMERIC(12, 4),
    -- 平行线差指标-CLOSE, N1=10, N2=50, M=10
    dfma_difma_bfq NUMERIC(12, 4),
    -- 平行线差指标-CLOSE, N1=10, N2=50, M=10
    -- DMI指标
    dmi_adx_bfq NUMERIC(12, 4),
    -- 动向指标-CLOSE, HIGH, LOW, M1=14, M2=6
    dmi_adxr_bfq NUMERIC(12, 4),
    -- 动向指标-CLOSE, HIGH, LOW, M1=14, M2=6
    dmi_mdi_bfq NUMERIC(12, 4),
    -- 动向指标-CLOSE, HIGH, LOW, M1=14, M2=6
    dmi_pdi_bfq NUMERIC(12, 4),
    -- 动向指标-CLOSE, HIGH, LOW, M1=14, M2=6
    -- 连涨连跌天数
    downdays NUMERIC(5, 0),
    -- 连跌天数
    updays NUMERIC(5, 0),
    -- 连涨天数
    -- DPO指标
    dpo_bfq NUMERIC(12, 4),
    -- 区间震荡线-CLOSE, M1=20, M2=10, M3=6
    madpo_bfq NUMERIC(12, 4),
    -- 区间震荡线-CLOSE, M1=20, M2=10, M3=6
    -- EMA指标
    ema_bfq_5 NUMERIC(12, 4),
    -- 指数移动平均-N=5
    ema_bfq_10 NUMERIC(12, 4),
    -- 指数移动平均-N=10
    ema_bfq_20 NUMERIC(12, 4),
    -- 指数移动平均-N=20
    ema_bfq_30 NUMERIC(12, 4),
    -- 指数移动平均-N=30
    ema_bfq_60 NUMERIC(12, 4),
    -- 指数移动平均-N=60
    ema_bfq_90 NUMERIC(12, 4),
    -- 指数移动平均-N=90
    ema_bfq_250 NUMERIC(12, 4),
    -- 指数移动平均-N=250
    -- EMV指标
    emv_bfq NUMERIC(12, 4),
    -- 简易波动指标-HIGH, LOW, VOL, N=14, M=9
    maemv_bfq NUMERIC(12, 4),
    -- 简易波动指标-HIGH, LOW, VOL, N=14, M=9
    -- EXPMA指标
    expma_12_bfq NUMERIC(12, 4),
    -- EMA指数平均数指标-CLOSE, N1=12, N2=50
    expma_50_bfq NUMERIC(12, 4),
    -- EMA指数平均数指标-CLOSE, N1=12, N2=50
    -- KDJ指标
    kdj_bfq NUMERIC(12, 4),
    -- KDJ指标-CLOSE, HIGH, LOW, N=9, M1=3, M2=3
    kdj_d_bfq NUMERIC(12, 4),
    -- KDJ指标-CLOSE, HIGH, LOW, N=9, M1=3, M2=3
    kdj_k_bfq NUMERIC(12, 4),
    -- KDJ指标-CLOSE, HIGH, LOW, N=9, M1=3, M2=3
    -- KTN指标
    ktn_down_bfq NUMERIC(12, 4),
    -- 肯特纳交易通道, N选20日，ATR选10日-CLOSE, HIGH, LOW, N=20, M=10
    ktn_mid_bfq NUMERIC(12, 4),
    -- 肯特纳交易通道, N选20日，ATR选10日-CLOSE, HIGH, LOW, N=20, M=10
    ktn_upper_bfq NUMERIC(12, 4),
    -- 肯特纳交易通道, N选20日，ATR选10日-CLOSE, HIGH, LOW, N=20, M=10
    -- 周期天数
    lowdays NUMERIC(5, 0),
    -- LOWRANGE(LOW)表示当前最低价是近多少周期内最低价的最小值
    topdays NUMERIC(5, 0),
    -- TOPRANGE(HIGH)表示当前最高价是近多少周期内最高价的最大值
    -- MA指标
    ma_bfq_5 NUMERIC(12, 4),
    -- 简单移动平均-N=5
    ma_bfq_10 NUMERIC(12, 4),
    -- 简单移动平均-N=10
    ma_bfq_20 NUMERIC(12, 4),
    -- 简单移动平均-N=20
    ma_bfq_30 NUMERIC(12, 4),
    -- 简单移动平均-N=30
    ma_bfq_60 NUMERIC(12, 4),
    -- 简单移动平均-N=60
    ma_bfq_90 NUMERIC(12, 4),
    -- 简单移动平均-N=90
    ma_bfq_250 NUMERIC(12, 4),
    -- 简单移动平均-N=250
    -- MACD指标
    macd_bfq NUMERIC(12, 4),
    -- MACD指标-CLOSE, SHORT=12, LONG=26, M=9
    macd_dea_bfq NUMERIC(12, 4),
    -- MACD指标-CLOSE, SHORT=12, LONG=26, M=9
    macd_dif_bfq NUMERIC(12, 4),
    -- MACD指标-CLOSE, SHORT=12, LONG=26, M=9
    -- MASS指标
    mass_bfq NUMERIC(12, 4),
    -- 梅斯线-HIGH, LOW, N1=9, N2=25, M=6
    ma_mass_bfq NUMERIC(12, 4),
    -- 梅斯线-HIGH, LOW, N1=9, N2=25, M=6
    -- MFI指标
    mfi_bfq NUMERIC(12, 4),
    -- MFI指标是成交量的RSI指标-CLOSE, HIGH, LOW, VOL, N=14
    -- MTM指标
    mtm_bfq NUMERIC(12, 4),
    -- 动量指标-CLOSE, N=12, M=6
    mtmma_bfq NUMERIC(12, 4),
    -- 动量指标-CLOSE, N=12, M=6
    -- OBV指标
    obv_bfq NUMERIC(20, 2),
    -- 能量潮指标-CLOSE, VOL
    -- PSY指标
    psy_bfq NUMERIC(12, 4),
    -- 投资者对股市涨跌产生心理波动的情绪指标-CLOSE, N=12, M=6
    psyma_bfq NUMERIC(12, 4),
    -- 投资者对股市涨跌产生心理波动的情绪指标-CLOSE, N=12, M=6
    -- ROC指标
    roc_bfq NUMERIC(12, 4),
    -- 变动率指标-CLOSE, N=12, M=6
    maroc_bfq NUMERIC(12, 4),
    -- 变动率指标-CLOSE, N=12, M=6
    -- RSI指标
    rsi_bfq_6 NUMERIC(12, 4),
    -- RSI指标-CLOSE, N=6
    rsi_bfq_12 NUMERIC(12, 4),
    -- RSI指标-CLOSE, N=12
    rsi_bfq_24 NUMERIC(12, 4),
    -- RSI指标-CLOSE, N=24
    -- TAQ指标
    taq_down_bfq NUMERIC(12, 4),
    -- 唐安奇通道(海龟)交易指标-HIGH, LOW, 20
    taq_mid_bfq NUMERIC(12, 4),
    -- 唐安奇通道(海龟)交易指标-HIGH, LOW, 20
    taq_up_bfq NUMERIC(12, 4),
    -- 唐安奇通道(海龟)交易指标-HIGH, LOW, 20
    -- TRIX指标
    trix_bfq NUMERIC(12, 4),
    -- 三重指数平滑平均线-CLOSE, M1=12, M2=20
    trma_bfq NUMERIC(12, 4),
    -- 三重指数平滑平均线-CLOSE, M1=12, M2=20
    -- VR指标
    vr_bfq NUMERIC(12, 4),
    -- VR容量比率-CLOSE, VOL, M1=26
    -- WR指标
    wr_bfq NUMERIC(12, 4),
    -- W&R 威廉指标-CLOSE, HIGH, LOW, N=10, N1=6
    wr1_bfq NUMERIC(12, 4),
    -- W&R 威廉指标-CLOSE, HIGH, LOW, N=10, N1=6
    -- XSII指标
    xsii_td1_bfq NUMERIC(12, 4),
    -- 薛斯通道II-CLOSE, HIGH, LOW, N=102, M=7
    xsii_td2_bfq NUMERIC(12, 4),
    -- 薛斯通道II-CLOSE, HIGH, LOW, N=102, M=7
    xsii_td3_bfq NUMERIC(12, 4),
    -- 薛斯通道II-CLOSE, HIGH, LOW, N=102, M=7
    xsii_td4_bfq NUMERIC(12, 4),
    -- 薛斯通道II-CLOSE, HIGH, LOW, N=102, M=7
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    PRIMARY KEY (ts_code, trade_date)
) PARTITION BY RANGE (trade_date);

-- ============================================
-- 2. 创建分区（按年分区）
-- 数据追溯起点：2015年1月1日
-- ============================================
-- 2015年分区（数据追溯起点）
CREATE TABLE index.index_factor_2015 PARTITION OF index.index_factor FOR
VALUES
FROM ('2015-01-01') TO ('2016-01-01');

-- 2016年分区
CREATE TABLE index.index_factor_2016 PARTITION OF index.index_factor FOR
VALUES
FROM ('2016-01-01') TO ('2017-01-01');

-- 2017年分区
CREATE TABLE index.index_factor_2017 PARTITION OF index.index_factor FOR
VALUES
FROM ('2017-01-01') TO ('2018-01-01');

-- 2018年分区
CREATE TABLE index.index_factor_2018 PARTITION OF index.index_factor FOR
VALUES
FROM ('2018-01-01') TO ('2019-01-01');

-- 2019年分区
CREATE TABLE index.index_factor_2019 PARTITION OF index.index_factor FOR
VALUES
FROM ('2019-01-01') TO ('2020-01-01');

-- 2020年分区
CREATE TABLE index.index_factor_2020 PARTITION OF index.index_factor FOR
VALUES
FROM ('2020-01-01') TO ('2021-01-01');

-- 2021年分区
CREATE TABLE index.index_factor_2021 PARTITION OF index.index_factor FOR
VALUES
FROM ('2021-01-01') TO ('2022-01-01');

-- 2022年分区
CREATE TABLE index.index_factor_2022 PARTITION OF index.index_factor FOR
VALUES
FROM ('2022-01-01') TO ('2023-01-01');

-- 2023年分区
CREATE TABLE index.index_factor_2023 PARTITION OF index.index_factor FOR
VALUES
FROM ('2023-01-01') TO ('2024-01-01');

-- 2024年分区
CREATE TABLE index.index_factor_2024 PARTITION OF index.index_factor FOR
VALUES
FROM ('2024-01-01') TO ('2025-01-01');

-- 2025年分区
CREATE TABLE index.index_factor_2025 PARTITION OF index.index_factor FOR
VALUES
FROM ('2025-01-01') TO ('2026-01-01');

-- 2026年分区
CREATE TABLE index.index_factor_2026 PARTITION OF index.index_factor FOR
VALUES
FROM ('2026-01-01') TO ('2027-01-01');

-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE index.index_factor IS '指数技术因子表（专业版） - 对应 Tushare Pro idx_factor_pro 接口';
COMMENT ON COLUMN index.index_factor.ts_code IS 'TS指数代码（大盘指数 申万指数 中信指数）';
COMMENT ON COLUMN index.index_factor.trade_date IS '交易日期';
COMMENT ON COLUMN index.index_factor.pct_change IS '涨跌幅（未复权，如果是复权请用通用行情接口）';

-- ============================================
-- 4. 索引设计
-- ============================================
-- 交易日期索引（用于时间范围查询）
CREATE INDEX idx_index_factor_date ON index.index_factor(trade_date DESC);
-- 指数代码索引（用于按指数查询）
CREATE INDEX idx_index_factor_code ON index.index_factor(ts_code);

-- ============================================
-- 5. 使用示例查询
-- ============================================
/*
 -- 查询指定指数的技术因子数据
 SELECT ts_code, trade_date, close, macd_bfq, macd_dif_bfq, macd_dea_bfq, rsi_bfq_12, kdj_k_bfq
 FROM index.index_factor 
 WHERE ts_code = '000001.SH'
 ORDER BY trade_date DESC
 LIMIT 100;
 
 -- 查询指定指数在日期范围内的技术因子
 SELECT ts_code, trade_date, close, ma_bfq_5, ma_bfq_10, ma_bfq_20, ma_bfq_60, boll_upper_bfq, boll_mid_bfq, boll_lower_bfq
 FROM index.index_factor
 WHERE ts_code = '000001.SH'
 AND trade_date >= '2024-01-01'
 AND trade_date <= '2024-12-31'
 ORDER BY trade_date DESC;
 
 -- 查询多个指数的最新技术因子
 SELECT f.ts_code, f.trade_date, f.close, f.macd_bfq, f.rsi_bfq_12, f.kdj_k_bfq
 FROM index.index_factor f
 WHERE f.trade_date = (
 SELECT MAX(trade_date) 
 FROM index.index_factor 
 WHERE ts_code = f.ts_code
 )
 ORDER BY f.ts_code;
 */

-- ============================================
-- 6. 数据字典说明
-- ============================================
/*
 字段映射表（Tushare API → PostgreSQL）：
 
 所有字段均以 _bfq 结尾，表示不复权数据。
 技术因子包括：
 - 基础行情：open, high, low, close, pre_close, change, pct_change, vol, amount
 - ASI指标：asi_bfq, asit_bfq
 - ATR指标：atr_bfq
 - BBI指标：bbi_bfq
 - BIAS指标：bias1_bfq, bias2_bfq, bias3_bfq
 - BOLL指标：boll_lower_bfq, boll_mid_bfq, boll_upper_bfq
 - BRAR指标：brar_ar_bfq, brar_br_bfq
 - CCI指标：cci_bfq
 - CR指标：cr_bfq
 - DFMA指标：dfma_dif_bfq, dfma_difma_bfq
 - DMI指标：dmi_adx_bfq, dmi_adxr_bfq, dmi_mdi_bfq, dmi_pdi_bfq
 - 连涨连跌：downdays, updays
 - DPO指标：dpo_bfq, madpo_bfq
 - EMA指标：ema_bfq_5, ema_bfq_10, ema_bfq_20, ema_bfq_30, ema_bfq_60, ema_bfq_90, ema_bfq_250
 - EMV指标：emv_bfq, maemv_bfq
 - EXPMA指标：expma_12_bfq, expma_50_bfq
 - KDJ指标：kdj_bfq, kdj_d_bfq, kdj_k_bfq
 - KTN指标：ktn_down_bfq, ktn_mid_bfq, ktn_upper_bfq
 - 周期天数：lowdays, topdays
 - MA指标：ma_bfq_5, ma_bfq_10, ma_bfq_20, ma_bfq_30, ma_bfq_60, ma_bfq_90, ma_bfq_250
 - MACD指标：macd_bfq, macd_dea_bfq, macd_dif_bfq
 - MASS指标：mass_bfq, ma_mass_bfq
 - MFI指标：mfi_bfq
 - MTM指标：mtm_bfq, mtmma_bfq
 - OBV指标：obv_bfq
 - PSY指标：psy_bfq, psyma_bfq
 - ROC指标：roc_bfq, maroc_bfq
 - RSI指标：rsi_bfq_6, rsi_bfq_12, rsi_bfq_24
 - TAQ指标：taq_down_bfq, taq_mid_bfq, taq_up_bfq
 - TRIX指标：trix_bfq, trma_bfq
 - VR指标：vr_bfq
 - WR指标：wr_bfq, wr1_bfq
 - XSII指标：xsii_td1_bfq, xsii_td2_bfq, xsii_td3_bfq, xsii_td4_bfq
 
 数据特点：
 - 时间序列数据，数据量非常大
 - 使用分区表按年份分区，提高查询性能
 - 复合主键 (ts_code, trade_date) 确保唯一性
 - 数据追溯起点：2015年1月1日
 - 包含大量技术指标，用于跟踪指数当前走势情况
 - 数据由Tushare社区自产，覆盖全历史
 - 指数包括大盘指数、申万行业指数、中信指数
 
 注意事项：
 - 单次最大 8000 行
 - 5000 积分每分钟可以请求 30 次，8000 积分以上每分钟 500 次
 - 可以通过 ts_code 参数指定指数代码
 - 可以通过 trade_date 参数获取指定日期的所有指数技术因子数据
 - 可以通过 start_date 和 end_date 参数指定日期范围
 - 输出参数 _bfq 表示不复权，如果是复权请用通用行情接口
 - 如需要特殊参数或者更多因子可以联系管理员评估
 */






