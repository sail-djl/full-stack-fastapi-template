-- ============================================
-- Tushare Pro 采购经理人指数（PMI）表
-- 对应 API: cn_pmi
-- 数据库: PostgreSQL
-- ============================================
-- ============================================
-- 1. 创建 Schema（如果还没有）
-- ============================================
CREATE SCHEMA IF NOT EXISTS macro;
COMMENT ON SCHEMA macro IS '宏观经济数据模块';
-- ============================================
-- 2. 创建 采购经理人指数（PMI）表
-- ============================================
CREATE TABLE macro.pmi (
    -- 自增ID
    id BIGSERIAL,
    -- 主键字段
    month VARCHAR(10) PRIMARY KEY,
    -- 月份 YYYYMM
    -- 制造业PMI
    pmi010000 NUMERIC(10, 4),
    -- 制造业PMI
    pmi010100 NUMERIC(10, 4),
    -- 制造业PMI:企业规模/大型企业
    pmi010200 NUMERIC(10, 4),
    -- 制造业PMI:企业规模/中型企业
    pmi010300 NUMERIC(10, 4),
    -- 制造业PMI:企业规模/小型企业
    pmi010400 NUMERIC(10, 4),
    -- 制造业PMI:构成指数/生产指数
    pmi010401 NUMERIC(10, 4),
    -- 制造业PMI:构成指数/生产指数:企业规模/大型企业
    pmi010402 NUMERIC(10, 4),
    -- 制造业PMI:构成指数/生产指数:企业规模/中型企业
    pmi010403 NUMERIC(10, 4),
    -- 制造业PMI:构成指数/生产指数:企业规模/小型企业
    pmi010500 NUMERIC(10, 4),
    -- 制造业PMI:构成指数/新订单指数
    pmi010501 NUMERIC(10, 4),
    -- 制造业PMI:构成指数/新订单指数:企业规模/大型企业
    pmi010502 NUMERIC(10, 4),
    -- 制造业PMI:构成指数/新订单指数:企业规模/中型企业
    pmi010503 NUMERIC(10, 4),
    -- 制造业PMI:构成指数/新订单指数:企业规模/小型企业
    pmi010600 NUMERIC(10, 4),
    -- 制造业PMI:构成指数/供应商配送时间指数
    pmi010601 NUMERIC(10, 4),
    -- 制造业PMI:构成指数/供应商配送时间指数:企业规模/大型企业
    pmi010602 NUMERIC(10, 4),
    -- 制造业PMI:构成指数/供应商配送时间指数:企业规模/中型企业
    pmi010603 NUMERIC(10, 4),
    -- 制造业PMI:构成指数/供应商配送时间指数:企业规模/小型企业
    pmi010700 NUMERIC(10, 4),
    -- 制造业PMI:构成指数/原材料库存指数
    pmi010701 NUMERIC(10, 4),
    -- 制造业PMI:构成指数/原材料库存指数:企业规模/大型企业
    pmi010702 NUMERIC(10, 4),
    -- 制造业PMI:构成指数/原材料库存指数:企业规模/中型企业
    pmi010703 NUMERIC(10, 4),
    -- 制造业PMI:构成指数/原材料库存指数:企业规模/小型企业
    pmi010800 NUMERIC(10, 4),
    -- 制造业PMI:构成指数/从业人员指数
    pmi010801 NUMERIC(10, 4),
    -- 制造业PMI:构成指数/从业人员指数:企业规模/大型企业
    pmi010802 NUMERIC(10, 4),
    -- 制造业PMI:构成指数/从业人员指数:企业规模/中型企业
    pmi010803 NUMERIC(10, 4),
    -- 制造业PMI:构成指数/从业人员指数:企业规模/小型企业
    pmi010900 NUMERIC(10, 4),
    -- 制造业PMI:其他/新出口订单
    pmi011000 NUMERIC(10, 4),
    -- 制造业PMI:其他/进口
    pmi011100 NUMERIC(10, 4),
    -- 制造业PMI:其他/采购量
    pmi011200 NUMERIC(10, 4),
    -- 制造业PMI:其他/主要原材料购进价格
    pmi011300 NUMERIC(10, 4),
    -- 制造业PMI:其他/出厂价格
    pmi011400 NUMERIC(10, 4),
    -- 制造业PMI:其他/产成品库存
    pmi011500 NUMERIC(10, 4),
    -- 制造业PMI:其他/在手订单
    pmi011600 NUMERIC(10, 4),
    -- 制造业PMI:其他/生产经营活动预期
    pmi011700 NUMERIC(10, 4),
    -- 制造业PMI:分行业/装备制造业
    pmi011800 NUMERIC(10, 4),
    -- 制造业PMI:分行业/高技术制造业
    pmi011900 NUMERIC(10, 4),
    -- 制造业PMI:分行业/基础原材料制造业
    pmi012000 NUMERIC(10, 4),
    -- 制造业PMI:分行业/消费品制造业
    -- 非制造业PMI
    pmi020100 NUMERIC(10, 4),
    -- 非制造业PMI:商务活动
    pmi020101 NUMERIC(10, 4),
    -- 非制造业PMI:商务活动:分行业/建筑业
    pmi020102 NUMERIC(10, 4),
    -- 非制造业PMI:商务活动:分行业/服务业业
    pmi020200 NUMERIC(10, 4),
    -- 非制造业PMI:新订单指数
    pmi020201 NUMERIC(10, 4),
    -- 非制造业PMI:新订单指数:分行业/建筑业
    pmi020202 NUMERIC(10, 4),
    -- 非制造业PMI:新订单指数:分行业/服务业
    pmi020300 NUMERIC(10, 4),
    -- 非制造业PMI:投入品价格指数
    pmi020301 NUMERIC(10, 4),
    -- 非制造业PMI:投入品价格指数:分行业/建筑业
    pmi020302 NUMERIC(10, 4),
    -- 非制造业PMI:投入品价格指数:分行业/服务业
    pmi020400 NUMERIC(10, 4),
    -- 非制造业PMI:销售价格指数
    pmi020401 NUMERIC(10, 4),
    -- 非制造业PMI:销售价格指数:分行业/建筑业
    pmi020402 NUMERIC(10, 4),
    -- 非制造业PMI:销售价格指数:分行业/服务业
    pmi020500 NUMERIC(10, 4),
    -- 非制造业PMI:从业人员指数
    pmi020501 NUMERIC(10, 4),
    -- 非制造业PMI:从业人员指数:分行业/建筑业
    pmi020502 NUMERIC(10, 4),
    -- 非制造业PMI:从业人员指数:分行业/服务业
    pmi020600 NUMERIC(10, 4),
    -- 非制造业PMI:业务活动预期指数
    pmi020601 NUMERIC(10, 4),
    -- 非制造业PMI:业务活动预期指数:分行业/建筑业
    pmi020602 NUMERIC(10, 4),
    -- 非制造业PMI:业务活动预期指数:分行业/服务业
    pmi020700 NUMERIC(10, 4),
    -- 非制造业PMI:新出口订单
    pmi020800 NUMERIC(10, 4),
    -- 非制造业PMI:在手订单
    pmi020900 NUMERIC(10, 4),
    -- 非制造业PMI:存货
    pmi021000 NUMERIC(10, 4),
    -- 非制造业PMI:供应商配送时间
    -- 中国综合PMI
    pmi030000 NUMERIC(10, 4),
    -- 中国综合PMI:产出指数
    -- 系统字段
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 更新时间
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP -- 创建时间
);
-- ============================================
-- 3. 表注释
-- ============================================
COMMENT ON TABLE macro.pmi IS '采购经理人指数（PMI）表 - 对应 Tushare Pro cn_pmi 接口';
COMMENT ON COLUMN macro.pmi.id IS '自增ID';
COMMENT ON COLUMN macro.pmi.month IS '月份，主键（YYYYMM）';
COMMENT ON COLUMN macro.pmi.pmi010000 IS '制造业PMI';
COMMENT ON COLUMN macro.pmi.pmi010100 IS '制造业PMI:企业规模/大型企业';
COMMENT ON COLUMN macro.pmi.pmi010200 IS '制造业PMI:企业规模/中型企业';
COMMENT ON COLUMN macro.pmi.pmi010300 IS '制造业PMI:企业规模/小型企业';
COMMENT ON COLUMN macro.pmi.pmi010400 IS '制造业PMI:构成指数/生产指数';
COMMENT ON COLUMN macro.pmi.pmi010401 IS '制造业PMI:构成指数/生产指数:企业规模/大型企业';
COMMENT ON COLUMN macro.pmi.pmi010402 IS '制造业PMI:构成指数/生产指数:企业规模/中型企业';
COMMENT ON COLUMN macro.pmi.pmi010403 IS '制造业PMI:构成指数/生产指数:企业规模/小型企业';
COMMENT ON COLUMN macro.pmi.pmi010500 IS '制造业PMI:构成指数/新订单指数';
COMMENT ON COLUMN macro.pmi.pmi010501 IS '制造业PMI:构成指数/新订单指数:企业规模/大型企业';
COMMENT ON COLUMN macro.pmi.pmi010502 IS '制造业PMI:构成指数/新订单指数:企业规模/中型企业';
COMMENT ON COLUMN macro.pmi.pmi010503 IS '制造业PMI:构成指数/新订单指数:企业规模/小型企业';
COMMENT ON COLUMN macro.pmi.pmi010600 IS '制造业PMI:构成指数/供应商配送时间指数';
COMMENT ON COLUMN macro.pmi.pmi010601 IS '制造业PMI:构成指数/供应商配送时间指数:企业规模/大型企业';
COMMENT ON COLUMN macro.pmi.pmi010602 IS '制造业PMI:构成指数/供应商配送时间指数:企业规模/中型企业';
COMMENT ON COLUMN macro.pmi.pmi010603 IS '制造业PMI:构成指数/供应商配送时间指数:企业规模/小型企业';
COMMENT ON COLUMN macro.pmi.pmi010700 IS '制造业PMI:构成指数/原材料库存指数';
COMMENT ON COLUMN macro.pmi.pmi010701 IS '制造业PMI:构成指数/原材料库存指数:企业规模/大型企业';
COMMENT ON COLUMN macro.pmi.pmi010702 IS '制造业PMI:构成指数/原材料库存指数:企业规模/中型企业';
COMMENT ON COLUMN macro.pmi.pmi010703 IS '制造业PMI:构成指数/原材料库存指数:企业规模/小型企业';
COMMENT ON COLUMN macro.pmi.pmi010800 IS '制造业PMI:构成指数/从业人员指数';
COMMENT ON COLUMN macro.pmi.pmi010801 IS '制造业PMI:构成指数/从业人员指数:企业规模/大型企业';
COMMENT ON COLUMN macro.pmi.pmi010802 IS '制造业PMI:构成指数/从业人员指数:企业规模/中型企业';
COMMENT ON COLUMN macro.pmi.pmi010803 IS '制造业PMI:构成指数/从业人员指数:企业规模/小型企业';
COMMENT ON COLUMN macro.pmi.pmi010900 IS '制造业PMI:其他/新出口订单';
COMMENT ON COLUMN macro.pmi.pmi011000 IS '制造业PMI:其他/进口';
COMMENT ON COLUMN macro.pmi.pmi011100 IS '制造业PMI:其他/采购量';
COMMENT ON COLUMN macro.pmi.pmi011200 IS '制造业PMI:其他/主要原材料购进价格';
COMMENT ON COLUMN macro.pmi.pmi011300 IS '制造业PMI:其他/出厂价格';
COMMENT ON COLUMN macro.pmi.pmi011400 IS '制造业PMI:其他/产成品库存';
COMMENT ON COLUMN macro.pmi.pmi011500 IS '制造业PMI:其他/在手订单';
COMMENT ON COLUMN macro.pmi.pmi011600 IS '制造业PMI:其他/生产经营活动预期';
COMMENT ON COLUMN macro.pmi.pmi011700 IS '制造业PMI:分行业/装备制造业';
COMMENT ON COLUMN macro.pmi.pmi011800 IS '制造业PMI:分行业/高技术制造业';
COMMENT ON COLUMN macro.pmi.pmi011900 IS '制造业PMI:分行业/基础原材料制造业';
COMMENT ON COLUMN macro.pmi.pmi012000 IS '制造业PMI:分行业/消费品制造业';
COMMENT ON COLUMN macro.pmi.pmi020100 IS '非制造业PMI:商务活动';
COMMENT ON COLUMN macro.pmi.pmi020101 IS '非制造业PMI:商务活动:分行业/建筑业';
COMMENT ON COLUMN macro.pmi.pmi020102 IS '非制造业PMI:商务活动:分行业/服务业业';
COMMENT ON COLUMN macro.pmi.pmi020200 IS '非制造业PMI:新订单指数';
COMMENT ON COLUMN macro.pmi.pmi020201 IS '非制造业PMI:新订单指数:分行业/建筑业';
COMMENT ON COLUMN macro.pmi.pmi020202 IS '非制造业PMI:新订单指数:分行业/服务业';
COMMENT ON COLUMN macro.pmi.pmi020300 IS '非制造业PMI:投入品价格指数';
COMMENT ON COLUMN macro.pmi.pmi020301 IS '非制造业PMI:投入品价格指数:分行业/建筑业';
COMMENT ON COLUMN macro.pmi.pmi020302 IS '非制造业PMI:投入品价格指数:分行业/服务业';
COMMENT ON COLUMN macro.pmi.pmi020400 IS '非制造业PMI:销售价格指数';
COMMENT ON COLUMN macro.pmi.pmi020401 IS '非制造业PMI:销售价格指数:分行业/建筑业';
COMMENT ON COLUMN macro.pmi.pmi020402 IS '非制造业PMI:销售价格指数:分行业/服务业';
COMMENT ON COLUMN macro.pmi.pmi020500 IS '非制造业PMI:从业人员指数';
COMMENT ON COLUMN macro.pmi.pmi020501 IS '非制造业PMI:从业人员指数:分行业/建筑业';
COMMENT ON COLUMN macro.pmi.pmi020502 IS '非制造业PMI:从业人员指数:分行业/服务业';
COMMENT ON COLUMN macro.pmi.pmi020600 IS '非制造业PMI:业务活动预期指数';
COMMENT ON COLUMN macro.pmi.pmi020601 IS '非制造业PMI:业务活动预期指数:分行业/建筑业';
COMMENT ON COLUMN macro.pmi.pmi020602 IS '非制造业PMI:业务活动预期指数:分行业/服务业';
COMMENT ON COLUMN macro.pmi.pmi020700 IS '非制造业PMI:新出口订单';
COMMENT ON COLUMN macro.pmi.pmi020800 IS '非制造业PMI:在手订单';
COMMENT ON COLUMN macro.pmi.pmi020900 IS '非制造业PMI:存货';
COMMENT ON COLUMN macro.pmi.pmi021000 IS '非制造业PMI:供应商配送时间';
COMMENT ON COLUMN macro.pmi.pmi030000 IS '中国综合PMI:产出指数';
COMMENT ON COLUMN macro.pmi.update_time IS '更新时间';
COMMENT ON COLUMN macro.pmi.create_time IS '创建时间';
-- ============================================
-- 4. 索引设计
-- ============================================
-- 月份索引（已为主键，自动创建）
-- 创建时间索引
CREATE INDEX idx_pmi_create_time ON macro.pmi(create_time);
-- 更新时间索引
CREATE INDEX idx_pmi_update_time ON macro.pmi(update_time);