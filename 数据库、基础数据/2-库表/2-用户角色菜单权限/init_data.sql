-- ============================================
-- 用户角色权限系统初始数据
-- 数据来源: 1.1-data/menu.csv 和 1.1-data/user.csv
-- 用于初始化系统的默认角色、权限（菜单）和用户角色关联
-- ============================================
-- 确保 gen_random_uuid() 函数可用
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
-- ============================================
-- 1. 插入默认角色
-- ============================================
INSERT INTO public.role (
        id,
        name,
        code,
        description,
        is_active,
        sort_order
    )
VALUES (
        '00000000-0000-0000-0000-000000000001',
        '超级管理员',
        'super_admin',
        '系统超级管理员，拥有所有权限',
        TRUE,
        10
    ),
    (
        '00000000-0000-0000-0000-000000000002',
        '管理员',
        'admin',
        '系统管理员',
        TRUE,
        20
    ),
    (
        '00000000-0000-0000-0000-000000000003',
        '普通用户',
        'user',
        '普通用户',
        TRUE,
        30
    ) ON CONFLICT (id) DO
UPDATE
SET name = EXCLUDED.name,
    code = EXCLUDED.code,
    description = EXCLUDED.description,
    is_active = EXCLUDED.is_active,
    sort_order = EXCLUDED.sort_order,
    updated_at = CURRENT_TIMESTAMP;
-- ============================================
-- 2. 插入权限（菜单）数据
-- 根据 1.1-data/menu.csv 导入
-- ============================================
-- 重置序列，确保 ID 从指定值开始（如果需要）
-- SELECT setval('permission_id_seq', GREATEST((SELECT MAX(id) FROM public.permission), 13));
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
VALUES -- 顶级菜单（先插入父菜单）
    (
        1,
        'finance-dashboard',
        'common.finance-dashboard',
        '/',
        NULL,
        'LineChartOutlined',
        1,
        TRUE
    ),
    (
        2,
        'market',
        'common.market',
        NULL,
        NULL,
        'DashboardOutlined',
        2,
        TRUE
    ),
    (
        6,
        'trading',
        'common.trading',
        NULL,
        NULL,
        'LineChartOutlined',
        3,
        TRUE
    ),
    (
        9,
        'index',
        'common.index',
        NULL,
        NULL,
        'LineChartOutlined',
        20,
        TRUE
    ),
    -- 系统管理菜单（顶级）
    (
        11,
        'user-management',
        'common.user-management',
        '/system/users',
        NULL,
        'UserOutlined',
        100,
        TRUE
    ),
    (
        12,
        'menu-management',
        'common.menu-management',
        '/system/menus',
        NULL,
        'MenuOutlined',
        101,
        TRUE
    ),
    (
        13,
        'role-management',
        'common.role-management',
        '/system/roles',
        NULL,
        'SafetyOutlined',
        102,
        TRUE
    ),
    -- 市场子菜单（parent_id = 2）
    (
        3,
        'stock-market',
        'common.stock-market',
        '/market/stock',
        2,
        NULL,
        1,
        TRUE
    ),
    (
        4,
        'crypto-market',
        'common.crypto-market',
        '/market/crypto',
        2,
        NULL,
        2,
        TRUE
    ),
    (
        5,
        'forex-market',
        'common.forex-market',
        '/market/forex',
        2,
        NULL,
        3,
        TRUE
    ),
    -- 交易子菜单（parent_id = 6）
    (
        7,
        'kline',
        'common.kline',
        '/trading/kline',
        6,
        NULL,
        1,
        TRUE
    ),
    (
        8,
        'portfolio',
        'common.portfolio',
        '/trading/portfolio',
        6,
        NULL,
        2,
        TRUE
    ),
    -- 指数子菜单（parent_id = 9）
    (
        10,
        'index-dashboard',
        'common.index-dashboard',
        '/index/dashboard',
        9,
        'DashboardOutlined',
        1,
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
-- 同步权限表的序列（确保后续自增 ID 正确）
SELECT setval(
        'permission_id_seq',
        GREATEST(
            (
                SELECT MAX(id)
                FROM public.permission
            ),
            13
        )
    );
-- ============================================
-- 3. 为用户分配角色
-- 根据 1.1-data/user.csv 中的用户分配角色
-- ============================================
-- admin@example.com (ca312b94-e1bf-4b62-af65-28d18d1c19db) -> super_admin
INSERT INTO public.user_role (user_id, role_id)
SELECT 'ca312b94-e1bf-4b62-af65-28d18d1c19db'::UUID,
    r.id
FROM public.role r
WHERE r.code = 'super_admin' ON CONFLICT (user_id, role_id) DO NOTHING;
-- jialong158790@qq.com (932126b8-eb71-4ce9-aec5-c281c9948f9d) -> user (普通用户)
INSERT INTO public.user_role (user_id, role_id)
SELECT '932126b8-eb71-4ce9-aec5-c281c9948f9d'::UUID,
    r.id
FROM public.role r
WHERE r.code = 'user' ON CONFLICT (user_id, role_id) DO NOTHING;
-- ============================================
-- 4. 为角色分配权限
-- ============================================
-- 4.1 超级管理员：拥有所有权限
INSERT INTO public.role_permission (role_id, permission_id)
SELECT r.id,
    p.id
FROM public.role r
    CROSS JOIN public.permission p
WHERE r.code = 'super_admin'
    AND p.is_active = TRUE ON CONFLICT (role_id, permission_id) DO NOTHING;
-- 4.2 管理员：拥有所有权限（可以根据需要调整）
INSERT INTO public.role_permission (role_id, permission_id)
SELECT r.id,
    p.id
FROM public.role r
    CROSS JOIN public.permission p
WHERE r.code = 'admin'
    AND p.is_active = TRUE ON CONFLICT (role_id, permission_id) DO NOTHING;
-- 4.3 普通用户：只拥有基础查看权限（finance-dashboard, market, trading, index 等）
INSERT INTO public.role_permission (role_id, permission_id)
SELECT r.id,
    p.id
FROM public.role r
    CROSS JOIN public.permission p
WHERE r.code = 'user'
    AND p.is_active = TRUE
    AND p.key IN (
        'finance-dashboard',
        'market',
        'stock-market',
        'crypto-market',
        'forex-market',
        'trading',
        'kline',
        'portfolio',
        'index',
        'index-dashboard'
    ) ON CONFLICT (role_id, permission_id) DO NOTHING;
-- ============================================
-- 5. 验证数据
-- ============================================
-- 查看所有角色
-- SELECT * FROM public.role ORDER BY sort_order;
-- 查看所有权限
-- SELECT * FROM public.permission ORDER BY sort_order, id;
-- 查看角色权限分配
-- SELECT 
--     r.name AS role_name,
--     COUNT(rp.permission_id) AS permission_count
-- FROM public.role r
-- LEFT JOIN public.role_permission rp ON r.id = rp.role_id
-- GROUP BY r.id, r.name
-- ORDER BY r.sort_order;
-- 查看用户角色分配
-- SELECT 
--     u.email AS user_email,
--     COALESCE(STRING_AGG(r.name, ', '), '无角色') AS roles
-- FROM public."user" u
-- LEFT JOIN public.user_role ur ON u.id = ur.user_id
-- LEFT JOIN public.role r ON ur.role_id = r.id
-- GROUP BY u.id, u.email
-- ORDER BY u.email;