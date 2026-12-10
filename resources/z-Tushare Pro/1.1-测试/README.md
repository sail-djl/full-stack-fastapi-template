# Tushare Pro API 测试脚本

## 使用说明

### 1. 安装依赖

首先需要安装 Tushare 库：

```bash
pip install tushare
```

或者使用 requirements.txt：

```bash
pip install -r requirements.txt
```

### 2. 运行测试脚本

```bash
python test_tushare.py
```

### 3. 测试内容

脚本会自动执行以下测试：

1. **指数基本信息测试** - 获取上证指数（000001.SH）的基本信息
2. **股票基础信息测试** - 获取上市股票列表（前5条）
3. **交易日历测试** - 获取2025年1月的交易日历

### 4. 注意事项

- 脚本会自动从 `../1-token/token.txt` 读取 token
- 如果测试失败，请检查：
  - token 是否正确
  - 网络连接是否正常
  - Tushare 库是否已正确安装

### 5. 预期输出

如果一切正常，你应该看到：

```
✓ 成功获取指数信息
✓ 成功获取股票信息
✓ 成功获取交易日历
```


