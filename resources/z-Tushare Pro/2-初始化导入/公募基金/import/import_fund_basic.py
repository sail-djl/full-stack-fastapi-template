"""
公募基金基础信息数据导入脚本
用于将 Tushare Pro 的 fund_basic 数据导入到 PostgreSQL 数据库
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
# 脚本在 公募基金/import/ 目录，config.py 在 2-库表设计/ 目录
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


def fetch_fund_basic(pro, market=None, status=None):
    """从 Tushare Pro 获取公募基金基础信息（单次获取）"""
    try:
        # 构建查询参数
        params = {}
        if market:
            params['market'] = market
        if status:
            params['status'] = status
        
        df = pro.fund_basic(**params)
        
        if df is None or df.empty:
            return None
        
        return df
    except Exception as e:
        print(f"✗ 获取数据失败 (market={market}, status={status}): {e}")
        return None


def fetch_all_fund_basic(pro):
    """分批获取所有公募基金基础信息"""
    print(f"\n正在从 Tushare Pro 分批获取所有公募基金基础信息...")
    
    all_dataframes = []
    fetched_codes = set()  # 记录已获取的基金代码
    
    # 定义所有需要获取的组合
    # 市场：E（场内）、O（场外）、None（全部）
    # 状态：L（上市中）、D（摘牌）、I（发行）、None（全部）
    markets = ['E', 'O']  # 分别获取场内和场外
    statuses = ['L', 'D', 'I']  # 分别获取不同状态
    
    # 策略1：按市场+状态组合获取
    print("\n【策略1】按市场+状态组合获取...")
    for market in markets:
        for status in statuses:
            print(f"  获取数据: market={market}, status={status}...", end=' ')
            df = fetch_fund_basic(pro, market=market, status=status)
            
            if df is not None and not df.empty:
                count = len(df)
                all_dataframes.append(df)
                fetched_codes.update(df['ts_code'].tolist())
                print(f"✓ {count} 条")
                
                # 如果返回15000条（达到上限），可能需要进一步细分
                if count >= 15000:
                    print(f"    ⚠ 达到单次上限15000条，可能存在数据截断")
            else:
                print("✗ 无数据")
    
    # 策略2：获取全部数据作为补充（可能包含遗漏的数据）
    print("\n【策略2】获取全部数据作为补充...", end=' ')
    df_all = fetch_fund_basic(pro, market=None, status=None)
    if df_all is not None and not df_all.empty:
        count = len(df_all)
        all_dataframes.append(df_all)
        fetched_codes.update(df_all['ts_code'].tolist())
        print(f"✓ {count} 条")
        
        if count >= 15000:
            print(f"    ⚠ 达到单次上限15000条，可能存在数据截断")
    
    # 策略3：如果全部数据达到上限，尝试按市场分别获取全部（可能包含其他状态）
    if df_all is not None and len(df_all) >= 15000:
        print("\n【策略3】按市场分别获取全部数据（可能包含其他状态）...")
        for market in ['E', 'O']:
            print(f"  获取数据: market={market}, status=None...", end=' ')
            df_market = fetch_fund_basic(pro, market=market, status=None)
            if df_market is not None and not df_market.empty:
                count = len(df_market)
                all_dataframes.append(df_market)
                fetched_codes.update(df_market['ts_code'].tolist())
                print(f"✓ {count} 条")
                if count >= 15000:
                    print(f"    ⚠ 达到单次上限15000条，可能存在数据截断")
            else:
                print("✗ 无数据")
    
    if not all_dataframes:
        print("✗ 未获取到任何数据")
        return None
    
    # 合并所有数据
    print(f"\n正在合并数据...")
    df_combined = pd.concat(all_dataframes, ignore_index=True)
    
    # 去重（按 ts_code）
    original_count = len(df_combined)
    df_combined = df_combined.drop_duplicates(subset=['ts_code'], keep='last')
    final_count = len(df_combined)
    
    print(f"✓ 合并完成: {original_count} 条 -> {final_count} 条（去除 {original_count - final_count} 条重复数据）")
    print(f"✓ 总共获取 {final_count} 条唯一基金数据")
    
    # 检查是否有遗漏的常见基金代码
    print(f"\n检查遗漏的基金...")
    existing_codes = set(df_combined['ts_code'].tolist())
    test_codes = ['001593.OF', '001593']  # 可以添加更多需要检查的代码
    found_missing = False
    
    for code in test_codes:
        if code not in existing_codes:
            # 尝试单独获取
            print(f"  尝试单独获取: {code}...", end=' ')
            try:
                df_single = pro.fund_basic(ts_code=code)
                if df_single is not None and not df_single.empty:
                    # 添加到合并数据
                    df_combined = pd.concat([df_combined, df_single], ignore_index=True)
                    df_combined = df_combined.drop_duplicates(subset=['ts_code'], keep='last')
                    found_missing = True
                    print(f"✓ 找到并添加")
                else:
                    print(f"✗ 未找到（可能代码不存在或已退市）")
            except Exception as e:
                print(f"✗ 错误: {e}")
        else:
            print(f"  ✓ {code} 已存在")
    
    # 如果有新数据，更新统计
    if found_missing:
        final_count = len(df_combined)
        print(f"\n✓ 补充后最终获取 {final_count} 条唯一基金数据")
    
    return df_combined


def transform_data(df):
    """数据转换和清洗"""
    if df is None or df.empty:
        return None
    
    print("\n正在转换数据格式...")
    
    # 创建副本
    df_transformed = df.copy()
    
    # 转换日期字段（Tushare 返回的是字符串格式 YYYYMMDD）
    date_columns = [
        'found_date', 'due_date', 'list_date', 'issue_date', 
        'delist_date', 'purc_startdate', 'redm_startdate'
    ]
    for col in date_columns:
        if col in df_transformed.columns:
            df_transformed[col] = pd.to_datetime(
                df_transformed[col], 
                format='%Y%m%d', 
                errors='coerce'
            )
    
    # 确保数值字段类型正确
    numeric_columns = [
        'issue_amount', 'm_fee', 'c_fee', 'duration_year',
        'p_value', 'min_amount', 'exp_return'
    ]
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
        
        # 数据去重：按 ts_code 去重，保留最后一条（最新的数据）
        original_count = len(df)
        df = df.drop_duplicates(subset=['ts_code'], keep='last')
        if len(df) < original_count:
            print(f"  去重: {original_count} 条 -> {len(df)} 条（去除 {original_count - len(df)} 条重复数据）")
        
        # 确保所有必需的字段都存在，如果不存在则添加空列
        required_fields = [
            'ts_code', 'name', 'management', 'custodian', 'trustee',
            'fund_type', 'invest_type', 'type',
            'found_date', 'due_date', 'list_date', 'issue_date', 
            'delist_date', 'purc_startdate', 'redm_startdate',
            'status', 'market',
            'issue_amount', 'm_fee', 'c_fee', 'duration_year',
            'p_value', 'min_amount', 'exp_return', 'benchmark'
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
                        INSERT INTO fund.fund_basic (
                            ts_code, name, management, custodian, trustee,
                            fund_type, invest_type, type,
                            found_date, due_date, list_date, issue_date,
                            delist_date, purc_startdate, redm_startdate,
                            status, market,
                            issue_amount, m_fee, c_fee, duration_year,
                            p_value, min_amount, exp_return, benchmark
                        ) VALUES (
                            :ts_code, :name, :management, :custodian, :trustee,
                            :fund_type, :invest_type, :type,
                            :found_date, :due_date, :list_date, :issue_date,
                            :delist_date, :purc_startdate, :redm_startdate,
                            :status, :market,
                            :issue_amount, :m_fee, :c_fee, :duration_year,
                            :p_value, :min_amount, :exp_return, :benchmark
                        )
                        ON CONFLICT (ts_code) 
                        DO UPDATE SET
                            name = EXCLUDED.name,
                            management = EXCLUDED.management,
                            custodian = EXCLUDED.custodian,
                            trustee = EXCLUDED.trustee,
                            fund_type = EXCLUDED.fund_type,
                            invest_type = EXCLUDED.invest_type,
                            type = EXCLUDED.type,
                            found_date = EXCLUDED.found_date,
                            due_date = EXCLUDED.due_date,
                            list_date = EXCLUDED.list_date,
                            issue_date = EXCLUDED.issue_date,
                            delist_date = EXCLUDED.delist_date,
                            purc_startdate = EXCLUDED.purc_startdate,
                            redm_startdate = EXCLUDED.redm_startdate,
                            status = EXCLUDED.status,
                            market = EXCLUDED.market,
                            issue_amount = EXCLUDED.issue_amount,
                            m_fee = EXCLUDED.m_fee,
                            c_fee = EXCLUDED.c_fee,
                            duration_year = EXCLUDED.duration_year,
                            p_value = EXCLUDED.p_value,
                            min_amount = EXCLUDED.min_amount,
                            exp_return = EXCLUDED.exp_return,
                            benchmark = EXCLUDED.benchmark,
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
                    COUNT(DISTINCT management) as management_count,
                    COUNT(DISTINCT fund_type) as fund_type_count,
                    COUNT(CASE WHEN status = 'L' THEN 1 END) as listed_count,
                    MIN(found_date) as earliest_date,
                    MAX(found_date) as latest_date
                FROM fund.fund_basic
            """))
            
            row = result.fetchone()
            if row:
                print("\n" + "=" * 50)
                print("数据统计")
                print("=" * 50)
                print(f"总记录数: {row[0]}")
                print(f"交易市场数量: {row[1]}")
                print(f"管理人数量: {row[2]}")
                print(f"投资类型数量: {row[3]}")
                print(f"上市数量: {row[4]}")
                print(f"最早成立日期: {row[5]}")
                print(f"最新成立日期: {row[6]}")
                print("=" * 50)
                
    except Exception as e:
        print(f"验证数据时出错: {e}")


def main():
    """主函数"""
    print("=" * 50)
    print("公募基金基础信息数据导入脚本")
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
    
    # 4. 获取所有数据（分批获取并合并）
    # 使用 fetch_all_fund_basic 可以确保获取所有基金数据
    # 如果需要只获取部分数据，可以使用 fetch_fund_basic(pro, market='E', status='L')
    df = fetch_all_fund_basic(pro)
    if df is None or df.empty:
        print("✗ 未获取到数据")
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

