# 数据库配置说明

## 配置文件位置

统一配置文件：`config.py`

所有数据导入脚本都从此配置文件读取数据库连接参数和 Tushare Pro 配置。

## 配置说明

### 数据库配置

数据库配置支持从**环境变量**读取，如果没有设置环境变量，则使用默认值：

| 环境变量 | 默认值 | 说明 |
|---------|--------|------|
| `POSTGRES_HOST` 或 `POSTGRES_SERVER` | `localhost` | 数据库主机地址 |
| `POSTGRES_PORT` | `5432` | 数据库端口 |
| `POSTGRES_USER` | `postgres` | 数据库用户名 |
| `POSTGRES_PASSWORD` | `""` (空字符串) | 数据库密码 |
| `POSTGRES_DB` 或 `POSTGRES_DATABASE` | `finance` | 数据库名称 |

### Tushare Pro 配置

- **Token**: 自动从 `../1-token/token.txt` 文件读取
- **API URL**: 从环境变量 `TUSHARE_API_URL` 读取，默认值为 `http://pro.tushare.nlink.vip`

## 使用方法

### 方法 1：使用环境变量（推荐）

在运行脚本前设置环境变量：

**Windows PowerShell:**
```powershell
$env:POSTGRES_HOST = "localhost"
$env:POSTGRES_PORT = "5432"
$env:POSTGRES_USER = "postgres"
$env:POSTGRES_PASSWORD = "your_password"
$env:POSTGRES_DB = "finance"

# 运行脚本
python 指数\import_index_basic.py
```

**Windows CMD:**
```cmd
set POSTGRES_HOST=localhost
set POSTGRES_PORT=5432
set POSTGRES_USER=postgres
set POSTGRES_PASSWORD=your_password
set POSTGRES_DB=finance

python 指数\import_index_basic.py
```

**Linux/Mac:**
```bash
export POSTGRES_HOST=localhost
export POSTGRES_PORT=5432
export POSTGRES_USER=postgres
export POSTGRES_PASSWORD=your_password
export POSTGRES_DB=finance

python 指数/import_index_basic.py
```

### 方法 2：修改配置文件中的默认值

直接编辑 `config.py` 文件，修改 `DatabaseConfig` 类中的默认值：

```python
class DatabaseConfig:
    HOST = "localhost"  # 修改这里
    PORT = 5432
    USER = "postgres"   # 修改这里
    PASSWORD = "your_password"  # 修改这里
    DATABASE = "finance"  # 修改这里
```

## 验证配置

运行配置文件来验证配置是否正确：

```bash
python config.py
```

这会显示当前的配置信息：
- Tushare Token 状态
- 数据库连接参数
- 配置验证结果
- 连接字符串

## 在导入脚本中使用配置

所有导入脚本都应该这样使用配置：

```python
# 导入配置
import sys
import os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..'))
from config import TUSHARE_TOKEN, TUSHARE_API_URL, db_config

# 使用数据库配置
connection_string = db_config.get_connection_string()
engine = create_engine(connection_string)

# 使用 Tushare 配置
pro = ts.pro_api("tushare_pro")
pro._DataApi__token = TUSHARE_TOKEN
pro._DataApi__http_url = TUSHARE_API_URL
```

## 配置示例

### 示例 1：本地开发环境

```python
# 使用默认配置（localhost）
# 只需设置密码
export POSTGRES_PASSWORD=your_local_password
```

### 示例 2：远程数据库

```python
export POSTGRES_HOST=192.168.1.100
export POSTGRES_PORT=5432
export POSTGRES_USER=finance_user
export POSTGRES_PASSWORD=secure_password
export POSTGRES_DB=finance_db
```

### 示例 3：Docker 环境

```python
export POSTGRES_HOST=db  # Docker 容器名称
export POSTGRES_PORT=5432
export POSTGRES_USER=postgres
export POSTGRES_PASSWORD=postgres
export POSTGRES_DB=finance
```

## 注意事项

1. **安全性**：
   - 不要将包含密码的配置文件提交到版本控制
   - 生产环境建议使用环境变量或密钥管理服务

2. **配置优先级**：
   - 环境变量 > 配置文件默认值
   - 环境变量会覆盖配置文件中的默认值

3. **配置验证**：
   - 运行脚本前可以使用 `python config.py` 验证配置
   - 配置不完整时，脚本会给出明确的错误提示

## 相关文件

- 配置文件：`config.py`
- Token 文件：`../1-token/token.txt`
- 使用示例：`指数/import_index_basic.py`


