-- ============================================
-- 权限表 (permission) - 由 menu 表重构而来
-- 用于存储系统权限（菜单）信息
-- 数据库: PostgreSQL
-- Schema: public (默认)
-- ============================================
-- ============================================
-- 0. 删除已存在的表和约束（如果存在）
-- ============================================
-- 删除触发器（在删除表之前）
DROP TRIGGER IF EXISTS trigger_permission_update_time ON public.permission;
-- 删除表（CASCADE 会级联删除所有依赖的对象，如索引、约束、外键等）
DROP TABLE IF EXISTS public.permission CASCADE;
-- ============================================
-- 1. 创建权限表
-- ============================================
CREATE TABLE public.permission (
    -- 主键
    id BIGSERIAL PRIMARY KEY,
    -- 唯一标识符（对应前端 key 字段）
    key VARCHAR(100) NOT NULL UNIQUE,
    -- 国际化键名（对应前端 title 字段，如 'common.finance-dashboard'）
    title VARCHAR(200) NOT NULL,
    -- 路由路径（可选，对应前端 url 字段）
    url VARCHAR(500),
    -- 父权限ID（用于构建层级关系，NULL 表示顶级权限，不使用外键约束）
    parent_id BIGINT,
    -- 图标名称（存储图标组件名称，如 'LineChartOutlined'）
    icon VARCHAR(100),
    -- 排序序号（数字越小越靠前）
    sort_order INTEGER DEFAULT 0,
    -- 是否启用（true-启用，false-禁用）
    is_active BOOLEAN DEFAULT TRUE,
    -- 系统字段
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 创建时间
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP -- 更新时间
);
-- ============================================
-- 2. 表注释
-- ============================================
COMMENT ON TABLE public.permission IS '权限表 - 存储系统权限（菜单）信息';
COMMENT ON COLUMN public.permission.id IS '主键ID';
COMMENT ON COLUMN public.permission.key IS '唯一标识符，对应前端 SidebarNavigationItem.key';
COMMENT ON COLUMN public.permission.title IS '国际化键名，对应前端 SidebarNavigationItem.title（如 common.finance-dashboard）';
COMMENT ON COLUMN public.permission.url IS '路由路径，对应前端 SidebarNavigationItem.url（可选）';
COMMENT ON COLUMN public.permission.parent_id IS '父权限ID，用于构建层级关系（NULL 表示顶级权限，不使用外键约束）';
COMMENT ON COLUMN public.permission.icon IS '图标名称，存储图标组件名称（如 LineChartOutlined, DashboardOutlined）';
COMMENT ON COLUMN public.permission.sort_order IS '排序序号，数字越小越靠前';
COMMENT ON COLUMN public.permission.is_active IS '是否启用（true-启用，false-禁用）';
COMMENT ON COLUMN public.permission.created_at IS '创建时间';
COMMENT ON COLUMN public.permission.updated_at IS '更新时间';
-- ============================================
-- 3. 外键约束（已移除）
-- ============================================
-- 考虑到某些部署环境可能不希望强制外键约束，此处已移除外键定义。
-- 如果需要数据库层面的强制约束，请手动添加以下内容：
-- ALTER TABLE public.permission
-- ADD CONSTRAINT fk_permission_parent
-- FOREIGN KEY (parent_id) REFERENCES public.permission(id)
-- ON DELETE CASCADE;
-- ============================================
-- 4. 索引设计
-- ============================================
-- 父权限索引（用于查询子权限）
CREATE INDEX IF NOT EXISTS idx_permission_parent_id ON public.permission(parent_id);
-- 排序索引（用于按排序查询）
CREATE INDEX IF NOT EXISTS idx_permission_sort_order ON public.permission(sort_order);
-- 启用状态索引（用于查询启用的权限）
CREATE INDEX IF NOT EXISTS idx_permission_is_active ON public.permission(is_active);
-- key 字段唯一索引（已自动创建）
-- ============================================
-- 5. 触发器：自动更新 updated_at
-- ============================================
CREATE OR REPLACE FUNCTION public.update_permission_update_time() RETURNS TRIGGER AS $$ BEGIN NEW.updated_at = CURRENT_TIMESTAMP;
RETURN NEW;
END;
$$ LANGUAGE plpgsql;
DROP TRIGGER IF EXISTS trigger_permission_update_time ON public.permission;
CREATE TRIGGER trigger_permission_update_time BEFORE
UPDATE ON public.permission FOR EACH ROW EXECUTE FUNCTION public.update_permission_update_time();
-- ============================================
-- 6. 使用示例查询
-- ============================================
/*
 -- 查询所有顶级权限（按排序）
 SELECT id, key, title, url, icon, sort_order
 FROM public.permission
 WHERE parent_id IS NULL AND is_active = TRUE
 ORDER BY sort_order, id;
 
 -- 查询指定权限的所有子权限
 SELECT id, key, title, url, icon, sort_order
 FROM public.permission
 WHERE parent_id = 1 AND is_active = TRUE
 ORDER BY sort_order, id;
 
 -- 查询完整的权限树（递归查询）
 WITH RECURSIVE permission_tree AS (
 -- 顶级权限
 SELECT id, key, title, url, icon, parent_id, sort_order, 0 AS level
 FROM public.permission
 WHERE parent_id IS NULL AND is_active = TRUE
 
 UNION ALL
 
 -- 子权限
 SELECT p.id, p.key, p.title, p.url, p.icon, p.parent_id, p.sort_order, pt.level + 1
 FROM public.permission p
 INNER JOIN permission_tree pt ON p.parent_id = pt.id
 WHERE p.is_active = TRUE
 )
 SELECT * FROM permission_tree
 ORDER BY level, sort_order, id;
 
 -- 查询所有启用的权限（扁平结构）
 SELECT id, key, title, url, parent_id, icon, sort_order
 FROM public.permission
 WHERE is_active = TRUE
 ORDER BY COALESCE(parent_id, id), sort_order, id;
 */