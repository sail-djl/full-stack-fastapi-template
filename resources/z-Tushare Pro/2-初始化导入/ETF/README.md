# ETF库表设计文档

## 概述

本目录包含 Tushare Pro ETF相关表的 PostgreSQL 建表脚本。

## 文件说明

- `etf_basic.sql` - ETF基础信息表建表脚本
- `etf_daily.sql` - ETF日线行情表建表脚本（分区表）
- `etf_index.sql` - ETF基准指数列表表建表脚本
- `README.md` - 本说明文档

## 表结构

### 1. etf.etf_basic - ETF基础信息表

对应 API: `etf_basic`

主要字段：
- `ts_code` - TS代码（主键）
- `csname` - ETF中文简称
- `extname` - ETF扩位简称
- `cname` - 基金中文全称
- `index_code` - ETF基准指数代码
- `index_name` - ETF基准指数中文全称
- `setup_date` - 设立日期
- `list_date` - 上市日期
- `list_status` - 存续状态（L上市 D退市 P待上市）
- `exchange` - 交易所（SH上交所 SZ深交所）
- `mgr_name` - 基金管理人简称
- `custod_name` - 基金托管人名称
- `mgt_fee` - 基金管理人收取的费用
- `etf_type` - 基金投资通道类型（境内、QDII）

### 2. etf.etf_daily - ETF日线行情表

对应 API: `fund_daily`

主要字段：
- `ts_code` - TS代码（复合主键）
- `trade_date` - 交易日（复合主键）
- `open` - 开盘价(元)
- `high` - 最高价(元)
- `low` - 最低价(元)
- `close` - 收盘价(元)
- `pre_close` - 昨收盘价(元)
- `change` - 涨跌额(元)
- `pct_chg` - 涨跌幅(%)
- `vol` - 成交量(手)
- `amount` - 成交额(千元)

**注意**：此表使用分区表设计，按年份分区（2015-2026年）

### 3. etf.etf_index - ETF基准指数列表表

对应 API: `etf_index`

主要字段：
- `ts_code` - 指数代码（主键）
- `indx_name` - 指数全称
- `indx_csname` - 指数简称
- `pub_party_name` - 指数发布机构
- `pub_date` - 指数发布日期
- `base_date` - 指数基日
- `bp` - 指数基点(点)
- `adj_circle` - 指数成份证券调整周期

## 使用方法

### 1. 执行建表脚本

```bash
# 使用 psql 命令行工具
psql -U your_username -d your_database -f etf_basic.sql
psql -U your_username -d your_database -f etf_daily.sql
psql -U your_username -d your_database -f etf_index.sql

# 或者使用 PostgreSQL 客户端工具（如 pgAdmin、DBeaver 等）直接执行
```

### 2. 验证表是否创建成功

```sql
-- 查看表结构
\d etf.etf_basic
\d etf.etf_daily
\d etf.etf_index

-- 查看索引
\di etf.*

-- 查看表注释
SELECT 
    column_name,
    data_type,
    is_nullable,
    column_default
FROM information_schema.columns
WHERE table_schema = 'etf' 
  AND table_name = 'etf_basic'
ORDER BY ordinal_position;
```

## 数据导入示例

### Python 数据导入脚本示例

#### 导入ETF基础信息

