# 指数基础信息表设计文档

## 概述

本目录包含 Tushare Pro 指数基础信息表的 PostgreSQL 建表脚本。

## 文件说明

- `index.sql` - 完整的建表 SQL 脚本，包括表结构、索引、约束和注释

## 表结构

### 表名
`index.index_basic`

### 对应 API
Tushare Pro: `index_basic`

### 主要字段

| 字段名 | 类型 | 说明 |
|--------|------|------|
| ts_code | VARCHAR(20) | TS代码（主键） |
| name | VARCHAR(100) | 指数简称 |
| fullname | VARCHAR(200) | 指数全称 |
| market | VARCHAR(10) | 市场代码 |
| publisher | VARCHAR(100) | 发布方 |
| index_type | VARCHAR(50) | 指数风格 |
| category | VARCHAR(100) | 指数类别 |
| base_date | DATE | 基期 |
| base_point | NUMERIC(10,2) | 基点 |
| list_date | DATE | 发布日期 |
| exp_date | DATE | 终止日期 |
| weight_rule | VARCHAR(100) | 加权方式 |
| desc_text | TEXT | 描述信息 |
| update_time | TIMESTAMP | 更新时间 |
| create_time | TIMESTAMP | 创建时间 |

## 使用方法

### 1. 执行建表脚本

```bash
# 使用 psql 命令行工具
psql -U your_username -d your_database -f index.sql

# 或者使用 PostgreSQL 客户端工具（如 pgAdmin、DBeaver 等）直接执行
```

### 2. 验证表是否创建成功

```sql
-- 查看表结构
\d index.index_basic

-- 查看索引
\di index.*

-- 查看表注释
SELECT 
    column_name,
    data_type,
    is_nullable,
    column_default
FROM information_schema.columns
WHERE table_schema = 'index' 
  AND table_name = 'index_basic'
ORDER BY ordinal_position;
```

## 数据导入示例

### Python 数据导入脚本示例

```python
import tushare as ts
import pandas as pd
from sqlalchemy import create_engine
from datetime import datetime

# 1. 初始化 Tushare Pro API
pro = ts.pro_api('your_token')
pro._DataApi__http_url = 'http://pro.tushare.nlink.vip'

# 2. 连接 PostgreSQL 数据库
engine = create_engine('postgresql://user:password@localhost:5432/dbname')

# 3. 获取指数基础信息数据
df = pro.index_basic()

# 4. 数据清洗和转换
# 转换日期字段（Tushare 返回的是字符串格式 YYYYMMDD）
df['base_date'] = pd.to_datetime(df['base_date'], format='%Y%m%d', errors='coerce')
df['list_date'] = pd.to_datetime(df['list_date'], format='%Y%m%d', errors='coerce')
df['exp_date'] = pd.to_datetime(df['exp_date'], format='%Y%m%d', errors='coerce')

# 重命名 desc 字段为 desc_text（避免 SQL 关键字冲突）
if 'desc' in df.columns:
    df.rename(columns={'desc': 'desc_text'}, inplace=True)

# 5. 数据导入（使用 INSERT ... ON CONFLICT 实现 upsert）
df.to_sql(
    'index_basic',
    engine,
    schema='index',
    if_exists='append',  # 或使用 'replace' 全量替换
    index=False,
    method='multi'
)
```

### 使用 ON CONFLICT 实现增量更新

