下面给你一套  **TuShare Pro 数据本地化存储的完整、专业、可落地解决方案** ，覆盖结构设计、库选型、ETL 流程、增量更新、风控机制与性能优化。

（全部中文、正式、工程化方案，适用于你作为全栈工程师的开发视角。）

---

# 📌 TuShare Pro 数据本地存储方案（生产级）

TuShare Pro 的数据量大、表多、频率高，因此本地存储要同时满足：

* **稳定性**
* **可扩展性**
* **增量可更新**
* **查询速度快**
* **便于做量化回测 / 实时信号**

以下从架构到细节给你完整方案。

---

# 一、数据库选型

根据不同需求，通常是  **冷热分层** ：

---

## **① 冷数据（历史全量）推荐：ClickHouse**

适用场景：

* K 线（daily/week/month）
* 分钟线（1min/5min/15min）
* 全市场行情类大表
* 高频因子缓存

优势：

* 列式存储，压缩好
* 读取速度极快（适合回测）
* 支持分布式扩展
* 适合时间序列

---

## **② 热数据（实时、结构化）推荐：PostgreSQL**

适用场景：

* 基本面数据（财务、业绩预告、分红配送等）
* 参考数据（股票列表、指数成分、停复牌信息）
* 系统配置、任务状态、更新日志

优势：

* 关系型结构更清晰
* 支持 JSONB（适合不规则字段）
* 稳定可靠

---

## **③ 轻量化方案（单机小规模）**

如果你希望部署简单：

| 场景               | 推荐             |
| ------------------ | ---------------- |
| K线、分钟线量大    | SQLite + Parquet |
| 财务类、参考类数据 | SQLite           |
| 本地策略开发       | DuckDB           |

**DuckDB + Parquet** 是轻量开发最推荐的组合。

---

# 二、数据结构设计（核心表）

以下为  **生产环境常见的元数据结构** 。

---

## **（1）股票基础信息表：stock_basic**

```sql
ts_code TEXT PRIMARY KEY,
name TEXT,
area TEXT,
industry TEXT,
list_date DATE,
exchange TEXT,
status TEXT,
update_time TIMESTAMP
```

用途：

* 本地缓存 TuShare 的基础元数据
* 所有行情与财务表通过 `ts_code` 外键关联

---

## **（2）日行情表：daily**

适合放入 ClickHouse：

```
ts_code String,
trade_date Date,
open Float64,
high Float64,
low Float64,
close Float64,
pre_close Float64,
change Float64,
pct_chg Float64,
vol Float64,
amount Float64,
PRIMARY KEY (ts_code, trade_date)
```

分区：

```
PARTITION BY toYYYYMM(trade_date)
ORDER BY (ts_code, trade_date)
```

---

## **（3）分钟行情：minute / intraday**

高频策略必须使用 ClickHouse：

```
ts_code String,
trade_time DateTime,
open Float64,
high Float64,
low Float64,
close Float64,
volume Float64,
amount Float64,
PRIMARY KEY(ts_code, trade_time)
```

---

## **（4）财务数据表（按 report_date 分区）**

```
ts_code TEXT,
ann_date DATE,
f_ann_date DATE,
end_date DATE,
revenue Float,
profit Float,
roe Float,
...
PRIMARY KEY(ts_code, end_date, ann_date)
```

---

## **（5）更新日志表（DDL）**

用于保证增量更新：

```
table_name TEXT PRIMARY KEY,
last_date TEXT,
last_update TIMESTAMP
```

此表非常关键，用于所有增量任务判断“拉到哪里”。

---

# 三、数据同步与增量更新方案

推荐使用 **Airflow / Prefect / APScheduler** 建任务调度。

---

# **① 股票基础信息（每日）**

任务：

* 每日全量更新 `stock_basic`

逻辑：

```
truncate → fetch → insert
```

---

# **② 日行情（增量）**

任务：

* 每日收盘后更新

伪代码：

```python
last_day = log["daily"]
for ts_code in stock_list:
    df = pro.daily(ts_code=ts_code, start_date=last_day+1)
    insert(df)
log.update("daily", today)
```

---

# **③ 分钟行情（增量）**

由于体量大，建议：

* 当日分分钟实时抓（每分钟跑一次）
* 收盘后再补齐一次

---

# **④ 财务数据（定期）**

财务数据不会天天变化，可按季更新：

* 每季度第一个月跑全量
* 平时只跑 **ann_date >= last_update** 的增量

---

# 四、API 层设计（对策略提供数据服务）

推荐由 **FastAPI** 提供统一接口，比如：

```
/daily?ts_code=000001.SZ&start=20210101&end=20250101
/minute?ts_code=000001.SZ&freq=1min&limit=500
/finance?ts_code=000001.SZ&type=income
```

前端或策略端不直接读数据库，而是通过这一层访问，可减少耦合并保证安全。

---

# 五、数据校验机制（生产必备）

防止数据错误导致策略误判：

### ① 断点扫描

* 找出缺失的 trade_date
* 找出分钟线不连续的区段

### ② 异常值检测

* 涨跌幅 > 20%（非科创）要报警
* 分钟线跳变超过 ATR×5 要报警

### ③ 校验重复数据

* 同一天不得重复记录
* 同一 timestamp 只能有一条分钟线

---

# 六、性能与容量优化建议

### 1. ClickHouse 优化

* 按日期分区
* 按 (ts_code, timestamp) 排序
* ZSTD 压缩
* 使用 `MergeTree`

### 2. Parquet + DuckDB 优化

* 用 Parquet 分年 / 分月存
* DuckDB 可直接 SQL 查询 Parquet，无需导入（极快）

### 3. PostgreSQL 优化

* 财务类表加索引
* 避免存大表
* 定期 VACUUM

---

# 七、推荐的整体架构图（面向生产）

```
TuShare Pro → ETL → 本地存储层
                          ├ ClickHouse（行情）
                          ├ PostgreSQL（基础/财务）
                          ├ Parquet（本地备份）
FastAPI → 统一数据服务 → 量化策略（回测/实时）
Scheduler（Airflow）→ 每日增量更新
Logger → 任务状态与异常报警
```

这是当前业内主流、稳定、可扩展的架构。

---

# 📌 如你需要，我可以继续帮你做：

### ✔️ 完整数据库 schema（全部表结构）

### ✔️ Python 全量 + 增量更新脚本（可直接用）

### ✔️ FastAPI 数据服务的实际工程模板

### ✔️ Docker 版一键部署方案

### ✔️ 数据监控 dashboard（Grafana + Prometheus）

### ✔️ 为你的“金融面板”做全自动数据基础设施

你想让我继续生成哪部分？
