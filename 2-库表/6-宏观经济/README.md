# 宏观经济库表设计文档

## 概述

本目录包含 Tushare Pro 宏观经济相关表的 PostgreSQL 建表脚本。

## 目录结构

```
6-宏观经济/
├── 1-国内宏观/
│   ├── shibor.sql              # Shibor利率数据表
│   ├── lpr.sql                 # LPR贷款基础利率表
│   ├── gdp.sql                 # GDP数据表
│   ├── cpi.sql                 # CPI居民消费价格指数表
│   ├── ppi.sql                 # PPI工业生产者出厂价格指数表
│   ├── money_supply.sql        # 货币供应量表
│   ├── social_financing.sql    # 社融增量（月度）表
│   └── pmi.sql                 # 采购经理人指数（PMI）表
├── 2-国际宏观/
│   ├── us_treasury_yield_curve.sql           # 美国国债收益率曲线利率表（日频）
│   ├── us_treasury_real_yield_curve.sql     # 美国国债实际收益率曲线利率表
│   ├── us_treasury_bill.sql                 # 美国短期国债利率表
│   ├── us_treasury_long_term.sql            # 美国国债长期利率表
│   └── us_treasury_real_long_term_avg.sql   # 美国国债实际长期利率平均值表
└── README.md                   # 本说明文档
```

## Schema 说明

所有表都创建在 `macro` schema 下，用于统一管理宏观经济数据。

## 表结构说明

### 1. 国内宏观

#### 1.1 macro.shibor - Shibor利率数据表

对应 API: `shibor`

**主要字段：**
- `date` - 日期（主键）
- `on_rate` - 隔夜利率（%）
- `rate_1w` - 1周利率（%）
- `rate_2w` - 2周利率（%）
- `rate_1m` - 1个月利率（%）
- `rate_3m` - 3个月利率（%）
- `rate_6m` - 6个月利率（%）
- `rate_9m` - 9个月利率（%）
- `rate_1y` - 1年利率（%）

**权限要求：** 用户积累120积分可以调取

#### 1.2 macro.lpr - LPR贷款基础利率表

对应 API: `shibor_lpr`

**主要字段：**
- `date` - 日期（主键）
- `rate_1y` - 1年贷款利率（%）
- `rate_5y` - 5年贷款利率（%）

**权限要求：** 用户积累120积分可以调取

#### 1.3 macro.gdp - GDP数据表

对应 API: `cn_gdp`

**主要字段：**
- `quarter` - 季度（主键，如：2019Q1）
- `gdp` - GDP累计值（亿元）
- `gdp_yoy` - 当季同比增速（%）
- `pi` - 第一产业累计值（亿元）
- `pi_yoy` - 第一产业同比增速（%）
- `si` - 第二产业累计值（亿元）
- `si_yoy` - 第二产业同比增速（%）
- `ti` - 第三产业累计值（亿元）
- `ti_yoy` - 第三产业同比增速（%）

**权限要求：** 用户积累600积分可以使用

#### 1.4 macro.cpi - CPI居民消费价格指数表

对应 API: `cn_cpi`

**主要字段：**
- `month` - 月份（主键，YYYYMM）
- `nt_val` - 全国当月值
- `nt_yoy` - 全国同比（%）
- `nt_mom` - 全国环比（%）
- `nt_accu` - 全国累计值
- `town_val` - 城市当月值
- `town_yoy` - 城市同比（%）
- `town_mom` - 城市环比（%）
- `town_accu` - 城市累计值
- `cnt_val` - 农村当月值
- `cnt_yoy` - 农村同比（%）
- `cnt_mom` - 农村环比（%）
- `cnt_accu` - 农村累计值

**权限要求：** 用户积累600积分可以使用

#### 1.5 macro.ppi - PPI工业生产者出厂价格指数表

对应 API: `cn_ppi`

**主要字段：**
- `month` - 月份（主键，YYYYMM）
- `ppi_yoy` - PPI：全部工业品：当月同比（%）
- `ppi_mom` - PPI：全部工业品：环比（%）
- `ppi_accu` - PPI：全部工业品：累计同比（%）
- `ppi_mp_yoy` - PPI：生产资料：当月同比（%）
- `ppi_mp_mom` - PPI：生产资料：环比（%）
- `ppi_mp_accu` - PPI：生产资料：累计同比（%）
- 以及生产资料细分（采掘业、原料业、加工业）和生活资料细分（食品类、衣着类、一般日用品类、耐用消费品类）的同比、环比、累计同比数据

