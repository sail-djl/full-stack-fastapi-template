"""
沪深300（000300.SH）日线行情数据导入脚本
用于将 Tushare Pro 的 index_daily 数据导入到 PostgreSQL 数据库
"""

import tushare as ts
import pandas as pd
from sqlalchemy import create_engine, text
from datetime import datetime, timedelta
import os
import sys

# 设置 Windows 控制台编码
if sys.platform == 'win32':
    import io
    sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8', errors='replace')

# 导入统一配置文件
# 脚本在 指数/import/ 目录，config.py 在 2-库表设计/ 目录
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '../..'))
from config import TUSHARE_TOKEN, TUSHARE_API_URL, db_config

# 指数代码配置
INDEX_CODE = '000300.SH'  # 沪深300
INDEX_NAME = '沪深300'

# 数据追溯配置（最小日期：2015年1月1日）
MIN_TRADE_DATE = '20150101'  # 数据追溯起点：2015年1月1日


def connect_database():
    """连接 PostgreSQL 数据库（使用统一配置）"""
    try:
        # 验证配置
        if not db_config.validate():
            print("✗ 数据库配置不完整")
            print("\n请设置环境变量或修改配置文件：")
            print("  POSTGRES_HOST 或 POSTGRES_SERVER")
            print("  POSTGRES_PORT")
            print("  POSTGRES_USER")
            print("  POSTGRES_PASSWORD")
            print("  POSTGRES_DB 或 POSTGRES_DATABASE")
            return None
        
        # 使用配置文件中的连接字符串
        connection_string = db_config.get_connection_string()
        
        engine = create_engine(connection_string)
        # 测试连接
        with engine.connect() as conn:
            conn.execute(text("SELECT 1"))
        print("✓ 数据库连接成功")
        return engine
    except Exception as e:
        print(f"✗ 数据库连接失败: {e}")
        print("\n请检查数据库配置：")
        print(f"  Host: {db_config.HOST}")
        print(f"  Port: {db_config.PORT}")
        print(f"  Database: {db_config.DATABASE}")
        print(f"  User: {db_config.USER}")
        print("1. 数据库服务是否启动")
        print("2. 连接参数是否正确")
        return None


def get_last_trade_date(engine, ts_code):
    """获取数据库中该指数的最后交易日期"""
    try:
        with engine.connect() as conn:
            result = conn.execute(text("""
                SELECT MAX(trade_date) as last_date
                FROM index.index_daily
                WHERE ts_code = :ts_code
            """), {"ts_code": ts_code})
            
            row = result.fetchone()
            if row and row[0]:
                return row[0]
            return None
    except Exception as e:
        print(f"  警告: 获取最后交易日期失败: {e}")
        return None


def fetch_index_daily(pro, ts_code, start_date=None, end_date=None):
    """从 Tushare Pro 获取指数日线行情"""
    try:
        print(f"\n正在从 Tushare Pro 获取指数日线行情...")
        print(f"指数代码: {ts_code}")
        
        params = {'ts_code': ts_code}
        if start_date:
            params['start_date'] = start_date
            print(f"开始日期: {start_date}")
        if end_date:
            params['end_date'] = end_date
            print(f"结束日期: {end_date}")
        
        df = pro.index_daily(**params)
        
        if df is None or df.empty:
            print("✗ 未获取到数据")
            return None
        
        print(f"✓ 成功获取 {len(df)} 条日线行情数据")
        return df
    except Exception as e:
        print(f"✗ 获取数据失败: {e}")
        return None


def transform_data(df):
    """数据转换和清洗"""
    if df is None or df.empty:
        return None
    
    print("\n正在转换数据格式...")
    
    # 创建副本
    df_transformed = df.copy()
    
    # 转换日期字段（Tushare 返回的是字符串格式 YYYYMMDD）
    if 'trade_date' in df_transformed.columns:
        df_transformed['trade_date'] = pd.to_datetime(
            df_transformed['trade_date'], 
            format='%Y%m%d', 
            errors='coerce'
        )
    
    # 确保数值字段类型正确
    numeric_columns = ['close', 'open', 'high', 'low', 'pre_close', 'change', 
                       'pct_chg', 'vol', 'amount']
    for col in numeric_columns:
        if col in df_transformed.columns:
            df_transformed[col] = pd.to_numeric(
                df_transformed[col], 
                errors='coerce'
            )
    
    print("✓ 数据转换完成")
    return df_transformed