```python
import tushare as ts
import pandas as pd
from sqlalchemy import create_engine, text
from datetime import datetime

# 1. 初始化 Tushare Pro API
pro = ts.pro_api('your_token')

# 2. 连接 PostgreSQL 数据库
engine = create_engine('postgresql://user:password@localhost:5432/dbname')

# 3. 获取ETF基础信息数据
df = pro.etf_basic(list_status='L')

# 4. 数据清洗和转换
# 转换日期字段（Tushare 返回的是字符串格式 YYYYMMDD）
df['setup_date'] = pd.to_datetime(df['setup_date'], format='%Y%m%d', errors='coerce')
df['list_date'] = pd.to_datetime(df['list_date'], format='%Y%m%d', errors='coerce')

# 5. 数据导入（使用 INSERT ... ON CONFLICT 实现 upsert）
for record in df.to_dict('records'):
    sql = text("""
        INSERT INTO etf.etf_basic (
            ts_code, csname, extname, cname, index_code, index_name,
            setup_date, list_date, list_status, exchange,
            mgr_name, custod_name, mgt_fee, etf_type
        ) VALUES (
            :ts_code, :csname, :extname, :cname, :index_code, :index_name,
            :setup_date, :list_date, :list_status, :exchange,
            :mgr_name, :custod_name, :mgt_fee, :etf_type
        )
        ON CONFLICT (ts_code) 
        DO UPDATE SET
            csname = EXCLUDED.csname,
            extname = EXCLUDED.extname,
            cname = EXCLUDED.cname,
            index_code = EXCLUDED.index_code,
            index_name = EXCLUDED.index_name,
            setup_date = EXCLUDED.setup_date,
            list_date = EXCLUDED.list_date,
            list_status = EXCLUDED.list_status,
            exchange = EXCLUDED.exchange,
            mgr_name = EXCLUDED.mgr_name,
            custod_name = EXCLUDED.custod_name,
            mgt_fee = EXCLUDED.mgt_fee,
            etf_type = EXCLUDED.etf_type,
            update_time = CURRENT_TIMESTAMP
    """)
    engine.execute(sql, **record)
```

#### 导入ETF日线行情

```python
# 获取ETF日线行情数据
df = pro.fund_daily(
    ts_code='510330.SH',
    start_date='20250101',
    end_date='20250618'
)

# 转换日期字段
df['trade_date'] = pd.to_datetime(df['trade_date'], format='%Y%m%d', errors='coerce')

# 数据导入
for record in df.to_dict('records'):
    sql = text("""
        INSERT INTO etf.etf_daily (
            ts_code, trade_date, open, high, low, close,
            pre_close, change, pct_chg, vol, amount
        ) VALUES (
            :ts_code, :trade_date, :open, :high, :low, :close,
            :pre_close, :change, :pct_chg, :vol, :amount
        )
        ON CONFLICT (ts_code, trade_date) 
        DO UPDATE SET
            open = EXCLUDED.open,
            high = EXCLUDED.high,
            low = EXCLUDED.low,
            close = EXCLUDED.close,
            pre_close = EXCLUDED.pre_close,
            change = EXCLUDED.change,
            pct_chg = EXCLUDED.pct_chg,
            vol = EXCLUDED.vol,
            amount = EXCLUDED.amount,
            update_time = CURRENT_TIMESTAMP
    """)
    engine.execute(sql, **record)
```

#### 导入ETF基准指数列表

```python
# 获取ETF基准指数列表
df = pro.etf_index()

# 转换日期字段
df['pub_date'] = pd.to_datetime(df['pub_date'], format='%Y%m%d', errors='coerce')
df['base_date'] = pd.to_datetime(df['base_date'], format='%Y%m%d', errors='coerce')

# 数据导入
for record in df.to_dict('records'):
    sql = text("""
        INSERT INTO etf.etf_index (
            ts_code, indx_name, indx_csname, pub_party_name,
            pub_date, base_date, bp, adj_circle
        ) VALUES (
            :ts_code, :indx_name, :indx_csname, :pub_party_name,
            :pub_date, :base_date, :bp, :adj_circle
        )
        ON CONFLICT (ts_code) 
        DO UPDATE SET
            indx_name = EXCLUDED.indx_name,
            indx_csname = EXCLUDED.indx_csname,
            pub_party_name = EXCLUDED.pub_party_name,
            pub_date = EXCLUDED.pub_date,
            base_date = EXCLUDED.base_date,
            bp = EXCLUDED.bp,
            adj_circle = EXCLUDED.adj_circle,
            update_time = CURRENT_TIMESTAMP
    """)
    engine.execute(sql, **record)
```

## 常用查询示例

### 查询所有上市的ETF列表

```sql
SELECT ts_code, extname, index_code, index_name, exchange, mgr_name
FROM etf.etf_basic 
WHERE list_status = 'L'
ORDER BY exchange, ts_code;
```

### 查询指定管理人管理的所有ETF

```sql
SELECT ts_code, extname, index_code, index_name, exchange, etf_type
FROM etf.etf_basic 
WHERE mgr_name = '嘉实基金' AND list_status = 'L'
ORDER BY exchange, ts_code;
```

