-- ============================================
-- 角色表 (role)
-- 用于存储系统角色信息
-- 数据库: PostgreSQL
-- Schema: public (默认)
-- ============================================
-- ============================================
-- 0. 删除已存在的表和约束（如果存在）
-- ============================================
-- 删除触发器
DROP TRIGGER IF EXISTS trigger_role_update_time ON public.role;
-- 删除表（会级联删除所有依赖的对象，如索引、约束等）
DROP TABLE IF EXISTS public.role CASCADE;
-- ============================================
-- 1. 创建角色表
-- ============================================
CREATE TABLE public.role (
    -- 主键（UUID）
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    -- 角色名称
    name VARCHAR(100) NOT NULL UNIQUE,
    -- 角色代码（唯一标识符，如 'admin', 'user'）
    code VARCHAR(50) NOT NULL UNIQUE,
    -- 角色描述
    description VARCHAR(500),
    -- 是否启用（true-启用，false-禁用）
    is_active BOOLEAN DEFAULT TRUE,
    -- 排序序号（数字越小越靠前）
    sort_order INTEGER DEFAULT 0,
    -- 系统字段
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 创建时间
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP -- 更新时间
);
-- ============================================
-- 2. 表注释
-- ============================================
COMMENT ON TABLE public.role IS '角色表 - 存储系统角色信息';
COMMENT ON COLUMN public.role.id IS '主键ID（UUID）';
COMMENT ON COLUMN public.role.name IS '角色名称（唯一）';
COMMENT ON COLUMN public.role.code IS '角色代码（唯一标识符，如 admin, user）';
COMMENT ON COLUMN public.role.description IS '角色描述';
COMMENT ON COLUMN public.role.is_active IS '是否启用（true-启用，false-禁用）';
COMMENT ON COLUMN public.role.sort_order IS '排序序号，数字越小越靠前';
COMMENT ON COLUMN public.role.created_at IS '创建时间';
COMMENT ON COLUMN public.role.updated_at IS '更新时间';
-- ============================================
-- 3. 索引设计
-- ============================================
-- 角色代码索引（唯一）
CREATE INDEX IF NOT EXISTS idx_role_code ON public.role(code);
-- 角色名称索引（唯一）
CREATE INDEX IF NOT EXISTS idx_role_name ON public.role(name);
-- 启用状态索引
CREATE INDEX IF NOT EXISTS idx_role_is_active ON public.role(is_active);
-- 排序索引
CREATE INDEX IF NOT EXISTS idx_role_sort_order ON public.role(sort_order);
-- ============================================
-- 4. 触发器：自动更新 updated_at
-- ============================================
-- 创建更新时间的触发器函数
CREATE OR REPLACE FUNCTION public.update_role_update_time() RETURNS TRIGGER AS $$ BEGIN NEW.updated_at = CURRENT_TIMESTAMP;
RETURN NEW;
END;
$$ LANGUAGE plpgsql;
-- 创建触发器
DROP TRIGGER IF EXISTS trigger_role_update_time ON public.role;
CREATE TRIGGER trigger_role_update_time BEFORE
UPDATE ON public.role FOR EACH ROW EXECUTE FUNCTION public.update_role_update_time();
-- ============================================
-- 5. 使用示例查询
-- ============================================
/*
 -- 查询所有角色（按排序）
 SELECT id, name, code, description, is_active, sort_order
 FROM public.role
 WHERE is_active = TRUE
 ORDER BY sort_order, name;
 
 -- 根据代码查询角色
 SELECT * FROM public.role WHERE code = 'admin';
 
 -- 查询启用的角色数量
 SELECT COUNT(*) FROM public.role WHERE is_active = TRUE;
 */