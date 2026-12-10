# 通用配置表 (user_config)

## 概述

`user_config` 表是一个通用的配置存储表，用于存储用户的各种配置信息，包括：
- 看板指数概览配置
- 指数查询默认配置
- 指数同步设置配置
- 指数显示设置配置
- 其他指数相关配置

## 表结构

### 主要字段

| 字段 | 类型 | 说明 |
|------|------|------|
| id | BIGSERIAL | 主键ID |
| user_id | UUID | 用户ID（NULL表示全局默认配置） |
| config_type | VARCHAR(100) | 配置类型（区分不同配置场景） |
| config_key | VARCHAR(100) | 配置键（同一用户同一类型下唯一，默认'default'） |
| config_value | JSONB | 配置值（灵活的JSON格式数据） |
| is_active | BOOLEAN | 是否启用 |
| is_default | BOOLEAN | 是否为默认配置 |
| description | TEXT | 配置描述 |
| version | INTEGER | 配置版本 |
| created_at | TIMESTAMP | 创建时间 |
| updated_at | TIMESTAMP | 更新时间 |

## 配置类型 (config_type)

### 1. dashboard_index_overview
**看板指数概览配置**

用于配置看板页面显示的指数列表和显示选项。

**config_value 结构：**
```json
{
  "ts_codes": ["000001.SH", "000300.SH", "000905.SH"],
  "sort_order": {
    "000001.SH": 1,
    "000300.SH": 2,
    "000905.SH": 3
  },
  "display_options": {
    "show_volume": true,
    "show_turnover": true,
    "show_pe": true,
    "show_pb": true,
    "show_ytd": true
  }
}
```

### 2. index_daily_query
**指数日线查询默认配置**

用于配置指数日线查询的默认参数。

**config_value 结构：**
```json
{
  "default_ts_codes": ["000001.SH", "000300.SH"],
  "default_date_range": {
    "start_days": 30,
    "end_days": 0
  },
  "default_limit": 1000
}
```

### 3. index_weekly_query
**指数周线查询默认配置**

用于配置指数周线查询的默认参数。

**config_value 结构：**
```json
{
  "default_ts_codes": [],
  "default_date_range": {
    "start_days": 90,
    "end_days": 0
  },
  "default_limit": 1000
}
```

### 4. index_dailybasic_query
**大盘指数每日指标查询配置**

用于配置大盘指数每日指标查询的默认参数。

**config_value 结构：**
```json
{
  "default_ts_codes": [],
  "default_date_range": {
    "start_days": 30,
    "end_days": 0
  }
}
```

### 5. index_global_query
**国际指数查询配置**

用于配置国际指数查询的默认参数。

**config_value 结构：**
```json
{
  "default_ts_codes": [],
  "default_date_range": {
    "start_days": 30,
    "end_days": 0
  }
}
```

### 6. index_factor_query
**指数技术因子查询配置**

用于配置指数技术因子查询的默认参数。

**config_value 结构：**
```json
{
  "default_ts_codes": [],
  "default_trade_date": "YYYY-MM-DD",
  "default_date_range": {
    "start_days": 30,
    "end_days": 0
  }
}
```

### 7. sw_daily_query
**申万行业日线查询配置**

用于配置申万行业日线查询的默认参数。

**config_value 结构：**
```json
{
  "default_ts_codes": [],
  "default_date_range": {
    "start_days": 30,
    "end_days": 0
  }
}
```

### 8. index_sync_settings
**指数同步设置配置**

用于配置指数数据同步的相关设置。

**config_value 结构：**
```json
{
  "auto_sync": false,
  "sync_interval": 3600,
  "default_date_range": {
    "start_days": 365,
    "end_days": 0
  },
  "batch_size": 10
}
```

### 9. index_display_settings
**指数显示设置配置**

用于配置指数列表的显示选项。

**config_value 结构：**
```json
{
  "columns": ["ts_code", "trade_date", "close", "pct_chg"],
  "page_size": 20,
  "sort_field": "trade_date",
  "sort_order": "desc"
}
```

### 10. index_alert_settings
**指数预警设置配置**

用于配置指数预警规则。

**config_value 结构：**
```json
{
  "alerts": [
    {
      "ts_code": "000001.SH",
      "condition": "pct_chg > 5",
      "enabled": true
    }
  ],
  "notification_enabled": true
}
```

## 配置键 (config_key)

- `default`: 默认配置
- `custom_1`, `custom_2`, ...: 自定义配置
- `query_preset_1`, `query_preset_2`, ...: 查询预设
- `sync_preset_1`, `sync_preset_2`, ...: 同步预设

## 用户ID (user_id)

- `NULL`: 全局默认配置（所有用户共享）
- `UUID`: 用户特定配置（仅该用户可见和使用）

## 使用示例

### 查询用户的看板配置

```sql
-- 优先返回用户配置，如果没有则返回全局默认配置
SELECT * FROM public.user_config
WHERE config_type = 'dashboard_index_overview'
  AND (
    (user_id = '用户ID' AND is_default = TRUE AND is_active = TRUE)
    OR (user_id IS NULL AND is_default = TRUE AND is_active = TRUE)
  )
ORDER BY user_id NULLS LAST
LIMIT 1;
```

### 查询配置值中的数组

```sql
-- 获取看板配置中的指数代码列表
SELECT jsonb_array_elements_text(config_value->'ts_codes') as ts_code
FROM public.user_config
WHERE config_type = 'dashboard_index_overview'
  AND is_default = TRUE
  AND is_active = TRUE
LIMIT 1;
```

### 更新配置值

```sql
-- 更新看板配置的指数代码列表
UPDATE public.user_config
SET config_value = jsonb_set(
  config_value,
  '{ts_codes}',
  '["000001.SH", "000300.SH"]'::jsonb
),
updated_at = CURRENT_TIMESTAMP
WHERE config_type = 'dashboard_index_overview'
  AND config_key = 'default'
  AND user_id IS NULL;
```

### 设置默认配置

```sql
-- 先将其他配置的is_default设为false
UPDATE public.user_config
SET is_default = FALSE
WHERE config_type = 'dashboard_index_overview'
  AND user_id = '用户ID'
  AND is_default = TRUE;

-- 然后设置新的默认配置
UPDATE public.user_config
SET is_default = TRUE
WHERE id = 配置ID;
```

## 扩展新配置类型

要添加新的配置类型，只需：

1. 在 `config_type` 字段中使用新的类型名称
2. 定义该类型的 `config_value` JSONB 结构
3. 在应用代码中处理该配置类型的数据结构

无需修改数据库表结构，体现了通用配置表的灵活性。

## 注意事项

1. **唯一性约束**：同一用户同一配置类型下，`config_key` 必须唯一
2. **默认配置**：每个用户每种配置类型只能有一个 `is_default = TRUE` 的配置
3. **JSONB 查询**：使用 PostgreSQL 的 JSONB 操作符进行查询和更新
4. **性能优化**：对于频繁查询的 JSONB 字段，可以考虑创建 GIN 索引
5. **版本管理**：通过 `version` 字段管理配置的版本，便于配置迁移和兼容性处理






