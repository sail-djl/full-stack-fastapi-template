"""
脚本功能：演示如何使用 stock_hk_index_daily_sina 获取港股指数历史数据
接口：ak.stock_hk_index_daily_sina(symbol="...")
"""

import akshare as ak
import pandas as pd
from datetime import datetime

def get_sina_history(symbol, name):
    print(f"\n[{datetime.now().strftime('%H:%M:%S')}] 正在获取 {name} ({symbol}) 的历史数据...")
    try:
        df = ak.stock_hk_index_daily_sina(symbol=symbol)
        
        if df is None or df.empty:
            print(f"❌ {name} ({symbol}) 获取数据为空")
            return

        print(f"✅ 成功获取 {len(df)} 条记录")
        print(f"数据列名: {df.columns.tolist()}")
        print("--- 前5条数据 ---")
        print(df.head(5).to_string())
        print("--- 后5条数据 ---")
        print(df.tail(5).to_string())
        
        # 简单保存一下以便查看
        output_file = f"E:\\finance\\1-guide\\z-akshare\\指数\\history_sina_{symbol}.csv"
        df.to_csv(output_file, index=False, encoding='utf-8-sig')
        print(f"文件已保存: {output_file}")
        
    except Exception as e:
        print(f"❌ 获取 {name} ({symbol}) 失败: {e}")

def main():
    # 示例1: 恒生指数 (通常代码为 HSI)
    get_sina_history(symbol="HSI", name="恒生指数")

    # 示例2: 恒生科技指数 (通常代码为 HSTECH)
    get_sina_history(symbol="HSTECH", name="恒生科技指数")

    # 示例3: 文档中的示例代码 CES100 (中华港股通精选100)
    get_sina_history(symbol="CES100", name="中华港股通精选100")

if __name__ == "__main__":
    main()
