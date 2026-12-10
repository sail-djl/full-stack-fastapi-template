"""
脚本功能：获取并输出东方财富网所有港股指数实时行情数据
接口：ak.stock_hk_index_spot_em()
输出文件：E:\finance\1-guide\z-akshare\指数\stock_hk_index_spot_em.csv
"""

import akshare as ak
import pandas as pd
import os
from datetime import datetime

def main():
    # 设置输出目录
    output_dir = r"E:\finance\1-guide\z-akshare\指数"
    if not os.path.exists(output_dir):
        os.makedirs(output_dir)
        
    output_file = os.path.join(output_dir, "stock_hk_index_spot_em.csv")
    
    print(f"[{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}] 开始获取港股指数数据...")
    
    try:
        # 获取数据
        df = ak.stock_hk_index_spot_em()
        
        if df is None or df.empty:
            print("❌ 获取数据为空！")
            return
            
        print(f"✅ 成功获取 {len(df)} 条数据")
        
        # 打印列名以便确认
        print(f"数据列名: {df.columns.tolist()}")
        
        # 保存到CSV，解决中文乱码问题
        df.to_csv(output_file, index=False, encoding='utf-8-sig')
        print(f"✅ 数据已保存至: {output_file}")
        
        # 打印前10条和后10条数据预览
        print("\n=== 数据预览 (前5条) ===")
        print(df.head(5).to_string())
        
        print("\n=== 数据预览 (后5条) ===")
        print(df.tail(5).to_string())
        
    except Exception as e:
        print(f"❌ 发生错误: {str(e)}")

if __name__ == "__main__":
    main()
