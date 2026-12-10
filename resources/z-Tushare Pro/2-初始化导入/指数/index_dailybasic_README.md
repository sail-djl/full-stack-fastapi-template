# 大盘指数每日指标表设计文档

## 概述

本目录包含 Tushare Pro 大盘指数每日指标表的 PostgreSQL 建表脚本。

## 文件说明

- `index_dailybasic.sql` - 完整的建表 SQL 脚本，包括表结构、分区、索引和注释
- `import/import_index_dailybasic_上证指数.py` - 上证指数数据导入脚本

## 表结构

### 表名
`index.index_dailybasic`

### 对应 API
Tushare Pro: `index_dailybasic`

### 主要字段

| 字段名 | 类型 | 说明 |
|--------|------|------|
| ts_code | VARCHAR(20) | TS指数代码（主键，关联 index.index_basic） |
| trade_date | DATE | 交易日（主键） |
| total_mv | NUMERIC(20,2) | 当日总市值（元） |
| float_mv | NUMERIC(20,2) | 当日流通市值（元） |
| total_share | NUMERIC(20,2) | 当日总股本（股） |
| float_share | NUMERIC(20,2) | 当日流通股本（股） |
| free_share | NUMERIC(20,2) | 当日自由流通股本（股） |
| turnover_rate | NUMERIC(8,4) | 换手率 |
| turnover_rate_f | NUMERIC(8,4) | 换手率(基于自由流通股本) |
| pe | NUMERIC(10,4) | 市盈率 |
| pe_ttm | NUMERIC(10,4) | 市盈率TTM |
| pb | NUMERIC(10,4) | 市净率 |
| update_time | TIMESTAMP | 更新时间 |

### 主键
- 复合主键：`(ts_code, trade_date)`

### 外键
- `ts_code` → `index.index_basic(ts_code)`

## 使用方法

### 1. 执行建表脚本

```bash
# 使用 psql 命令行工具
psql -U your_username -d your_database -f index_dailybasic.sql

# 或者使用 PostgreSQL 客户端工具（如 pgAdmin、DBeaver 等）直接执行
```

**注意**：执行前确保：
1. `index` schema 已存在
2. `index.index_basic` 表已创建（因为存在外键关联）

### 2. 验证表是否创建成功

```sql
-- 查看表结构
\d index.index_dailybasic

-- 查看分区
SELECT 
    schemaname,
    tablename,
    tableowner
FROM pg_tables
WHERE schemaname = 'index'
  AND tablename LIKE 'index_dailybasic%'
ORDER BY tablename;

-- 查看索引
\di index.index_dailybasic*
```

## 分区说明

表采用**按年分区**的策略：

- `index_dailybasic_2015` - 2015年数据（数据追溯起点）
- `index_dailybasic_2016` - 2016年数据
- `index_dailybasic_2017` - 2017年数据
- `index_dailybasic_2018` - 2018年数据
- `index_dailybasic_2019` - 2019年数据
- `index_dailybasic_2020` - 2020年数据
- `index_dailybasic_2021` - 2021年数据
- `index_dailybasic_2022` - 2022年数据
- `index_dailybasic_2023` - 2023年数据
- `index_dailybasic_2024` - 2024年数据
- `index_dailybasic_2025` - 2025年数据
- `index_dailybasic_2026` - 2026年数据

### 添加新分区

当需要添加新年份分区时，执行：

```sql
-- 添加 2027 年分区
CREATE TABLE index.index_dailybasic_2027 PARTITION OF index.index_dailybasic
    FOR VALUES FROM ('2027-01-01') TO ('2028-01-01');
```

## 常用查询示例

### 查询指定指数的所有每日指标

```sql
SELECT * 
FROM index.index_dailybasic 
WHERE ts_code = '000001.SH'
ORDER BY trade_date DESC
LIMIT 100;
```

### 查询指定指数在日期范围内的指标

```sql
SELECT ts_code, trade_date, total_mv, float_mv, pe, pb, turnover_rate
FROM index.index_dailybasic
WHERE ts_code = '000001.SH'
  AND trade_date >= '2024-01-01'
  AND trade_date <= '2024-12-31'
ORDER BY trade_date DESC;
```

### 查询多个指数的最新指标

