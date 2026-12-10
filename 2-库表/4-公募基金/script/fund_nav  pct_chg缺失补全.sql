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