### 查询跟踪特定指数的所有ETF

```sql
SELECT ts_code, extname, index_code, index_name, exchange, mgr_name
FROM etf.etf_basic 
WHERE index_code = '000300.SH' AND list_status = 'L'
ORDER BY exchange, ts_code;
```

### 查询指定ETF的日线行情

```sql
SELECT ts_code, trade_date, open, high, low, close, vol, amount
FROM etf.etf_daily
WHERE ts_code = '510330.SH'
AND trade_date >= '2025-01-01'
AND trade_date <= '2025-06-18'
ORDER BY trade_date DESC;
```

### 查询多个ETF的最新行情

```sql
SELECT d.ts_code, b.extname, d.trade_date, d.close, d.pct_chg
FROM etf.etf_daily d
JOIN etf.etf_basic b ON d.ts_code = b.ts_code
WHERE d.trade_date = (
    SELECT MAX(trade_date) 
    FROM etf.etf_daily 
    WHERE ts_code = d.ts_code
)
ORDER BY d.ts_code;
```

## 索引说明

### etf_basic 表索引

1. **idx_etf_basic_exchange** - 交易所索引
2. **idx_etf_basic_list_status** - 上市状态索引
3. **idx_etf_basic_index_code** - 基准指数代码索引
4. **idx_etf_basic_mgr_name** - 管理人索引
5. **idx_etf_basic_list_date** - 上市日期索引

### etf_daily 表索引

1. **idx_etf_daily_date** - 交易日期索引（降序）
2. **idx_etf_daily_code** - ETF代码索引

### etf_index 表索引

1. **idx_etf_index_pub_date** - 发布日期索引
2. **idx_etf_index_base_date** - 基日索引
3. **idx_etf_index_pub_party** - 发布机构索引

## 约束说明

1. **主键约束**
   - `etf_basic`: `ts_code` 为主键
   - `etf_daily`: `(ts_code, trade_date)` 为复合主键
   - `etf_index`: `ts_code` 为主键

2. **外键约束**
   - `etf_daily.ts_code` 外键关联到 `etf.etf_basic(ts_code)`

## 维护建议

### 定期更新数据

- **etf_basic**: 建议每日或每周全量更新一次，因为ETF信息相对稳定但可能会有新增
- **etf_daily**: 建议每日收盘后更新当日行情数据
- **etf_index**: 建议每月或每季度更新一次，指数列表变化频率较低

### 数据校验

```sql
-- 检查ETF基础信息数据完整性
SELECT 
    COUNT(*) as total_count,
    COUNT(DISTINCT exchange) as exchange_count,
    COUNT(DISTINCT mgr_name) as mgr_count,
    MIN(list_date) as earliest_date,
    MAX(list_date) as latest_date
FROM etf.etf_basic;

-- 检查ETF日线行情数据完整性
SELECT 
    ts_code,
    COUNT(*) as total_count,
    MIN(trade_date) as earliest_date,
    MAX(trade_date) as latest_date
FROM etf.etf_daily
GROUP BY ts_code
ORDER BY total_count DESC
LIMIT 10;
```

## 注意事项

1. **日期格式转换**：Tushare API 返回的日期是字符串格式（YYYYMMDD），导入时需要转换为 DATE 类型
2. **权限要求**：
   - `etf_basic`: 需要8000积分
   - `fund_daily`: 需要至少2000积分（5000积分频次更高）
   - `etf_index`: 需要8000积分
3. **数据限量**：
   - `etf_basic`: 单次最多5000条（当前ETF总数未超过2000）
   - `fund_daily`: 单次最多2000行记录
   - `etf_index`: 单次最多5000行（当前未超过2000个）
4. **分区表维护**：`etf_daily` 使用分区表，需要定期创建新的年度分区
5. **数据量**：ETF基础信息和基准指数列表数据量不大，可以考虑全量更新；日线行情数据量较大，建议增量更新

## 相关表设计

后续可能需要创建的相关表：
- ETF分钟行情表
- ETF实时日线表
- ETF复权因子表

## 参考资料

- [Tushare Pro 文档 - ETF专题](https://tushare.pro/document/2?doc_id=259)
- PostgreSQL 官方文档















