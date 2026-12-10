"""
易方达中证1000ETF联接C（016631.OF）净值数据导入脚本
用于将 Tushare Pro 的 fund_nav 数据导入到 PostgreSQL 数据库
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
# 脚本在 公募基金/import/ 目录，config.py 在 2-库表设计/ 目录
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '../..'))
from config import TUSHARE_TOKEN, TUSHARE_API_URL, db_config

# 基金代码配置
FUND_CODE = '016631.OF'  # 易方达中证1000ETF联接C
FUND_NAME = '易方达中证1000ETF联接C'

# 数据追溯配置（最小日期：2015年1月1日）
MIN_NAV_DATE = '20220701'  # 基金成立日期：2022-07-01（如不准确，请根据实际情况调整）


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


def get_last_nav_date(engine, ts_code):
    """获取数据库中该基金的最后净值日期"""
    try:
        with engine.connect() as conn:
            result = conn.execute(text("""
                SELECT MAX(nav_date) as last_date
                FROM fund.fund_nav
                WHERE ts_code = :ts_code
            """), {"ts_code": ts_code})
            
            row = result.fetchone()
            if row and row[0]:
                return row[0]
            return None
    except Exception as e:
        print(f"  警告: 获取最后净值日期失败: {e}")
        return None


def fetch_fund_nav(pro, ts_code, start_date=None, end_date=None):
    """从 Tushare Pro 获取基金净值"""
    try:
        print(f"\n正在从 Tushare Pro 获取基金净值...")
        print(f"基金代码: {ts_code}")
        
        params = {'ts_code': ts_code}
        if start_date:
            params['start_date'] = start_date
            print(f"开始日期: {start_date}")
        if end_date:
            params['end_date'] = end_date
            print(f"结束日期: {end_date}")
        
        df = pro.fund_nav(**params)
        
        if df is None or df.empty:
            print("✗ 未获取到数据")
            return None
        
        print(f"✓ 成功获取 {len(df)} 条净值数据")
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
    date_columns = ['nav_date', 'ann_date']
    for col in date_columns:
        if col in df_transformed.columns:
            df_transformed[col] = pd.to_datetime(
                df_transformed[col], 
                format='%Y%m%d', 
                errors='coerce'
            )
    
    # 确保数值字段类型正确
    numeric_columns = ['unit_nav', 'accum_nav', 'accum_div', 'adj_nav', 
                       'net_asset', 'total_netasset']
    for col in numeric_columns:
        if col in df_transformed.columns:
            df_transformed[col] = pd.to_numeric(
                df_transformed[col], 
                errors='coerce'
            )
    
    # 计算涨跌幅（相对于前一交易日）
    # 需要先按日期排序，然后按基金代码分组计算
    if 'unit_nav' in df_transformed.columns and 'ts_code' in df_transformed.columns:
        df_transformed = df_transformed.sort_values(['ts_code', 'nav_date'])
        # 计算相对于前一交易日的涨跌幅
        df_transformed['pct_chg'] = df_transformed.groupby('ts_code')['unit_nav'].pct_change() * 100
    
    print("✓ 数据转换完成")
    return df_transformed


def import_to_database(engine, df):
    """导入数据到 PostgreSQL"""
    if df is None or df.empty:
        print("✗ 没有数据可导入")
        return False
    
    try:
        print("\n正在导入数据到数据库...")
        
        # 数据去重：按 ts_code + nav_date 去重
        original_count = len(df)
        df = df.drop_duplicates(subset=['ts_code', 'nav_date'], keep='last')
        if len(df) < original_count:
            print(f"  去重: {original_count} 条 -> {len(df)} 条（去除 {original_count - len(df)} 条重复数据）")
        
        # 确保所有必需的字段都存在
        required_fields = [
            'ts_code', 'nav_date', 'ann_date', 'unit_nav', 'accum_nav',
            'accum_div', 'adj_nav', 'pct_chg', 'net_asset', 'total_netasset'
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
                        INSERT INTO fund.fund_nav (
                            ts_code, nav_date, ann_date, unit_nav, accum_nav,
                            accum_div, adj_nav, pct_chg, net_asset, total_netasset
                        ) VALUES (
                            :ts_code, :nav_date, :ann_date, :unit_nav, :accum_nav,
                            :accum_div, :adj_nav, :pct_chg, :net_asset, :total_netasset
                        )
                        ON CONFLICT (ts_code, nav_date) 
                        DO UPDATE SET
                            ann_date = EXCLUDED.ann_date,
                            unit_nav = EXCLUDED.unit_nav,
                            accum_nav = EXCLUDED.accum_nav,
                            accum_div = EXCLUDED.accum_div,
                            adj_nav = EXCLUDED.adj_nav,
                            pct_chg = EXCLUDED.pct_chg,
                            net_asset = EXCLUDED.net_asset,
                            total_netasset = EXCLUDED.total_netasset,
                            update_time = CURRENT_TIMESTAMP
                    """)
                    conn.execute(sql, record)
                    conn.commit()
                    success_count += 1
                except Exception as e:
                    error_count += 1
                    if error_count <= 5:  # 只显示前5个错误
                        print(f"  错误: 导入 {record.get('nav_date', 'N/A')} 失败: {e}")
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
                    MIN(nav_date) as earliest_date,
                    MAX(nav_date) as latest_date,
                    MAX(unit_nav) as max_unit_nav,
                    MIN(unit_nav) as min_unit_nav,
                    MAX(pct_chg) as max_pct_chg,
                    MIN(pct_chg) as min_pct_chg
                FROM fund.fund_nav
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
                    print(f"最高单位净值: {row[3]:.4f}")
                    print(f"最低单位净值: {row[4]:.4f}")
                if row[5] and row[6]:
                    print(f"最大涨跌幅: {row[5]:.4f}%")
                    print(f"最小涨跌幅: {row[6]:.4f}%")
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
    print(f"{FUND_NAME}（{FUND_CODE}）净值数据导入脚本")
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
    
    # 4. 获取数据库中最后的净值日期（用于增量更新）
    last_date = get_last_nav_date(engine, FUND_CODE)
    if last_date:
        print(f"\n数据库中最后净值日期: {last_date}")
        # 从最后净值日期的下一天开始获取
        start_date = (last_date + timedelta(days=1)).strftime('%Y%m%d')
        print(f"将从 {start_date} 开始获取数据")
    else:
        print(f"\n数据库中暂无数据，将从基金成立日期 {MIN_NAV_DATE} 开始获取数据")
        start_date = MIN_NAV_DATE
    
    # 确保 start_date 不早于基金成立日期
    if start_date and start_date < MIN_NAV_DATE:
        print(f"\n提示: 调整开始日期为基金成立日期 {MIN_NAV_DATE}")
        start_date = MIN_NAV_DATE
    
    # 5. 获取数据
    end_date = None  # 可以设置为当前日期或特定日期，None 表示获取到最新
    df = fetch_fund_nav(pro, FUND_CODE, start_date=start_date, end_date=end_date)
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
    verify_data(engine, FUND_CODE)
    
    print("\n✓ 导入任务完成！")


if __name__ == "__main__":
    main()















