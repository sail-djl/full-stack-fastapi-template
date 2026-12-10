# 指数日线行情表设计文档

## 概述

本目录包含 Tushare Pro 指数日线行情表的 PostgreSQL 建表脚本。

## 文件说明

- `index_daily.sql` - 完整的建表 SQL 脚本，包括表结构、分区、索引和注释

## 表结构

### 表名
`index.index_daily`

### 对应 API
Tushare Pro: `index_daily`

### 主要字段

| 字段名 | 类型 | 说明 |
|--------|------|------|
| ts_code | VARCHAR(20) | TS指数代码（主键，关联 index.index_basic） |
| trade_date | DATE | 交易日（主键） |
| close | NUMERIC(12,4) | 收盘点位 |
| open | NUMERIC(12,4) | 开盘点位 |
| high | NUMERIC(12,4) | 最高点位 |
| low | NUMERIC(12,4) | 最低点位 |
| pre_close | NUMERIC(12,4) | 昨日收盘点 |
| change | NUMERIC(12,4) | 涨跌点 |
| pct_chg | NUMERIC(8,4) | 涨跌幅（%） |
| vol | NUMERIC(20,2) | 成交量（手） |
| amount | NUMERIC(20,2) | 成交额（千元） |
| update_time | TIMESTAMP | 更新时间 |

### 主键
- 复合主键：`(ts_code, trade_date)`

### 外键
- `ts_code` → `index.index_basic(ts_code)`

## 使用方法

### 1. 执行建表脚本

```bash
# 使用 psql 命令行工具
psql -U your_username -d your_database -f index_daily.sql

# 或者使用 PostgreSQL 客户端工具（如 pgAdmin、DBeaver 等）直接执行
```

**注意**：执行前确保：
1. `index` schema 已存在
2. `index.index_basic` 表已创建（因为存在外键关联）

### 2. 验证表是否创建成功

```sql
-- 查看表结构
\d index.index_daily

-- 查看分区
SELECT 
    schemaname,
    tablename,
    tableowner
FROM pg_tables
WHERE schemaname = 'index'
  AND tablename LIKE 'index_daily%'
ORDER BY tablename;

-- 查看索引
\di index.index_daily*
```

## 分区说明

表采用**按年分区**的策略：

- `index_daily_2020` - 2020年数据
- `index_daily_2021` - 2021年数据
- `index_daily_2022` - 2022年数据
- `index_daily_2023` - 2023年数据
- `index_daily_2024` - 2024年数据
- `index_daily_2025` - 2025年数据
- `index_daily_2026` - 2026年数据

### 添加新分区

当需要添加新年份分区时，执行：

```sql
-- 添加 2027 年分区
CREATE TABLE index.index_daily_2027 PARTITION OF index.index_daily
    FOR VALUES FROM ('2027-01-01') TO ('2028-01-01');
```

## 常用查询示例

### 查询指定指数的所有日线行情

```sql
SELECT * 
FROM index.index_daily 
WHERE ts_code = '399300.SZ'
ORDER BY trade_date DESC
LIMIT 100;
```

### 查询指定指数在日期范围内的行情

```sql
SELECT ts_code, trade_date, close, open, high, low, vol, amount
FROM index.index_daily
WHERE ts_code = '399300.SZ'
  AND trade_date >= '2024-01-01'
  AND trade_date <= '2024-12-31'
ORDER BY trade_date DESC;
```

### 查询多个指数的最新行情

```sql
SELECT d.ts_code, b.name, d.trade_date, d.close, d.pct_chg
FROM index.index_daily d
JOIN index.index_basic b ON d.ts_code = b.ts_code
WHERE d.trade_date = (
    SELECT MAX(trade_date) 
    FROM index.index_daily 
    WHERE ts_code = d.ts_code
)
ORDER BY d.ts_code;
```

### 统计指定指数的行情数据量

```sql
SELECT 
    ts_code,
    COUNT(*) as total_count,
    MIN(trade_date) as earliest_date,
    MAX(trade_date) as latest_date
FROM index.index_daily
WHERE ts_code = '399300.SZ'
GROUP BY ts_code;
```

### 查询指定日期所有指数的行情

```sql
SELECT 
    d.ts_code,
    b.name,
    d.close,
    d.pct_chg,
    d.vol,
    d.amount
FROM index.index_daily d
JOIN index.index_basic b ON d.ts_code = b.ts_code
WHERE d.trade_date = '2024-12-31'
ORDER BY d.pct_chg DESC;
```

## 索引说明

本表创建了以下索引以提高查询性能：

1. **idx_index_daily_date** - 交易日期索引（降序，用于按时间查询）
2. **idx_index_daily_code** - 指数代码索引（用于按指数查询）

## 数据特点

- **时间序列数据**：数据量较大，建议使用分区表
- **高频更新**：每日需要更新最新交易日的数据
- **历史数据**：可通过日期范围批量导入历史数据

## 数据导入

### 增量更新策略

1. **每日更新**：收盘后更新当日数据
2. **历史数据补全**：通过日期范围批量导入
3. **数据去重**：使用 `ON CONFLICT` 处理重复数据

### 导入脚本

参考 `import_index_basic.py` 的模式，创建类似的导入脚本：
- 从 Tushare Pro API 获取数据
- 数据格式转换（日期、数值类型）
- 批量导入数据库
- 使用 `ON CONFLICT` 实现增量更新

## 维护建议

### 定期维护

1. **添加新分区**：每年年初添加新一年的分区
2. **数据校验**：定期检查数据完整性和连续性
3. **索引维护**：定期 REINDEX 重建索引

### 数据校验查询

```sql
-- 检查数据完整性（找出缺失的交易日）
SELECT 
    ts_code,
    COUNT(*) as record_count,
    MIN(trade_date) as earliest_date,
    MAX(trade_date) as latest_date,
    MAX(trade_date) - MIN(trade_date) as date_range
FROM index.index_daily
GROUP BY ts_code
ORDER BY record_count DESC;
```

### 清理过期分区

如果需要清理历史数据，可以直接删除对应年份的分区：

```sql
-- 删除 2020 年分区（谨慎操作！）
DROP TABLE IF EXISTS index.index_daily_2020;
```

## 性能优化建议

1. **查询优化**：
   - 使用日期范围查询时，PostgreSQL 会自动使用分区裁剪
   - 在 WHERE 子句中优先使用分区键（trade_date）

2. **批量导入**：
   - 使用 COPY 命令或批量 INSERT 提高导入速度
   - 批量导入时可以考虑临时禁用索引

3. **分区管理**：
   - 定期清理不需要的历史分区
   - 根据数据量调整分区粒度（年度/季度）

## 注意事项

1. **数据量**：日线行情数据量较大，单只指数每年约 250 条记录，多只指数数据量会快速增长
2. **单次限制**：Tushare API 单次最多返回 8000 行，需要通过日期范围分批获取
3. **权限要求**：需要 2000 积分以上，申万等行业指数需 5000 积分以上
4. **外键约束**：确保 `index.index_basic` 表中存在对应的指数代码

## 相关文件

- 建表脚本：`index_daily.sql`
- 接口文档：`../0-数据接口/1-指数专题/2-日线行情.md`
- 基础信息表：`index.sql`

## 参考资料

- [Tushare Pro 文档 - index_daily](https://tushare.pro/document/2?doc_id=95)
- PostgreSQL 分区表文档