def import_to_database(engine, df):
    """导入数据到 PostgreSQL"""
    if df is None or df.empty:
        print("✗ 没有数据可导入")
        return False
    
    try:
        print("\n正在导入数据到数据库...")
        
        # 确保所有必需的字段都存在
        required_fields = [
            'ts_code', 'trade_date', 'close', 'open', 'high', 'low',
            'pre_close', 'change', 'pct_chg', 'vol', 'amount'
        ]
        
        # 添加缺失的列（填充为 None）
        for field in required_fields:
            if field not in df.columns:
                df[field] = None
        
        # 转换 NaN 为 None（PostgreSQL 需要 NULL）
        df = df.replace({pd.NA: None, pd.NaT: None})
        df = df.where(pd.notnull(df), None)
        
        # 使用批量插入，ON CONFLICT 处理重复数据
        records = df[required_fields].to_dict('records')
        
        success_count = 0
        error_count = 0
        
        with engine.connect() as conn:
            for record in records:
                try:
                    sql = text("""
                        INSERT INTO index.index_daily (
                            ts_code, trade_date, close, open, high, low,
                            pre_close, change, pct_chg, vol, amount
                        ) VALUES (
                            :ts_code, :trade_date, :close, :open, :high, :low,
                            :pre_close, :change, :pct_chg, :vol, :amount
                        )
                        ON CONFLICT (ts_code, trade_date) 
                        DO UPDATE SET
                            close = EXCLUDED.close,
                            open = EXCLUDED.open,
                            high = EXCLUDED.high,
                            low = EXCLUDED.low,
                            pre_close = EXCLUDED.pre_close,
                            change = EXCLUDED.change,
                            pct_chg = EXCLUDED.pct_chg,
                            vol = EXCLUDED.vol,
                            amount = EXCLUDED.amount,
                            update_time = CURRENT_TIMESTAMP
                    """)
                    conn.execute(sql, record)
                    conn.commit()
                    success_count += 1
                except Exception as e:
                    error_count += 1
                    if error_count <= 5:  # 只显示前5个错误
                        print(f"  错误: 导入 {record.get('trade_date', 'N/A')} 失败: {e}")
                    elif error_count == 6:
                        print(f"  ... 更多错误已省略 ...")
            
        print(f"✓ 数据导入完成")
        print(f"  成功: {success_count} 条")
        if error_count > 0:
            print(f"  失败: {error_count} 条")
        
        return True
        
    except Exception as e:
        print(f"✗ 数据导入失败: {e}")
        return False


def verify_data(engine, ts_code):
    """验证导入的数据"""
    try:
        with engine.connect() as conn:
            result = conn.execute(text("""
                SELECT 
                    COUNT(*) as total_count,
                    MIN(trade_date) as earliest_date,
                    MAX(trade_date) as latest_date,
                    MAX(close) as max_close,
                    MIN(close) as min_close
                FROM index.index_daily
                WHERE ts_code = :ts_code
            """), {"ts_code": ts_code})
            
            row = result.fetchone()
            if row:
                print("\n" + "=" * 50)
                print("数据统计")
                print("=" * 50)
                print(f"总记录数: {row[0]}")
                print(f"最早日期: {row[1]}")
                print(f"最新日期: {row[2]}")
                if row[3] and row[4]:
                    print(f"最高点位: {row[3]:.2f}")
                    print(f"最低点位: {row[4]:.2f}")
                print("=" * 50)
                
    except Exception as e:
        print(f"验证数据时出错: {e}")


def format_date(date):
    """格式化日期为 YYYYMMDD 格式"""
    if isinstance(date, datetime):
        return date.strftime('%Y%m%d')
    elif isinstance(date, str):
        return date.replace('-', '')
    return date


def main():
    """主函数"""
    print("=" * 50)
    print(f"{INDEX_NAME}（{INDEX_CODE}）日线行情数据导入脚本")
    print("=" * 50)
    
    # 1. 检查 Tushare Token 配置
    if not TUSHARE_TOKEN:
        print("✗ Tushare Token 未配置")
        print("  请检查 1-token/token.txt 文件是否存在且包含有效的 token")
        return
    
    print(f"✓ Token 读取成功: {TUSHARE_TOKEN[:10]}...")
    
    # 2. 初始化 Tushare Pro API（使用统一配置）
    try:
        pro = ts.pro_api("import_token")
        pro._DataApi__token = TUSHARE_TOKEN
        pro._DataApi__http_url = TUSHARE_API_URL
        print(f"✓ Tushare Pro API 初始化成功")
        print(f"  API URL: {TUSHARE_API_URL}")
    except Exception as e:
        print(f"✗ Tushare Pro API 初始化失败: {e}")
        return
    
    # 3. 连接数据库
    engine = connect_database()
    if not engine:
        return
    
    # 4. 获取数据库中最后的交易日期（用于增量更新）
    last_date = get_last_trade_date(engine, INDEX_CODE)
    if last_date:
        print(f"\n数据库中最后交易日期: {last_date}")
        # 从最后交易日的下一天开始获取
        start_date = (last_date + timedelta(days=1)).strftime('%Y%m%d')
        print(f"将从 {start_date} 开始获取数据")
    else:
        print("\n数据库中暂无数据，将从 2015年1月1日 开始获取数据（数据追溯起点）")
        start_date = MIN_TRADE_DATE  # 从2015年开始获取数据
    
    # 确保 start_date 不早于最小追溯日期（2015年1月1日）
    if start_date and start_date < MIN_TRADE_DATE:
        print(f"\n提示: 调整开始日期为最小追溯日期 {MIN_TRADE_DATE}")
        start_date = MIN_TRADE_DATE
    
    # 5. 获取数据
    end_date = None  # 可以设置为当前日期或特定日期，None 表示获取到最新
    df = fetch_index_daily(pro, INDEX_CODE, start_date=start_date, end_date=end_date)
    if df is None:
        print("\n提示: 如果没有新数据，可能已经是最新状态")
        return
    
    # 6. 转换数据
    df_transformed = transform_data(df)
    if df_transformed is None:
        return
    
    # 7. 导入数据
    if not import_to_database(engine, df_transformed):
        return
    
    # 8. 验证数据
    verify_data(engine, INDEX_CODE)
    
    print("\n✓ 导入任务完成！")


if __name__ == "__main__":
    main()

