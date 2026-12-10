"""
Tushare Pro 数据导入配置文件
统一管理数据库连接参数和 Tushare Pro 配置
"""

import os
from pathlib import Path
from typing import Optional


# ============================================
# 获取项目根目录
# ============================================
def get_project_root() -> Path:
    """获取项目根目录（3.1 - Tushare Pro）"""
    current_file = Path(__file__).resolve()
    # 当前文件在: E:\finance\3.1 - Tushare Pro\2-库表设计\config.py
    # 项目根目录: E:\finance\3.1 - Tushare Pro
    return current_file.parent.parent


PROJECT_ROOT = get_project_root()


# ============================================
# Tushare Pro 配置
# ============================================
def get_tushare_token() -> Optional[str]:
    """从 token 文件中读取 Tushare Pro Token"""
    token_file = PROJECT_ROOT / "1-token" / "token.txt"
    
    try:
        if not token_file.exists():
            print(f"警告: Token 文件不存在: {token_file}")
            return None
        
        with open(token_file, 'r', encoding='utf-8') as f:
            content = f.read()
            for line in content.split('\n'):
                line = line.strip()
                if 'token是' in line:
                    parts = line.split('token是')
                    if len(parts) > 1:
                        token = parts[1].strip()
                        token = token.replace('。', '').replace('.', '').strip()
                        if token:
                            return token
        return None
    except Exception as e:
        print(f"读取 token 文件时出错: {e}")
        return None


# Tushare Pro API 配置
TUSHARE_TOKEN = "b302025121616105311luwkjejo1dsuks"
TUSHARE_API_URL = "http://tushare.nlink.vip"


# ============================================
# 数据库配置
# ============================================
class DatabaseConfig:
    """数据库连接配置"""
    
    # 数据库连接参数（硬编码，来自 FastAPI 项目的 .env 配置）
    HOST = "localhost"
    PORT = 5432
    USER = "postgres"
    PASSWORD = "123456"
    DATABASE = "app"
    
    @classmethod
    def get_connection_string(cls) -> str:
        """获取数据库连接字符串"""
        return (
            f"postgresql://{cls.USER}:{cls.PASSWORD}"
            f"@{cls.HOST}:{cls.PORT}/{cls.DATABASE}"
        )
    
    @classmethod
    def get_connection_string_with_schema(cls, schema: str = "public") -> str:
        """获取带 Schema 的数据库连接字符串"""
        base_uri = cls.get_connection_string()
        # PostgreSQL 连接字符串中，schema 通过连接参数指定
        return f"{base_uri}?options=-csearch_path={schema}"
    
    @classmethod
    def to_dict(cls) -> dict:
        """转换为字典格式"""
        return {
            'host': cls.HOST,
            'port': cls.PORT,
            'database': cls.DATABASE,
            'user': cls.USER,
            'password': cls.PASSWORD
        }
    
    @classmethod
    def validate(cls) -> bool:
        """验证配置是否完整"""
        required_fields = [cls.HOST, cls.USER, cls.DATABASE]
        if not all(required_fields):
            return False
        return True


# 创建数据库配置实例
db_config = DatabaseConfig()


# ============================================
# 配置文件路径
# ============================================
def get_config_file_path() -> Path:
    """获取配置文件路径（可选：未来支持从配置文件读取）"""
    return PROJECT_ROOT / "2-库表设计" / "config.ini"


# ============================================
# 使用示例
# ============================================
if __name__ == "__main__":
    print("=" * 50)
    print("Tushare Pro 数据导入配置")
    print("=" * 50)
    
    # 显示 Tushare 配置
    print("\n[Tushare Pro 配置]")
    print(f"Token: {TUSHARE_TOKEN[:10] + '...' if TUSHARE_TOKEN else '未配置'}")
    print(f"API URL: {TUSHARE_API_URL}")
    
    # 显示数据库配置
    print("\n[数据库配置]")
    print(f"Host: {db_config.HOST}")
    print(f"Port: {db_config.PORT}")
    print(f"User: {db_config.USER}")
    print(f"Database: {db_config.DATABASE}")
    print(f"Password: {'*' * len(db_config.PASSWORD) if db_config.PASSWORD else '未设置'}")
    
    # 验证配置
    print("\n[配置验证]")
    if db_config.validate():
        print("✓ 数据库配置完整")
    else:
        print("✗ 数据库配置不完整")
    
    if TUSHARE_TOKEN:
        print("✓ Tushare Token 已配置")
    else:
        print("✗ Tushare Token 未配置")
    
    print("\n[连接字符串]")
    print(f"数据库: {db_config.get_connection_string()}")
    print("\n" + "=" * 50)

