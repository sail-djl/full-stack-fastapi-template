-- ============================================
-- Tushare Pro 场内基金技术因子(专业版)表
-- 对应 API: fund_factor_pro
-- 数据库: PostgreSQL
-- ============================================

-- ============================================
-- 1. 创建表结构
-- ============================================
CREATE TABLE fund.fund_factor_pro (
    -- 自增ID
    id BIGSERIAL,
    
    -- 主键字段
    ts_code VARCHAR(20) NOT NULL,    -- 基金代码
    trade_date DATE NOT NULL,        -- 交易日期
    
    -- 基础行情
    open NUMERIC(12, 4),             -- 开盘价
    high NUMERIC(12, 4),             -- 最高价
    low NUMERIC(12, 4),              -- 最低价
    close NUMERIC(12, 4),            -- 收盘价
    pre_close NUMERIC(12, 4),        -- 昨收价
    change NUMERIC(12, 4),           -- 涨跌额
    pct_change NUMERIC(12, 4),       -- 涨跌幅
    vol NUMERIC(20, 4),              -- 成交量 (手)
    amount NUMERIC(20, 4),           -- 成交额 (千元)
    
    -- 振动升降指标 (ASI)
    asi_bfq NUMERIC,                 -- 振动升降指标
    asit_bfq NUMERIC,                -- 振动升降指标
    
    -- 真实波动幅度 (ATR)
    atr_bfq NUMERIC,                 -- 真实波动N日平均值
    
    -- 多空指标 (BBI)
    bbi_bfq NUMERIC,                 -- BBI多空指标
    
    -- 乖离率 (BIAS)
    bias1_bfq NUMERIC,               -- BIAS乖离率
    bias2_bfq NUMERIC,               -- BIAS乖离率
    bias3_bfq NUMERIC,               -- BIAS乖离率
    
    -- 布林带 (BOLL)
    boll_lower_bfq NUMERIC,          -- BOLL下轨
    boll_mid_bfq NUMERIC,            -- BOLL中轨
    boll_upper_bfq NUMERIC,          -- BOLL上轨
    
    -- 情绪指标 (BRAR)
    brar_ar_bfq NUMERIC,             -- AR情绪指标
    brar_br_bfq NUMERIC,             -- BR情绪指标
    
    -- 顺势指标 (CCI)
    cci_bfq NUMERIC,                 -- 顺势指标
    
    -- 价格动量指标 (CR)
    cr_bfq NUMERIC,                  -- CR价格动量指标
    
    -- 平行线差指标 (DMA/DFMA)
    dfma_dif_bfq NUMERIC,            -- 平行线差指标 DIF
    dfma_difma_bfq NUMERIC,          -- 平行线差指标 DIFMA
    
    -- 动向指标 (DMI)
    dmi_adx_bfq NUMERIC,             -- 动向指标 ADX
    dmi_adxr_bfq NUMERIC,            -- 动向指标 ADXR
    dmi_mdi_bfq NUMERIC,             -- 动向指标 MDI
    dmi_pdi_bfq NUMERIC,             -- 动向指标 PDI
    
    -- 连涨连跌
    downdays NUMERIC,                -- 连跌天数
    updays NUMERIC,                  -- 连涨天数
    
    -- 区间震荡线 (DPO)
    dpo_bfq NUMERIC,                 -- 区间震荡线
    madpo_bfq NUMERIC,               -- 区间震荡线 MA
    
    -- 指数移动平均 (EMA)
    ema_bfq_5 NUMERIC,               -- EMA 5日
    ema_bfq_10 NUMERIC,              -- EMA 10日
    ema_bfq_20 NUMERIC,              -- EMA 20日
    ema_bfq_30 NUMERIC,              -- EMA 30日
    ema_bfq_60 NUMERIC,              -- EMA 60日
    ema_bfq_90 NUMERIC,              -- EMA 90日
    ema_bfq_250 NUMERIC,             -- EMA 250日
    
    -- 简易波动指标 (EMV)
    emv_bfq NUMERIC,                 -- 简易波动指标
    maemv_bfq NUMERIC,               -- 简易波动指标 MA
    
    -- EMA指数平均数 (EXPMA)
    expma_12_bfq NUMERIC,            -- EXPMA 12日
    expma_50_bfq NUMERIC,            -- EXPMA 50日
    
    -- 随机指标 (KDJ)
    kdj_bfq NUMERIC,                 -- KDJ指标
    kdj_d_bfq NUMERIC,               -- KDJ D值
    kdj_k_bfq NUMERIC,               -- KDJ K值
    
    -- 肯特纳交易通道 (KTN)
    ktn_down_bfq NUMERIC,            -- 肯特纳下轨
    ktn_mid_bfq NUMERIC,             -- 肯特纳中轨
    ktn_upper_bfq NUMERIC,           -- 肯特纳上轨
    
    -- 极值天数
    lowdays NUMERIC,                 -- 创近多少日新低
    topdays NUMERIC,                 -- 创近多少日新高
    
    -- 简单移动平均 (MA)
    ma_bfq_5 NUMERIC,                -- MA 5日
    ma_bfq_10 NUMERIC,               -- MA 10日
    ma_bfq_20 NUMERIC,               -- MA 20日
    ma_bfq_30 NUMERIC,               -- MA 30日
    ma_bfq_60 NUMERIC,               -- MA 60日
    ma_bfq_90 NUMERIC,               -- MA 90日
    ma_bfq_250 NUMERIC,              -- MA 250日
    
    -- 平滑异同移动平均线 (MACD)
    macd_bfq NUMERIC,                -- MACD指标
    macd_dea_bfq NUMERIC,            -- MACD DEA
    macd_dif_bfq NUMERIC,            -- MACD DIF
    
    -- 梅斯线 (MASS)
    mass_bfq NUMERIC,                -- 梅斯线
    ma_mass_bfq NUMERIC,             -- 梅斯线 MA
    
    -- 资金流量指标 (MFI)
    mfi_bfq NUMERIC,                 -- MFI指标
    
    -- 动量指标 (MTM)
    mtm_bfq NUMERIC,                 -- 动量指标
    mtmma_bfq NUMERIC,               -- 动量指标 MA
    
    -- 能量潮 (OBV)
    obv_bfq NUMERIC,                 -- 能量潮指标
    
    -- 心理线 (PSY)
    psy_bfq NUMERIC,                 -- 心理线
    psyma_bfq NUMERIC,               -- 心理线 MA
    
    -- 变动率 (ROC)
    roc_bfq NUMERIC,                 -- 变动率
    maroc_bfq NUMERIC,               -- 变动率 MA
    
    -- 相对强弱指标 (RSI)
    rsi_bfq_6 NUMERIC,               -- RSI 6日
    rsi_bfq_12 NUMERIC,              -- RSI 12日
    rsi_bfq_24 NUMERIC,              -- RSI 24日
    
    -- 唐安奇通道 (TAQ)
    taq_down_bfq NUMERIC,            -- 唐安奇下轨
    taq_mid_bfq NUMERIC,             -- 唐安奇中轨
    taq_up_bfq NUMERIC,              -- 唐安奇上轨
    
    -- 三重指数平滑平均线 (TRIX)
    trix_bfq NUMERIC,                -- TRIX指标
    trma_bfq NUMERIC,                -- TRIX MA
    
    -- 容量比率 (VR)
    vr_bfq NUMERIC,                  -- VR容量比率
    
    -- 威廉指标 (W&R)
    wr_bfq NUMERIC,                  -- W&R指标
    wr1_bfq NUMERIC,                 -- W&R指标1
    
    -- 薛斯通道 (XSII)
    xsii_td1_bfq NUMERIC,            -- 薛斯通道1
    xsii_td2_bfq NUMERIC,            -- 薛斯通道2
    xsii_td3_bfq NUMERIC,            -- 薛斯通道3
    xsii_td4_bfq NUMERIC,            -- 薛斯通道4
    
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- 更新时间
    
    -- 约束
    PRIMARY KEY (ts_code, trade_date),
    FOREIGN KEY (ts_code) REFERENCES fund.fund_basic(ts_code)
) PARTITION BY RANGE (trade_date);