```sql
SELECT d.ts_code, b.name, d.trade_date, d.pe, d.pb, d.turnover_rate
FROM index.index_dailybasic d
JOIN index.index_basic b ON d.ts_code = b.ts_code
WHERE d.trade_date = (
    SELECT MAX(trade_date) 
    FROM index.index_dailybasic 
    WHERE ts_code = d.ts_code
)
ORDER BY d.ts_code;
```

### 统计指定指数的指标数据量

```sql
SELECT 
    ts_code,
    COUNT(*) as total_count,
    MIN(trade_date) as earliest_date,
    MAX(trade_date) as latest_date,
    AVG(pe) as avg_pe,
    AVG(pb) as avg_pb
FROM index.index_dailybasic
WHERE ts_code = '000001.SH'
GROUP BY ts_code;
```

### 查询市盈率历史趋势

```sql
SELECT 
    trade_date,
    pe,
    pe_ttm,
    pb,
    turnover_rate
FROM index.index_dailybasic
WHERE ts_code = '000001.SH'
  AND trade_date >= '2020-01-01'
ORDER BY trade_date;
```

## 索引说明

本表创建了以下索引以提高查询性能：

1. **idx_index_dailybasic_date** - 交易日期索引（降序，用于按时间查询）
2. **idx_index_dailybasic_code** - 指数代码索引（用于按指数查询）

## 数据特点

- **时间序列数据**：数据量较大，建议使用分区表
- **高频更新**：每日需要更新最新交易日的数据
- **历史数据**：可通过日期范围批量导入历史数据
- **支持的指数**：目前只提供上证综指，深证成指，上证50，中证500，中小板指，创业板指的每日指标数据

## 数据导入

### 增量更新策略

1. **每日更新**：收盘后更新当日数据
2. **历史数据补全**：通过日期范围批量导入
3. **数据去重**：使用 `ON CONFLICT` 处理重复数据

### 导入脚本

使用 `import_index_dailybasic_上证指数.py` 脚本导入数据：

```bash
cd "E:\finance\3.1 - Tushare Pro\2-库表设计\指数\import"
python import_index_dailybasic_上证指数.py
```

**脚本功能：**
- 自动检测数据库中最后交易日期，实现增量更新
- 首次导入时，从2015年1月1日开始批量获取数据
- 由于单次限量3000条，脚本会自动分批获取（每批约2年）
- 支持断点续传，如果中途失败，可以重新运行继续导入

**支持的指数代码：**
- `000001.SH` - 上证指数
- `399001.SZ` - 深证成指
- `000016.SH` - 上证50
- `000905.SH` - 中证500
- `399005.SZ` - 中小板指
- `399006.SZ` - 创业板指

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
FROM index.index_dailybasic
GROUP BY ts_code
ORDER BY record_count DESC;

-- 检查数据质量（查找异常值）
SELECT 
    ts_code,
    trade_date,
    pe,
    pb,
    turnover_rate
FROM index.index_dailybasic
WHERE ts_code = '000001.SH'
  AND (pe < 0 OR pb < 0 OR turnover_rate < 0)
ORDER BY trade_date DESC;
```

### 清理过期分区

如果需要清理历史数据，可以直接删除对应年份的分区：

```sql
-- 删除 2015 年分区（谨慎操作！）
DROP TABLE IF EXISTS index.index_dailybasic_2015;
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

1. **数据量**：每日指标数据量较大，单只指数每年约 250 条记录
2. **单次限制**：Tushare API 单次最多返回 3000 条，需要通过日期范围分批获取
3. **权限要求**：需要至少 400 积分才可以调取
4. **外键约束**：确保 `index.index_basic` 表中存在对应的指数代码
5. **数据历史**：Tushare 从2004年1月开始提供数据，但本表数据追溯起点为2015年
6. **支持的指数**：目前只提供上证综指，深证成指，上证50，中证500，中小板指，创业板指的每日指标数据

## 相关文件

- 建表脚本：`index_dailybasic.sql`
- 接口文档：`../0-数据接口/1-指数专题/3-大盘指数每日指标.md`
- 基础信息表：`index.sql`
- 导入脚本：`import/import_index_dailybasic_上证指数.py`

## 参考资料

- [Tushare Pro 文档 - index_dailybasic](https://tushare.pro/document/2?doc_id=96)
- PostgreSQL 分区表文档


