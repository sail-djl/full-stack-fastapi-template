# 公募基金库表设计文档

## 概述

本目录包含 Tushare Pro 公募基金相关表的 PostgreSQL 建表脚本。

## 文件说明

- `fund_basic.sql` - 公募基金基础信息表建表脚本
- `fund_nav.sql` - 公募基金净值表建表脚本（分区表）
- `README.md` - 本说明文档
- `import/import_fund_basic.py` - 基金基础信息导入脚本
- `import/1-rule.txt` - 数据追溯规则说明

## 表结构

### 1. fund.fund_basic - 公募基金基础信息表

对应 API: `fund_basic`

主要字段：
- `ts_code` - TS代码（主键）
- `name` - 简称
- `management` - 管理人
- `custodian` - 托管人
- `trustee` - 受托人
- `fund_type` - 投资类型
- `invest_type` - 投资风格
- `type` - 基金类型
- `found_date` - 成立日期
- `due_date` - 到期日期
- `list_date` - 上市时间
- `issue_date` - 发行日期
- `delist_date` - 退市日期
- `purc_startdate` - 日常申购起始日
- `redm_startdate` - 日常赎回起始日
- `status` - 存续状态（D摘牌 I发行 L上市中）
- `market` - 交易市场（E场内 O场外）
- `issue_amount` - 发行份额(亿)
- `m_fee` - 管理费
- `c_fee` - 托管费
- `duration_year` - 存续期
- `p_value` - 面值
- `min_amount` - 起点金额(万元)
- `exp_return` - 预期收益率
- `benchmark` - 业绩比较基准

### 2. fund.fund_nav - 公募基金净值表

对应 API: `fund_nav`

主要字段：
- `ts_code` - TS代码（复合主键）
- `nav_date` - 净值日期（复合主键）
- `ann_date` - 公告日期
- `unit_nav` - 单位净值
- `accum_nav` - 累计净值
- `accum_div` - 累计分红
- `adj_nav` - 复权单位净值
- `net_asset` - 资产净值
- `total_netasset` - 合计资产净值

**注意**：此表使用分区表设计，按年份分区（2015-2026年）

## 使用方法

### 1. 执行建表脚本

```bash
# 使用 psql 命令行工具
psql -U your_username -d your_database -f fund_basic.sql
psql -U your_username -d your_database -f fund_nav.sql

# 或者使用 PostgreSQL 客户端工具（如 pgAdmin、DBeaver 等）直接执行
```

### 2. 验证表是否创建成功

```sql
-- 查看表结构
\d fund.fund_basic
\d fund.fund_nav

-- 查看索引
\di fund.*

-- 查看表注释
SELECT 
    column_name,
    data_type,
    is_nullable,
    column_default
FROM information_schema.columns
WHERE table_schema = 'fund' 
  AND table_name = 'fund_basic'
ORDER BY ordinal_position;
```

## 数据导入示例

### Python 数据导入脚本示例

#### 导入公募基金基础信息

```python
import tushare as ts
import pandas as pd
from sqlalchemy import create_engine, text
from datetime import datetime

# 1. 初始化 Tushare Pro API
pro = ts.pro_api('your_token')

# 2. 连接 PostgreSQL 数据库
engine = create_engine('postgresql://user:password@localhost:5432/dbname')

# 3. 获取公募基金基础信息数据
df = pro.fund_basic(market='E', status='L')  # 获取场内已上市基金

# 4. 数据清洗和转换
# 转换日期字段（Tushare 返回的是字符串格式 YYYYMMDD）
date_columns = ['found_date', 'due_date', 'list_date', 'issue_date', 
                'delist_date', 'purc_startdate', 'redm_startdate']
for col in date_columns:
    if col in df.columns:
        df[col] = pd.to_datetime(df[col], format='%Y%m%d', errors='coerce')

# 5. 数据导入（使用 INSERT ... ON CONFLICT 实现 upsert）
# 参考 import_fund_basic.py 脚本
```

#### 导入公募基金净值

```python
# 获取基金净值数据
df = pro.fund_nav(
    ts_code='165509.SZ',
    start_date='20181001',
    end_date='20181031'
)

# 转换日期字段
df['nav_date'] = pd.to_datetime(df['nav_date'], format='%Y%m%d', errors='coerce')
df['ann_date'] = pd.to_datetime(df['ann_date'], format='%Y%m%d', errors='coerce')

# 数据导入
for record in df.to_dict('records'):
    sql = text("""
        INSERT INTO fund.fund_nav (
            ts_code, nav_date, ann_date, unit_nav, accum_nav,
            accum_div, adj_nav, net_asset, total_netasset
        ) VALUES (
            :ts_code, :nav_date, :ann_date, :unit_nav, :accum_nav,
            :accum_div, :adj_nav, :net_asset, :total_netasset
        )
        ON CONFLICT (ts_code, nav_date) 
        DO UPDATE SET
            ann_date = EXCLUDED.ann_date,
            unit_nav = EXCLUDED.unit_nav,
            accum_nav = EXCLUDED.accum_nav,
            accum_div = EXCLUDED.accum_div,
            adj_nav = EXCLUDED.adj_nav,
            net_asset = EXCLUDED.net_asset,
            total_netasset = EXCLUDED.total_netasset,
            update_time = CURRENT_TIMESTAMP
    """)
    engine.execute(sql, **record)
```