-- ============================================
-- 2. 创建分区（按年分区，2005年起）
-- ============================================
CREATE TABLE fund.fund_factor_pro_2005 PARTITION OF fund.fund_factor_pro FOR VALUES FROM ('2005-01-01') TO ('2006-01-01');
CREATE TABLE fund.fund_factor_pro_2006 PARTITION OF fund.fund_factor_pro FOR VALUES FROM ('2006-01-01') TO ('2007-01-01');
CREATE TABLE fund.fund_factor_pro_2007 PARTITION OF fund.fund_factor_pro FOR VALUES FROM ('2007-01-01') TO ('2008-01-01');
CREATE TABLE fund.fund_factor_pro_2008 PARTITION OF fund.fund_factor_pro FOR VALUES FROM ('2008-01-01') TO ('2009-01-01');
CREATE TABLE fund.fund_factor_pro_2009 PARTITION OF fund.fund_factor_pro FOR VALUES FROM ('2009-01-01') TO ('2010-01-01');
CREATE TABLE fund.fund_factor_pro_2010 PARTITION OF fund.fund_factor_pro FOR VALUES FROM ('2010-01-01') TO ('2011-01-01');
CREATE TABLE fund.fund_factor_pro_2011 PARTITION OF fund.fund_factor_pro FOR VALUES FROM ('2011-01-01') TO ('2012-01-01');
CREATE TABLE fund.fund_factor_pro_2012 PARTITION OF fund.fund_factor_pro FOR VALUES FROM ('2012-01-01') TO ('2013-01-01');
CREATE TABLE fund.fund_factor_pro_2013 PARTITION OF fund.fund_factor_pro FOR VALUES FROM ('2013-01-01') TO ('2014-01-01');
CREATE TABLE fund.fund_factor_pro_2014 PARTITION OF fund.fund_factor_pro FOR VALUES FROM ('2014-01-01') TO ('2015-01-01');
CREATE TABLE fund.fund_factor_pro_2015 PARTITION OF fund.fund_factor_pro FOR VALUES FROM ('2015-01-01') TO ('2016-01-01');
CREATE TABLE fund.fund_factor_pro_2016 PARTITION OF fund.fund_factor_pro FOR VALUES FROM ('2016-01-01') TO ('2017-01-01');
CREATE TABLE fund.fund_factor_pro_2017 PARTITION OF fund.fund_factor_pro FOR VALUES FROM ('2017-01-01') TO ('2018-01-01');
CREATE TABLE fund.fund_factor_pro_2018 PARTITION OF fund.fund_factor_pro FOR VALUES FROM ('2018-01-01') TO ('2019-01-01');
CREATE TABLE fund.fund_factor_pro_2019 PARTITION OF fund.fund_factor_pro FOR VALUES FROM ('2019-01-01') TO ('2020-01-01');
CREATE TABLE fund.fund_factor_pro_2020 PARTITION OF fund.fund_factor_pro FOR VALUES FROM ('2020-01-01') TO ('2021-01-01');
CREATE TABLE fund.fund_factor_pro_2021 PARTITION OF fund.fund_factor_pro FOR VALUES FROM ('2021-01-01') TO ('2022-01-01');
CREATE TABLE fund.fund_factor_pro_2022 PARTITION OF fund.fund_factor_pro FOR VALUES FROM ('2022-01-01') TO ('2023-01-01');
CREATE TABLE fund.fund_factor_pro_2023 PARTITION OF fund.fund_factor_pro FOR VALUES FROM ('2023-01-01') TO ('2024-01-01');
CREATE TABLE fund.fund_factor_pro_2024 PARTITION OF fund.fund_factor_pro FOR VALUES FROM ('2024-01-01') TO ('2025-01-01');
CREATE TABLE fund.fund_factor_pro_2025 PARTITION OF fund.fund_factor_pro FOR VALUES FROM ('2025-01-01') TO ('2026-01-01');
CREATE TABLE fund.fund_factor_pro_2026 PARTITION OF fund.fund_factor_pro FOR VALUES FROM ('2026-01-01') TO ('2027-01-01');