```python
# 更优雅的方式：使用 ON CONFLICT 实现 upsert
from sqlalchemy import text

# 先转换为字典列表
records = df.to_dict('records')

# 使用 ON CONFLICT 进行 upsert
for record in records:
    sql = text("""
        INSERT INTO index.index_basic (
            ts_code, name, fullname, market, publisher, index_type, category,
            base_date, base_point, list_date, exp_date, weight_rule, desc_text
        ) VALUES (
            :ts_code, :name, :fullname, :market, :publisher, :index_type, :category,
            :base_date, :base_point, :list_date, :exp_date, :weight_rule, :desc_text
        )
        ON CONFLICT (ts_code) 
        DO UPDATE SET
            name = EXCLUDED.name,
            fullname = EXCLUDED.fullname,
            market = EXCLUDED.market,
            publisher = EXCLUDED.publisher,
            index_type = EXCLUDED.index_type,
            category = EXCLUDED.category,
            base_date = EXCLUDED.base_date,
            base_point = EXCLUDED.base_point,
            list_date = EXCLUDED.list_date,
            exp_date = EXCLUDED.exp_date,
            weight_rule = EXCLUDED.weight_rule,
            desc_text = EXCLUDED.desc_text,
            update_time = CURRENT_TIMESTAMP
    """)
    engine.execute(sql, **record)
```

## 常用查询示例

### 查询所有申万指数

```sql
SELECT ts_code, name, category 
FROM index.index_basic 
WHERE market = 'SW'
ORDER BY category, ts_code;
```

### 查询一级行业指数

```sql
SELECT ts_code, name, publisher 
FROM index.index_basic 
WHERE category = '一级行业指数'
ORDER BY ts_code;
```

### 查询特定指数详情

```sql
SELECT * 
FROM index.index_basic 
WHERE ts_code = '801010.SI';
```

### 查询已终止的指数

```sql
SELECT ts_code, name, list_date, exp_date 
FROM index.index_basic 
WHERE exp_date IS NOT NULL
ORDER BY exp_date DESC;
```

### 查询上交所指数

```sql
SELECT ts_code, name, category, list_date
FROM index.index_basic
WHERE market = 'SSE'
ORDER BY list_date DESC;
```

### 按市场统计指数数量

```sql
SELECT 
    market,
    COUNT(*) as index_count,
    COUNT(DISTINCT category) as category_count
FROM index.index_basic
GROUP BY market
ORDER BY index_count DESC;
```

## 索引说明

本表创建了以下索引以提高查询性能：

1. **idx_index_basic_market** - 市场代码索引
2. **idx_index_basic_publisher** - 发布方索引
3. **idx_index_basic_category** - 指数类别索引
4. **idx_index_basic_type** - 指数风格索引
5. **idx_index_basic_name** - 名称索引（支持模糊查询）
6. **idx_index_basic_list_date** - 发布日期索引
7. **idx_index_basic_market_category** - 市场+类别复合索引

## 约束说明

1. **主键约束** - `ts_code` 为主键，确保唯一性
2. **市场代码约束** - `market` 字段只能是指定的几个值之一
3. **基点约束** - `base_point` 必须为正数
4. **日期范围约束** - `exp_date` 不能早于 `list_date`

## 维护建议

### 定期更新数据

建议每日或每周全量更新一次指数基础信息，因为指数信息相对稳定但可能会有新增。

### 数据校验

```sql
-- 检查数据完整性
SELECT 
    COUNT(*) as total_count,
    COUNT(DISTINCT market) as market_count,
    COUNT(DISTINCT category) as category_count,
    MIN(list_date) as earliest_date,
    MAX(list_date) as latest_date
FROM index.index_basic;
```

### 清理过期数据

```sql
-- 查看已终止的指数数量
SELECT COUNT(*) 
FROM index.index_basic 
WHERE exp_date IS NOT NULL;
```

## 相关表设计

后续可能需要创建的相关表：

- `index.index_daily` - 指数日行情
- `index.index_weight` - 指数成分和权重
- `index.index_dailybasic` - 指数每日指标

## 注意事项

1. **日期格式转换**：Tushare API 返回的日期是字符串格式（YYYYMMDD），导入时需要转换为 DATE 类型
2. **字段重命名**：`desc` 字段在 SQL 中是关键字，因此重命名为 `desc_text`
3. **空值处理**：部分字段可能为空，导入时注意处理 NULL 值
4. **数据量**：指数基础信息数据量不大，通常几千条，可以考虑全量更新

## 参考资料

- [Tushare Pro 文档 - index_basic](https://tushare.pro/document/2?doc_id=94)
- PostgreSQL 官方文档