## 常用查询示例

### 查询所有上市的基金列表

```sql
SELECT ts_code, name, management, fund_type, market
FROM fund.fund_basic 
WHERE status = 'L'
ORDER BY market, ts_code;
```

### 查询场内基金

```sql
SELECT ts_code, name, management, fund_type
FROM fund.fund_basic 
WHERE market = 'E' AND status = 'L'
ORDER BY list_date DESC;
```

### 查询场外基金

```sql
SELECT ts_code, name, management, fund_type
FROM fund.fund_basic 
WHERE market = 'O' AND status = 'L'
ORDER BY found_date DESC;
```

### 查询指定基金的净值数据

```sql
SELECT ts_code, nav_date, ann_date, unit_nav, accum_nav, adj_nav
FROM fund.fund_nav
WHERE ts_code = '165509.SZ'
AND nav_date >= '2018-10-01'
AND nav_date <= '2018-10-31'
ORDER BY nav_date DESC;
```

### 查询多个基金的最新净值

```sql
SELECT n.ts_code, b.name, n.nav_date, n.unit_nav, n.accum_nav
FROM fund.fund_nav n
JOIN fund.fund_basic b ON n.ts_code = b.ts_code
WHERE n.nav_date = (
    SELECT MAX(nav_date) 
    FROM fund.fund_nav 
    WHERE ts_code = n.ts_code
)
ORDER BY n.ts_code;
```

## 索引说明

### fund_basic 表索引

1. **idx_fund_basic_market** - 交易市场索引
2. **idx_fund_basic_status** - 存续状态索引
3. **idx_fund_basic_management** - 管理人索引
4. **idx_fund_basic_fund_type** - 投资类型索引
5. **idx_fund_basic_list_date** - 上市日期索引

### fund_nav 表索引

1. **idx_fund_nav_date** - 净值日期索引（降序）
2. **idx_fund_nav_code** - 基金代码索引
3. **idx_fund_nav_ann_date** - 公告日期索引

## 约束说明

1. **主键约束**
   - `fund_basic`: `ts_code` 为主键
   - `fund_nav`: `(ts_code, nav_date)` 为复合主键

2. **外键约束**
   - `fund_nav.ts_code` 外键关联到 `fund.fund_basic(ts_code)`

## 维护建议

### 定期更新数据

- **fund_basic**: 建议每日或每周全量更新一次，因为基金信息相对稳定但可能会有新增
- **fund_nav**: 建议每日收盘后更新当日净值数据

### 数据校验

```sql
-- 检查基金基础信息数据完整性
SELECT 
    COUNT(*) as total_count,
    COUNT(DISTINCT market) as market_count,
    COUNT(DISTINCT management) as management_count,
    COUNT(DISTINCT fund_type) as fund_type_count,
    MIN(found_date) as earliest_date,
    MAX(found_date) as latest_date
FROM fund.fund_basic;

-- 检查基金净值数据完整性
SELECT 
    ts_code,
    COUNT(*) as total_count,
    MIN(nav_date) as earliest_date,
    MAX(nav_date) as latest_date
FROM fund.fund_nav
GROUP BY ts_code
ORDER BY total_count DESC
LIMIT 10;
```

## 注意事项

1. **日期格式转换**：Tushare API 返回的日期是字符串格式（YYYYMMDD），导入时需要转换为 DATE 类型
2. **权限要求**：
   - `fund_basic`: 需要2000积分（5000积分以上权限更高）
   - `fund_nav`: 需要至少2000积分
3. **数据限量**：
   - `fund_basic`: 单次最多15000条数据
   - `fund_nav`: 无明确限制，但建议分批获取
4. **分区表维护**：`fund_nav` 使用分区表，需要定期创建新的年度分区
5. **数据量**：基金基础信息数据量较大，建议按市场或状态分批更新；净值数据量非常大，建议增量更新
6. **交易市场区分**：
   - E: 场内基金（在交易所交易的基金，如ETF、LOF等）
   - O: 场外基金（不在交易所交易的基金，如普通开放式基金、ETF联接基金等）

## 与ETF专题的区别

- `fund_basic` 接口包含所有公募基金（场内+场外）
- `etf_basic` 接口只包含ETF基金（主要是场内ETF）
- ETF联接基金（如001593天弘创业板ETF联接C）属于场外基金，在`fund_basic`中，不在`etf_basic`中

## 参考资料

- [Tushare Pro 文档 - 公募基金](https://tushare.pro/document/2?doc_id=19)
- PostgreSQL 官方文档















