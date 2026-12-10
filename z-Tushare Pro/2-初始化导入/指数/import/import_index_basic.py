"""
指数基础信息数据导入脚本
用于将 Tushare Pro 的 index_basic 数据导入到 PostgreSQL 数据库
"""

import tushare as ts
import pandas as pd
from sqlalchemy import create_engine, text
from datetime import datetime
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


def fetch_index_basic(pro, market=None):
    """从 Tushare Pro 获取指数基础信息"""
    try:
        print(f"\n正在从 Tushare Pro 获取指数基础信息...")
        if market:
            print(f"筛选条件: market={market}")
            df = pro.index_basic(market=market)
        else:
            df = pro.index_basic()
        
        if df is None or df.empty:
            print("✗ 未获取到数据")
            return None
        
        print(f"✓ 成功获取 {len(df)} 条指数数据")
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
    date_columns = ['base_date', 'list_date', 'exp_date']
    for col in date_columns:
        if col in df_transformed.columns:
            df_transformed[col] = pd.to_datetime(
                df_transformed[col], 
                format='%Y%m%d', 
                errors='coerce'
            )
    
    # 重命名 desc 字段为 desc_text（避免 SQL 关键字冲突）
    if 'desc' in df_transformed.columns:
        df_transformed.rename(columns={'desc': 'desc_text'}, inplace=True)
    
    # 确保数值字段类型正确
    if 'base_point' in df_transformed.columns:
        df_transformed['base_point'] = pd.to_numeric(
            df_transformed['base_point'], 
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
        
        # 确保所有必需的字段都存在，如果不存在则添加空列
        required_fields = [
            'ts_code', 'name', 'fullname', 'market', 'publisher', 'index_type', 'category',
            'base_date', 'base_point', 'list_date', 'exp_date', 'weight_rule', 'desc_text'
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
                        INSERT INTO index.index_basic (
                            ts_code, name, fullname, market, publisher, index_type, category,
                            base_date, base_point, list_date, exp_date, weight_rule, desc_text
                        ) VALUES (
                            :ts_code, :name, :fullname, :market, :publisher, :index_type, :category,
                            :base_date, :base_point, :list_date, :exp_date, :weight_rule, :desc_text
                        )
                        ON CONFLICT (ts_code) 
                        DO UPDATE SET
                            name = EXCLUDED.name,
                            fullname = EXCLUDED.fullname,
                            market = EXCLUDED.market,
                            publisher = EXCLUDED.publisher,
                            index_type = EXCLUDED.index_type,
                            category = EXCLUDED.category,
                            base_date = EXCLUDED.base_date,
                            base_point = EXCLUDED.base_point,
                            list_date = EXCLUDED.list_date,
                            exp_date = EXCLUDED.exp_date,
                            weight_rule = EXCLUDED.weight_rule,
                            desc_text = EXCLUDED.desc_text,
                            update_time = CURRENT_TIMESTAMP
                    """)
                    conn.execute(sql, record)
                    conn.commit()
                    success_count += 1
                except Exception as e:
                    error_count += 1
                    if error_count <= 5:  # 只显示前5个错误
                        print(f"  错误: 导入 {record.get('ts_code', 'N/A')} 失败: {e}")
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


def verify_data(engine):
    """验证导入的数据"""
    try:
        with engine.connect() as conn:
            result = conn.execute(text("""
                SELECT 
                    COUNT(*) as total_count,
                    COUNT(DISTINCT market) as market_count,
                    COUNT(DISTINCT category) as category_count,
                    MIN(list_date) as earliest_date,
                    MAX(list_date) as latest_date
                FROM index.index_basic
            """))
            
            row = result.fetchone()
            if row:
                print("\n" + "=" * 50)
                print("数据统计")
                print("=" * 50)
                print(f"总记录数: {row[0]}")
                print(f"市场数量: {row[1]}")
                print(f"类别数量: {row[2]}")
                print(f"最早日期: {row[3]}")
                print(f"最新日期: {row[4]}")
                print("=" * 50)
                
    except Exception as e:
        print(f"验证数据时出错: {e}")


def main():
    """主函数"""
    print("=" * 50)
    print("指数基础信息数据导入脚本")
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
    
    # 4. 获取数据（可以指定 market 参数，如 market='SW' 只获取申万指数）
    market = None  # 设置为 None 获取全部，或设置为 'SW', 'SSE', 'SZSE' 等
    df = fetch_index_basic(pro, market=market)
    if df is None:
        return
    
    # 5. 转换数据
    df_transformed = transform_data(df)
    if df_transformed is None:
        return
    
    # 6. 导入数据
    if not import_to_database(engine, df_transformed):
        return
    
    # 7. 验证数据
    verify_data(engine)
    
    print("\n✓ 导入任务完成！")


if __name__ == "__main__":
    main()