**权限要求：** 用户积累600积分可以使用

#### 1.6 macro.money_supply - 货币供应量表

对应 API: `cn_m`

**主要字段：**
- `month` - 月份（主键，YYYYMM）
- `m0` - M0（亿元）
- `m0_yoy` - M0同比（%）
- `m0_mom` - M0环比（%）
- `m1` - M1（亿元）
- `m1_yoy` - M1同比（%）
- `m1_mom` - M1环比（%）
- `m2` - M2（亿元）
- `m2_yoy` - M2同比（%）
- `m2_mom` - M2环比（%）

**权限要求：** 用户积累600积分可以使用

#### 1.7 macro.social_financing - 社融增量（月度）表

对应 API: `sf_month`

**主要字段：**
- `month` - 月度（主键，YYYYMM）
- `inc_month` - 社融增量当月值（亿元）
- `inc_cumval` - 社融增量累计值（亿元）
- `stk_endval` - 社融存量期末值（万亿元）

**权限要求：** 需2000积分

#### 1.8 macro.pmi - 采购经理人指数（PMI）表

对应 API: `cn_pmi`

**主要字段：**
- `month` - 月份（主键，YYYYMM）
- `pmi010000` - 制造业PMI
- `pmi010100` - 制造业PMI:企业规模/大型企业
- `pmi010200` - 制造业PMI:企业规模/中型企业
- `pmi010300` - 制造业PMI:企业规模/小型企业
- `pmi010400` - 制造业PMI:构成指数/生产指数
- `pmi010500` - 制造业PMI:构成指数/新订单指数
- `pmi010600` - 制造业PMI:构成指数/供应商配送时间指数
- `pmi010700` - 制造业PMI:构成指数/原材料库存指数
- `pmi010800` - 制造业PMI:构成指数/从业人员指数
- `pmi010900` - 制造业PMI:其他/新出口订单
- `pmi011000` - 制造业PMI:其他/进口
- `pmi011100` - 制造业PMI:其他/采购量
- `pmi011200` - 制造业PMI:其他/主要原材料购进价格
- `pmi011300` - 制造业PMI:其他/出厂价格
- `pmi011400` - 制造业PMI:其他/产成品库存
- `pmi011500` - 制造业PMI:其他/在手订单
- `pmi011600` - 制造业PMI:其他/生产经营活动预期
- `pmi011700` - 制造业PMI:分行业/装备制造业
- `pmi011800` - 制造业PMI:分行业/高技术制造业
- `pmi011900` - 制造业PMI:分行业/基础原材料制造业
- `pmi012000` - 制造业PMI:分行业/消费品制造业
- `pmi020100` - 非制造业PMI:商务活动
- `pmi020200` - 非制造业PMI:新订单指数
- `pmi020300` - 非制造业PMI:投入品价格指数
- `pmi020400` - 非制造业PMI:销售价格指数
- `pmi020500` - 非制造业PMI:从业人员指数
- `pmi020600` - 非制造业PMI:业务活动预期指数
- `pmi020700` - 非制造业PMI:新出口订单
- `pmi020800` - 非制造业PMI:在手订单
- `pmi020900` - 非制造业PMI:存货
- `pmi021000` - 非制造业PMI:供应商配送时间
- `pmi030000` - 中国综合PMI:产出指数

**权限要求：** 用户积累2000积分可以使用

### 2. 国际宏观

#### 2.1 macro.us_treasury_yield_curve - 美国国债收益率曲线利率表（日频）

对应 API: `us_tycr`

**主要字段：**
- `date` - 日期（主键）
- `m1` - 1月期利率（%）
- `m2` - 2月期利率（%）
- `m3` - 3月期利率（%）
- `m4` - 4月期利率（%），数据从20221019开始
- `m6` - 6月期利率（%）
- `y1` - 1年期利率（%）
- `y2` - 2年期利率（%）
- `y3` - 3年期利率（%）
- `y5` - 5年期利率（%）
- `y7` - 7年期利率（%）
- `y10` - 10年期利率（%）
- `y20` - 20年期利率（%）
- `y30` - 30年期利率（%）

