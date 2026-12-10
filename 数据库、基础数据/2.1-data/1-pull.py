"""
从数据库拉取数据并更新 CSV 文件
"""
import csv
import os
from datetime import datetime
from pathlib import Path

import psycopg2
from psycopg2.extras import RealDictCursor

# ============================================
# 数据库连接配置（硬编码）
# ============================================
DB_CONFIG = {
    "host": "192.168.31.150",  # 修改为你的数据库主机
    "port": 5432,  # 修改为你的数据库端口
    "database": "finance",  # 修改为你的数据库名
    "user": "postgres",  # 修改为你的数据库用户名
    "password": "Pg2025Secure",  # 修改为你的数据库密码
}

# CSV 文件路径
BASE_DIR = Path(__file__).parent
USER_CSV = BASE_DIR / "user.csv"
PERMISSION_CSV = BASE_DIR / "permission.csv"
ROLE_CSV = BASE_DIR / "role.csv"
USER_ROLE_CSV = BASE_DIR / "user_role.csv"
ROLE_PERMISSION_CSV = BASE_DIR / "role_permission.csv"


def connect_db():
    """连接数据库"""
    try:
        conn = psycopg2.connect(**DB_CONFIG)
        print(f"✓ 成功连接到数据库: {DB_CONFIG['database']}")
        return conn
    except Exception as e:
        print(f"✗ 数据库连接失败: {e}")
        raise


def pull_user_data(conn):
    """从数据库拉取用户数据"""
    print("\n正在拉取用户数据...")
    with conn.cursor(cursor_factory=RealDictCursor) as cursor:
        cursor.execute("""
            SELECT 
                email,
                is_active,
                is_superuser,
                full_name,
                hashed_password,
                id
            FROM public.user
            ORDER BY email
        """)
        rows = cursor.fetchall()
        print(f"  找到 {len(rows)} 条用户记录")
        return [dict(row) for row in rows]


def pull_permission_data(conn):
    """从数据库拉取权限数据"""
    print("\n正在拉取权限数据...")
    with conn.cursor(cursor_factory=RealDictCursor) as cursor:
        cursor.execute("""
            SELECT 
                id,
                key,
                title,
                url,
                parent_id,
                icon,
                sort_order,
                is_active,
                created_at,
                updated_at
            FROM public.permission
            ORDER BY sort_order, id
        """)
        rows = cursor.fetchall()
        print(f"  找到 {len(rows)} 条权限记录")
        return [dict(row) for row in rows]


def pull_role_data(conn):
    """从数据库拉取角色数据"""
    print("\n正在拉取角色数据...")
    with conn.cursor(cursor_factory=RealDictCursor) as cursor:
        cursor.execute("""
            SELECT 
                id,
                name,
                code,
                description,
                is_active,
                sort_order,
                created_at,
                updated_at
            FROM public.role
            ORDER BY sort_order, name
        """)
        rows = cursor.fetchall()
        print(f"  找到 {len(rows)} 条角色记录")
        return [dict(row) for row in rows]


def pull_user_role_data(conn):
    """从数据库拉取用户角色关联数据"""
    print("\n正在拉取用户角色关联数据...")
    with conn.cursor(cursor_factory=RealDictCursor) as cursor:
        cursor.execute("""
            SELECT 
                user_id,
                role_id,
                created_at
            FROM public.user_role
            ORDER BY user_id, role_id
        """)
        rows = cursor.fetchall()
        print(f"  找到 {len(rows)} 条用户角色关联记录")
        return [dict(row) for row in rows]


def pull_role_permission_data(conn):
    """从数据库拉取角色权限关联数据"""
    print("\n正在拉取角色权限关联数据...")
    with conn.cursor(cursor_factory=RealDictCursor) as cursor:
        cursor.execute("""
            SELECT 
                role_id,
                permission_id,
                created_at
            FROM public.role_permission
            ORDER BY role_id, permission_id
        """)
        rows = cursor.fetchall()
        print(f"  找到 {len(rows)} 条角色权限关联记录")
        return [dict(row) for row in rows]


def write_csv(data, csv_path, fieldnames):
    """写入 CSV 文件"""
    print(f"\n正在更新 {csv_path.name}...")
    
    # 确保目录存在
    csv_path.parent.mkdir(parents=True, exist_ok=True)
    
    with open(csv_path, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames, quoting=csv.QUOTE_ALL)
        writer.writeheader()
        
        for row in data:
            # 处理 None 值，转换为空字符串
            cleaned_row = {}
            for field in fieldnames:
                value = row.get(field)
                if value is None:
                    cleaned_row[field] = ""
                elif isinstance(value, bool):
                    # 布尔值转换为 't' 或 'f'（PostgreSQL 风格）
                    cleaned_row[field] = "t" if value else "f"
                elif isinstance(value, datetime):
                    # 日期时间格式化（跨平台兼容）
                    # Windows 使用 %#m 和 %#d，Unix/Linux 使用 %-m 和 %-d
                    import platform
                    if platform.system() == "Windows":
                        date_str = value.strftime("%#m/%#d/%Y %H:%M:%S")
                    else:
                        date_str = value.strftime("%-m/%-d/%Y %H:%M:%S")
                    cleaned_row[field] = f"{date_str}.-1f"
                else:
                    cleaned_row[field] = str(value)
            writer.writerow(cleaned_row)
    
    print(f"  ✓ 已更新 {len(data)} 条记录到 {csv_path.name}")


def main():
    """主函数"""
    print("=" * 50)
    print("数据库数据拉取脚本")
    print("=" * 50)
    
    conn = None
    try:
        # 连接数据库
        conn = connect_db()
        
        # 拉取用户数据
        user_data = pull_user_data(conn)
        if user_data:
            write_csv(
                user_data,
                USER_CSV,
                fieldnames=["email", "is_active", "is_superuser", "full_name", "hashed_password", "id"]
            )
        
        # 拉取权限数据
        permission_data = pull_permission_data(conn)
        if permission_data:
            write_csv(
                permission_data,
                PERMISSION_CSV,
                fieldnames=["id", "key", "title", "url", "parent_id", "icon", "sort_order", "is_active", "created_at", "updated_at"]
            )
        
        # 拉取角色数据
        role_data = pull_role_data(conn)
        if role_data:
            write_csv(
                role_data,
                ROLE_CSV,
                fieldnames=["id", "name", "code", "description", "is_active", "sort_order", "created_at", "updated_at"]
            )
        
        # 拉取用户角色关联数据
        user_role_data = pull_user_role_data(conn)
        if user_role_data:
            write_csv(
                user_role_data,
                USER_ROLE_CSV,
                fieldnames=["user_id", "role_id", "created_at"]
            )
        
        # 拉取角色权限关联数据
        role_permission_data = pull_role_permission_data(conn)
        if role_permission_data:
            write_csv(
                role_permission_data,
                ROLE_PERMISSION_CSV,
                fieldnames=["role_id", "permission_id", "created_at"]
            )
        
        print("\n" + "=" * 50)
        print("✓ 数据拉取完成！")
        print("=" * 50)
        
    except Exception as e:
        print(f"\n✗ 发生错误: {e}")
        import traceback
        traceback.print_exc()
    finally:
        if conn:
            conn.close()
            print("\n数据库连接已关闭")


if __name__ == "__main__":
    main()
