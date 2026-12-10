"""
Tushare Pro API 简单测试脚本
用于验证 token 和 API 连接是否正常
"""

import tushare as ts
import os


def read_token():
    """从 token 文件中读取 token"""
    token_file = os.path.join(
        os.path.dirname(os.path.dirname(__file__)),
        "1-token",
        "token.txt"
    )
    
    try:
        with open(token_file, 'r', encoding='utf-8') as f:
            content = f.read()
            # 从文件中提取 token（格式：token是xxx）
            for line in content.split('\n'):
                line = line.strip()
                if 'token是' in line:
                    # 提取 token 后面的内容
                    parts = line.split('token是')
                    if len(parts) > 1:
                        token = parts[1].strip()
                        # 移除可能的标点符号和空格
                        token = token.replace('。', '').replace('.', '').strip()
                        if token:
                            return token
        # 如果没找到，返回 None
        print(f"警告：在 token 文件中未找到 token 信息")
        return None
    except FileNotFoundError:
        print(f"错误：找不到 token 文件: {token_file}")
        print(f"请确保文件路径正确")
        return None
    except Exception as e:
        print(f"读取 token 文件时出错: {e}")
        return None


def test_tushare_api():
    """测试 Tushare Pro API"""
    # 读取 token
    token = read_token()
    
    if not token:
        print("错误：无法读取 token，请检查 token.txt 文件")
        return
    
    print(f"使用 token: {token[:10]}...")  # 只显示前10个字符
    
    try:
        # 初始化 Tushare Pro API
        # 第一个参数可以是任意值（教程中说明）
        pro = ts.pro_api("test_token")
        pro._DataApi__token = token
        pro._DataApi__http_url = 'http://tushare.nlink.vip'
        
        print("\n正在测试 API 连接...")
        print("-" * 50)
        
        # 测试 1: 获取指数基本信息（上证指数）
        print("\n[测试 1] 获取上证指数基本信息...")
        df = pro.index_basic(ts_code='000001.SH')
        if df is not None and not df.empty:
            print("✓ 成功获取指数信息")
            print(df[['ts_code', 'name', 'market', 'publisher']].head())
        else:
            print("✗ 获取指数信息失败或数据为空")
        
        # 测试 2: 获取股票基础信息（可选）
        print("\n[测试 2] 获取股票基础信息（前5条）...")
        try:
            df_stock = pro.stock_basic(exchange='', list_status='L', fields='ts_code,symbol,name,area,industry,list_date')
            if df_stock is not None and not df_stock.empty:
                print("✓ 成功获取股票信息")
                print(f"共获取 {len(df_stock)} 条股票数据")
                print(df_stock.head())
            else:
                print("✗ 获取股票信息失败或数据为空")
        except Exception as e:
            print(f"✗ 获取股票信息时出错: {e}")
        
        # 测试 3: 获取交易日历（可选）
        print("\n[测试 3] 获取交易日历...")
        try:
            df_cal = pro.trade_cal(exchange='SSE', start_date='20250101', end_date='20250131')
            if df_cal is not None and not df_cal.empty:
                print("✓ 成功获取交易日历")
                print(f"2025年1月交易日: {df_cal[df_cal['is_open']==1]['cal_date'].tolist()}")
            else:
                print("✗ 获取交易日历失败或数据为空")
        except Exception as e:
            print(f"✗ 获取交易日历时出错: {e}")
        
        print("\n" + "-" * 50)
        print("测试完成！")
        
    except Exception as e:
        print(f"\n错误：API 调用失败")
        print(f"错误信息: {e}")
        print("\n请检查：")
        print("1. token 是否正确")
        print("2. 网络连接是否正常")
        print("3. Tushare 库是否已安装 (pip install tushare)")


if __name__ == "__main__":
    print("=" * 50)
    print("Tushare Pro API 测试脚本")
    print("=" * 50)
    test_tushare_api()