**权限要求：** 用户积累120积分可以使用

#### 2.2 macro.us_treasury_real_yield_curve - 美国国债实际收益率曲线利率表

对应 API: `us_trycr`

**主要字段：**
- `date` - 日期（主键）
- `y5` - 5年期实际利率（%）
- `y7` - 7年期实际利率（%）
- `y10` - 10年期实际利率（%）
- `y20` - 20年期实际利率（%）
- `y30` - 30年期实际利率（%）

**权限要求：** 用户积累120积分可以使用

#### 2.3 macro.us_treasury_bill - 美国短期国债利率表

对应 API: `us_tbr`

**主要字段：**
- `date` - 日期（主键）
- `w4_bd` - 4周银行折现收益率（%）
- `w4_ce` - 4周票面利率（%）
- `w8_bd` - 8周银行折现收益率（%）
- `w8_ce` - 8周票面利率（%）
- `w13_bd` - 13周银行折现收益率（%）
- `w13_ce` - 13周票面利率（%）
- `w17_bd` - 17周银行折现收益率（%），数据从20221019开始
- `w17_ce` - 17周票面利率（%），数据从20221019开始
- `w26_bd` - 26周银行折现收益率（%）
- `w26_ce` - 26周票面利率（%）
- `w52_bd` - 52周银行折现收益率（%）
- `w52_ce` - 52周票面利率（%）

**权限要求：** 用户积累120积分可以使用

#### 2.4 macro.us_treasury_long_term - 美国国债长期利率表

对应 API: `us_tltr`

**主要字段：**
- `date` - 日期（主键）
- `ltc` - 收益率 LT COMPOSITE (>10 Yrs)（%）
- `cmt` - 20年期CMT利率(TREASURY 20-Yr CMT)（%）
- `e_factor` - 外推因子EXTRAPOLATION FACTOR

**权限要求：** 用户积累120积分可以使用

#### 2.5 macro.us_treasury_real_long_term_avg - 美国国债实际长期利率平均值表

对应 API: `us_trltr`

**主要字段：**
- `date` - 日期（主键）
- `ltr_avg` - 实际平均利率LT Real Average (10> Yrs)（%）

**权限要求：** 用户积累120积分可以使用

## 使用方法

### 1. 执行建表脚本

```bash
# 使用 psql 命令行工具
psql -U your_username -d your_database -f 1-国内宏观/shibor.sql
psql -U your_username -d your_database -f 1-国内宏观/lpr.sql
# ... 依次执行其他脚本
```

### 2. 批量执行所有脚本

```bash
# Windows PowerShell
Get-ChildItem -Path "1-国内宏观\*.sql", "2-国际宏观\*.sql" -Recurse | ForEach-Object {
    psql -U your_username -d your_database -f $_.FullName
}
```

### 3. 查询示例

```sql
-- 查询最新的Shibor利率
SELECT date, on_rate, rate_1m, rate_3m, rate_1y
FROM macro.shibor
ORDER BY date DESC
LIMIT 10;

-- 查询GDP季度数据
SELECT quarter, gdp, gdp_yoy, pi_yoy, si_yoy, ti_yoy
FROM macro.gdp
ORDER BY quarter DESC
LIMIT 10;

-- 查询CPI月度数据
SELECT month, nt_val, nt_yoy, nt_mom
FROM macro.cpi
ORDER BY month DESC
LIMIT 12;

-- 查询美国10年期国债收益率
SELECT date, y10
FROM macro.us_treasury_yield_curve
WHERE date >= '2020-01-01'
ORDER BY date DESC;
```

## 注意事项

1. **数据类型转换**：Tushare Pro API返回的日期格式为字符串（YYYYMMDD或YYYYMM），在导入数据时需要转换为DATE类型
2. **主键约束**：所有表都使用日期或季度/月份作为主键，确保唯一性
3. **索引优化**：已在日期字段和系统时间字段上创建索引，提升查询性能
4. **权限要求**：不同接口需要不同的积分权限，请确保账户有足够积分
5. **数据更新**：建议定期更新数据，可通过 `update_time` 字段追踪数据更新时间

## 数据导入建议

1. 使用 `UPSERT` 语句（`ON CONFLICT`）处理重复数据
2. 批量插入数据以提高性能
3. 定期检查数据完整性
4. 建立数据更新日志表记录每次导入情况


