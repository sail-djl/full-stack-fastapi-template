-- 交易模型菜单初始化数据
-- 交易模型父菜单（如果不存在）
INSERT INTO permissions (
        key,
        title,
        url,
        parent_id,
        icon,
        sort_order,
        is_active
    )
VALUES (
        'trading-models',
        '交易模型',
        NULL,
        NULL,
        'LineChartOutlined',
        30,
        true
    ) ON CONFLICT (key) DO NOTHING;
-- 偏振模型子菜单
INSERT INTO permissions (
        key,
        title,
        url,
        parent_id,
        icon,
        sort_order,
        is_active
    )
VALUES (
        'polarization-model',
        '偏振模型',
        '/model/polarization',
        (
            SELECT id
            FROM permissions
            WHERE key = 'trading-models'
        ),
        'RadarChartOutlined',
        1,
        true
    ) ON CONFLICT (key) DO
UPDATE
SET title = EXCLUDED.title,
    url = EXCLUDED.url,
    parent_id = EXCLUDED.parent_id,
    icon = EXCLUDED.icon,
    sort_order = EXCLUDED.sort_order,
    is_active = EXCLUDED.is_active;