-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE fund.fund_factor_pro IS '场内基金技术因子(专业版)表 - 对应 Tushare Pro fund_factor_pro 接口';
COMMENT ON COLUMN fund.fund_factor_pro.ts_code IS '基金代码';
COMMENT ON COLUMN fund.fund_factor_pro.trade_date IS '交易日期';
COMMENT ON COLUMN fund.fund_factor_pro.open IS '开盘价';
COMMENT ON COLUMN fund.fund_factor_pro.high IS '最高价';
COMMENT ON COLUMN fund.fund_factor_pro.low IS '最低价';
COMMENT ON COLUMN fund.fund_factor_pro.close IS '收盘价';
COMMENT ON COLUMN fund.fund_factor_pro.pre_close IS '昨收价';
COMMENT ON COLUMN fund.fund_factor_pro.change IS '涨跌额';
COMMENT ON COLUMN fund.fund_factor_pro.pct_change IS '涨跌幅';
COMMENT ON COLUMN fund.fund_factor_pro.vol IS '成交量 (手)';
COMMENT ON COLUMN fund.fund_factor_pro.amount IS '成交额 (千元)';
COMMENT ON COLUMN fund.fund_factor_pro.asi_bfq IS '振动升降指标';
COMMENT ON COLUMN fund.fund_factor_pro.asit_bfq IS '振动升降指标';
COMMENT ON COLUMN fund.fund_factor_pro.atr_bfq IS '真实波动N日平均值';
COMMENT ON COLUMN fund.fund_factor_pro.bbi_bfq IS 'BBI多空指标';
COMMENT ON COLUMN fund.fund_factor_pro.bias1_bfq IS 'BIAS乖离率';
COMMENT ON COLUMN fund.fund_factor_pro.bias2_bfq IS 'BIAS乖离率';
COMMENT ON COLUMN fund.fund_factor_pro.bias3_bfq IS 'BIAS乖离率';
