import akshare as ak
import pandas as pd

try:
    print("正在获取东方财富港股指数实时行情...")
    df = ak.stock_hk_index_spot_em()
    # Search for '恒生' in the dataframe
    # The columns might be '名称', 'name', etc. Let's look at the first few rows or search broadly
    print("Columns:", df.columns.tolist())
    
    # Filter for HSI related
    hsi_related = df[df.astype(str).apply(lambda x: x.str.contains('恒生', na=False)).any(axis=1)]
    
    if not hsi_related.empty:
        print(f"\n找到 {len(hsi_related)} 个与'恒生'相关的指数:")
        print(hsi_related[['代码', '名称', '最新价', '涨跌幅']].head(10).to_string())
    else:
        print("未找到名称中包含'恒生'的指数。")

except Exception as e:
    print(f"Error checking stock_hk_index_spot_em: {e}")

try:
    print("\n正在获取新浪财经港股指数实时行情...")
    df_sina = ak.stock_hk_index_spot_sina()
    print("Columns:", df_sina.columns.tolist())
    hsi_related_sina = df_sina[df_sina.astype(str).apply(lambda x: x.str.contains('恒生', na=False)).any(axis=1)]
    if not hsi_related_sina.empty:
        print(f"\n找到 {len(hsi_related_sina)} 个与'恒生'相关的指数 (Sina):")
        print(hsi_related_sina[['symbol', 'name', 'lasttrade', 'changepercent']].head(10).to_string())
except Exception as e:
    print(f"Error checking stock_hk_index_spot_sina: {e}")
