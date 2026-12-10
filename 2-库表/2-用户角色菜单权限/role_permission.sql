-- ============================================
-- 角色权限关联表 (role_permission)
-- 用于存储角色与权限的多对多关系
-- 数据库: PostgreSQL
-- Schema: public (默认)
-- 
-- 说明：
-- - 表结构与 role 和 permission 表关联，但不使用外键约束
-- - 需要在 role 和 permission 表创建后执行
-- ============================================
-- ============================================
-- 0. 删除已存在的表（如果存在）
-- ============================================
-- 删除表（会级联删除所有依赖的对象，如索引、约束等）
DROP TABLE IF EXISTS public.role_permission CASCADE;
-- ============================================
-- 1. 创建角色权限关联表
-- ============================================
CREATE TABLE public.role_permission (
    -- 角色ID（关联 role.id）
    role_id UUID NOT NULL,
    -- 权限ID（关联 permission.id，BIGINT 类型）
    permission_id BIGINT NOT NULL,
    -- 系统字段
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 创建时间
    -- 主键：角色ID + 权限ID（复合主键）
    PRIMARY KEY (role_id, permission_id)
);
-- ============================================
-- 2. 表注释
-- ============================================
COMMENT ON TABLE public.role_permission IS '角色权限关联表 - 多对多关系表';
COMMENT ON COLUMN public.role_permission.role_id IS '角色ID（关联 role.id）';
COMMENT ON COLUMN public.role_permission.permission_id IS '权限ID（关联 permission.id，BIGINT 类型）';
COMMENT ON COLUMN public.role_permission.created_at IS '关联创建时间';
-- ============================================
-- 3. 索引设计
-- ============================================
-- 角色ID索引（用于查询角色的所有权限）
CREATE INDEX IF NOT EXISTS idx_role_permission_role_id ON public.role_permission(role_id);
-- 权限ID索引（用于查询权限的所有角色）
CREATE INDEX IF NOT EXISTS idx_role_permission_permission_id ON public.role_permission(permission_id);
-- ============================================
-- 5. 使用示例查询
-- ============================================
/*
 -- 查询角色的所有权限
 SELECT p.*
 FROM public.permission p
 INNER JOIN public.role_permission rp ON p.id = rp.permission_id
 WHERE rp.role_id = '角色UUID' AND p.is_active = TRUE
 ORDER BY p.sort_order, p.id;
 
 -- 查询权限的所有角色
 SELECT r.*
 FROM public.role r
 INNER JOIN public.role_permission rp ON r.id = rp.role_id
 WHERE rp.permission_id = 1 AND r.is_active = TRUE
 ORDER BY r.sort_order, r.name;
 
 -- 为角色分配权限
 INSERT INTO public.role_permission (role_id, permission_id)
 VALUES ('角色UUID', 1)
 ON CONFLICT (role_id, permission_id) DO NOTHING;
 
 -- 移除角色的权限
 DELETE FROM public.role_permission
 WHERE role_id = '角色UUID' AND permission_id = 1;
 
 -- 查询所有角色及其权限数量
 SELECT 
 r.id,
 r.name,
 r.code,
 COUNT(rp.permission_id) AS permission_count
 FROM public.role r
 LEFT JOIN public.role_permission rp ON r.id = rp.role_id
 WHERE r.is_active = TRUE
 GROUP BY r.id, r.name, r.code
 ORDER BY r.sort_order, r.name;
 
 -- 查询所有权限及其所属角色数量
 SELECT 
 p.id,
 p.key,
 p.title,
 COUNT(rp.role_id) AS role_count
 FROM public.permission p
 LEFT JOIN public.role_permission rp ON p.id = rp.permission_id
 WHERE p.is_active = TRUE
 GROUP BY p.id, p.key, p.title
 ORDER BY p.sort_order, p.id;
 
 -- 查询用户的所有权限（通过角色）
 SELECT DISTINCT p.*
 FROM public.permission p
 INNER JOIN public.role_permission rp ON p.id = rp.permission_id
 INNER JOIN public.role r ON rp.role_id = r.id
 INNER JOIN public.user_role ur ON r.id = ur.role_id
 WHERE ur.user_id = '用户UUID' 
 AND r.is_active = TRUE 
 AND p.is_active = TRUE
 ORDER BY p.sort_order, p.id;
 
 -- 检查用户是否有特定权限
 SELECT EXISTS(
 SELECT 1
 FROM public.permission p
 INNER JOIN public.role_permission rp ON p.id = rp.permission_id
 INNER JOIN public.role r ON rp.role_id = r.id
 INNER JOIN public.user_role ur ON r.id = ur.role_id
 WHERE ur.user_id = '用户UUID'
 AND p.key = 'user-management'
 AND r.is_active = TRUE
 AND p.is_active = TRUE
 ) AS has_permission;
 */