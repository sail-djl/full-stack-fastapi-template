-- ============================================
-- 数据市场菜单权限初始化数据
-- 用于添加"数据市场"大菜单及其子菜单（ETF、指数、宏观经济）
-- ============================================
-- ============================================
-- 1. 插入权限（菜单）数据
-- ============================================
INSERT INTO public.permission (
        id,
        key,
        title,
        url,
        parent_id,
        icon,
        sort_order,
        is_active
    )
VALUES -- 数据市场顶级菜单
    (
        20,
        'data-market',
        'common.data-market',
        NULL,
        -- 顶级菜单通常没有 URL
        NULL,
        'DatabaseOutlined',
        -- 数据库图标
        10,
        -- 排序：放在前面
        TRUE
    ),
    -- ETF 子菜单
    (
        21,
        'etf',
        'common.etf',
        '/data-market/etf',
        20,
        -- 父菜单 ID
        'FundOutlined',
        -- 基金图标
        1,
        TRUE
    ),
    -- 指数子菜单
    (
        22,
        'index-data',
        'common.index-data',
        '/data-market/index',
        20,
        -- 父菜单 ID
        'LineChartOutlined',
        -- 折线图图标
        2,
        TRUE
    ),
    -- 宏观经济子菜单
    (
        23,
        'macro-economy',
        'common.macro-economy',
        '/data-market/macro',
        20,
        -- 父菜单 ID
        'GlobalOutlined',
        -- 全球图标
        3,
        TRUE
    ) ON CONFLICT (id) DO
UPDATE
SET key = EXCLUDED.key,
    title = EXCLUDED.title,
    url = EXCLUDED.url,
    parent_id = EXCLUDED.parent_id,
    icon = EXCLUDED.icon,
    sort_order = EXCLUDED.sort_order,
    is_active = EXCLUDED.is_active,
    updated_at = CURRENT_TIMESTAMP;
-- ============================================
-- 2. 更新序列，确保后续自增 ID 正确
-- ============================================
SELECT setval(
        'permission_id_seq',
        GREATEST(
            (
                SELECT MAX(id)
                FROM public.permission
            ),
            23
        )
    );
-- ============================================
-- 3. 为角色分配权限
-- ============================================
-- 3.1 超级管理员：拥有所有权限（包括新添加的数据市场菜单）
INSERT INTO public.role_permission (role_id, permission_id)
SELECT r.id,
    p.id
FROM public.role r
    CROSS JOIN public.permission p
WHERE r.code = 'super_admin'
    AND p.id IN (20, 21, 22, 23)
    AND p.is_active = TRUE ON CONFLICT (role_id, permission_id) DO NOTHING;
-- 3.2 管理员：拥有所有权限（包括新添加的数据市场菜单）
INSERT INTO public.role_permission (role_id, permission_id)
SELECT r.id,
    p.id
FROM public.role r
    CROSS JOIN public.permission p
WHERE r.code = 'admin'
    AND p.id IN (20, 21, 22, 23)
    AND p.is_active = TRUE ON CONFLICT (role_id, permission_id) DO NOTHING;
-- 3.3 普通用户：也分配数据市场菜单权限（可根据需要调整）
INSERT INTO public.role_permission (role_id, permission_id)
SELECT r.id,
    p.id
FROM public.role r
    CROSS JOIN public.permission p
WHERE r.code = 'user'
    AND p.id IN (20, 21, 22, 23)
    AND p.is_active = TRUE ON CONFLICT (role_id, permission_id) DO NOTHING;
-- ============================================
-- 4. 验证数据（可选，取消注释以执行）
-- ============================================
/*
 -- 查看新添加的菜单
 SELECT id, key, title, url, parent_id, icon, sort_order, is_active
 FROM public.permission
 WHERE id IN (20, 21, 22, 23)
 ORDER BY id;
 
 -- 查看角色权限分配情况
 SELECT 
 r.name AS role_name,
 r.code AS role_code,
 p.key AS permission_key,
 p.title AS permission_title
 FROM public.role r
 JOIN public.role_permission rp ON r.id = rp.role_id
 JOIN public.permission p ON rp.permission_id = p.id
 WHERE p.id IN (20, 21, 22, 23)
 ORDER BY r.sort_order, p.sort_order;
 */