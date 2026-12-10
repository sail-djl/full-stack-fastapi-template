-- ============================================
-- 用户角色关联表 (user_role)
-- 用于存储用户与角色的多对多关系
-- 数据库: PostgreSQL
-- Schema: public (默认)
-- 
-- 说明：
-- - 表结构与 user 和 role 表关联，但不使用外键约束
-- - 建议在 role 表创建后执行
-- ============================================
-- ============================================
-- 0. 删除已存在的表（如果存在）
-- ============================================
-- 删除表（会级联删除所有依赖的对象，如索引、约束等）
DROP TABLE IF EXISTS public.user_role CASCADE;
-- ============================================
-- 1. 创建用户角色关联表
-- ============================================
CREATE TABLE public.user_role (
    -- 用户ID（关联 user.id）
    user_id UUID NOT NULL,
    -- 角色ID（关联 role.id）
    role_id UUID NOT NULL,
    -- 系统字段
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    -- 创建时间
    -- 主键：用户ID + 角色ID（复合主键）
    PRIMARY KEY (user_id, role_id)
);
-- ============================================
-- 2. 表注释
-- ============================================
COMMENT ON TABLE public.user_role IS '用户角色关联表 - 多对多关系表';
COMMENT ON COLUMN public.user_role.user_id IS '用户ID（关联 user.id）';
COMMENT ON COLUMN public.user_role.role_id IS '角色ID（关联 role.id）';
COMMENT ON COLUMN public.user_role.created_at IS '关联创建时间';
-- ============================================
-- 3. 索引设计
-- ============================================
-- 用户ID索引（用于查询用户的所有角色）
CREATE INDEX IF NOT EXISTS idx_user_role_user_id ON public.user_role(user_id);
-- 角色ID索引（用于查询角色的所有用户）
CREATE INDEX IF NOT EXISTS idx_user_role_role_id ON public.user_role(role_id);
-- ============================================
-- 5. 使用示例查询
-- ============================================
/*
 -- 查询用户的所有角色
 SELECT r.*
 FROM public.role r
 INNER JOIN public.user_role ur ON r.id = ur.role_id
 WHERE ur.user_id = '用户UUID' AND r.is_active = TRUE
 ORDER BY r.sort_order, r.name;
 
 -- 查询角色的所有用户
 SELECT u.*
 FROM public."user" u
 INNER JOIN public.user_role ur ON u.id = ur.user_id
 WHERE ur.role_id = '角色UUID' AND u.is_active = TRUE
 ORDER BY u.email;
 
 -- 为用户分配角色
 INSERT INTO public.user_role (user_id, role_id)
 VALUES ('用户UUID', '角色UUID')
 ON CONFLICT (user_id, role_id) DO NOTHING;
 
 -- 移除用户的角色
 DELETE FROM public.user_role
 WHERE user_id = '用户UUID' AND role_id = '角色UUID';
 
 -- 查询用户信息及其角色列表
 SELECT 
 u.id,
 u.email,
 u.full_name,
 u.is_active,
 u.is_superuser,
 COALESCE(
 json_agg(
 json_build_object(
 'id', r.id,
 'name', r.name,
 'code', r.code,
 'description', r.description
 )
 ) FILTER (WHERE r.id IS NOT NULL),
 '[]'::json
 ) AS roles
 FROM public."user" u
 LEFT JOIN public.user_role ur ON u.id = ur.user_id
 LEFT JOIN public.role r ON ur.role_id = r.id AND r.is_active = TRUE
 WHERE u.id = '用户UUID'
 GROUP BY u.id, u.email, u.full_name, u.is_active, u.is_superuser;
 */