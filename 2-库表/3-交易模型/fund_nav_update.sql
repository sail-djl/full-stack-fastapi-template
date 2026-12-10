-- ============================================
-- 公募基金净值表 - 添加涨跌幅字段
-- 在 fund_nav 表基础上新增 pct_chg 字段
-- ============================================
-- ============================================
-- 1. 添加涨跌幅字段
-- ============================================
-- 对于分区表，只需要在主表上添加字段，会自动应用到所有分区
ALTER TABLE fund.fund_nav
ADD COLUMN IF NOT EXISTS pct_chg NUMERIC(8, 4);
-- ============================================
-- 2. 添加字段注释
-- ============================================
COMMENT ON COLUMN fund.fund_nav.pct_chg IS '涨跌幅(%) - 相对于前一交易日的涨跌幅';
-- ============================================
-- 3. 计算并更新现有数据的涨跌幅
-- ============================================
-- 使用窗口函数计算涨跌幅：((今日净值 - 昨日净值) / 昨日净值) * 100
UPDATE fund.fund_nav n1
SET pct_chg = (
        CASE
            WHEN n2.prev_unit_nav IS NOT NULL
            AND n2.prev_unit_nav > 0 THEN (
                (n1.unit_nav - n2.prev_unit_nav) / n2.prev_unit_nav
            ) * 100
            ELSE NULL
        END
    )
FROM (
        SELECT ts_code,
            nav_date,
            LAG(unit_nav) OVER (
                PARTITION BY ts_code
                ORDER BY nav_date
            ) as prev_unit_nav
        FROM fund.fund_nav
    ) n2
WHERE n1.ts_code = n2.ts_code
    AND n1.nav_date = n2.nav_date
    AND n2.prev_unit_nav IS NOT NULL
    AND n1.pct_chg IS NULL;
-- 只更新空值，避免重复计算
-- ============================================
-- 4. 验证更新结果
-- ============================================
/*
 -- 查看更新后的数据示例
 SELECT 
 ts_code,
 nav_date,
 unit_nav,
 pct_chg,
 LAG(unit_nav) OVER (PARTITION BY ts_code ORDER BY nav_date) as prev_unit_nav
 FROM fund.fund_nav
 WHERE ts_code = '001593.OF'
 ORDER BY nav_date DESC
 LIMIT 20;
 
 -- 统计涨跌幅数据完整性
 SELECT 
 COUNT(*) as total_count,
 COUNT(pct_chg) as pct_chg_count,
 COUNT(*) - COUNT(pct_chg) as null_count
 FROM fund.fund_nav;
 
 -- 查询涨跌幅最大的交易日
 SELECT 
 ts_code,
 nav_date,
 unit_nav,
 pct_chg
 FROM fund.fund_nav
 WHERE ts_code = '001593.OF'
 AND pct_chg IS NOT NULL
 ORDER BY pct_chg DESC
 LIMIT 10;
 */