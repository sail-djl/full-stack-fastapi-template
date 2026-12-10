# 角色权限系统设计说明（RBAC）

## 概述

角色权限系统采用 **RBAC（Role-Based Access Control，基于角色的访问控制）** 模型，用于实现系统的权限管理。通过将权限分配给角色，再将角色分配给用户的方式，实现灵活的权限控制。

## 系统架构

```
用户 (User)
  └── 拥有 ──→ 角色 (Role)
         └── 拥有 ──→ 权限 (Permission)
```

### 核心概念

1. **用户（User）**：系统的使用者
2. **角色（Role）**：一组权限的集合，如"管理员"、"普通用户"
3. **权限（Permission）**：对资源的操作权限，如"创建用户"、"删除菜单"

### 关系设计

- **用户 ↔ 角色**：多对多关系（通过 `user_role` 表）
  - 一个用户可以有多个角色
  - 一个角色可以分配给多个用户

- **角色 ↔ 权限**：多对多关系（通过 `role_permission` 表）
  - 一个角色可以有多个权限
  - 一个权限可以属于多个角色

- **用户 ↔ 权限**：通过角色间接关联
  - 用户拥有角色，角色拥有权限
  - 用户的权限 = 用户所有角色的权限集合

## 表结构

### 1. role（角色表）

| 字段 | 类型 | 说明 |
|------|------|------|
| id | UUID | 主键ID |
| name | VARCHAR(100) | 角色名称（唯一） |
| code | VARCHAR(50) | 角色代码（唯一标识符，如 'admin', 'user'） |
| description | VARCHAR(500) | 角色描述 |
| is_active | BOOLEAN | 是否启用（true-启用，false-禁用） |
| sort_order | INTEGER | 排序序号（数字越小越靠前） |
| created_at | TIMESTAMP | 创建时间 |
| updated_at | TIMESTAMP | 更新时间 |

**索引：**
- `idx_role_code` - 角色代码索引（唯一）
- `idx_role_name` - 角色名称索引（唯一）
- `idx_role_is_active` - 启用状态索引
- `idx_role_sort_order` - 排序索引

### 2. permission（权限表）

| 字段 | 类型 | 说明 |
|------|------|------|
| id | UUID | 主键ID |
| name | VARCHAR(100) | 权限名称 |
| code | VARCHAR(100) | 权限代码（唯一标识符，格式：resource:action） |
| resource | VARCHAR(100) | 资源类型（如 'user', 'menu', 'role', 'permission'） |
| action | VARCHAR(50) | 操作类型（如 'create', 'read', 'update', 'delete', 'manage'） |
| description | VARCHAR(500) | 权限描述 |
| is_active | BOOLEAN | 是否启用（true-启用，false-禁用） |
| created_at | TIMESTAMP | 创建时间 |
| updated_at | TIMESTAMP | 更新时间 |

**索引：**
- `idx_permission_code` - 权限代码索引（唯一）
- `idx_permission_resource` - 资源类型索引
- `idx_permission_action` - 操作类型索引
- `idx_permission_resource_action` - 资源+操作联合索引
- `idx_permission_is_active` - 启用状态索引

**权限代码格式：**

格式：`resource:action`

示例：
- `user:create` - 创建用户权限
- `user:read` - 查看用户权限
- `user:update` - 更新用户权限
- `user:delete` - 删除用户权限
- `menu:read` - 查看菜单权限
- `menu:manage` - 管理菜单权限
- `role:create` - 创建角色权限
- `permission:read` - 查看权限权限

### 3. user_role（用户角色关联表）

| 字段 | 类型 | 说明 |
|------|------|------|
| user_id | UUID | 用户ID（关联 user.id） |
| role_id | UUID | 角色ID（关联 role.id） |
| created_at | TIMESTAMP | 关联创建时间 |

**主键：** `(user_id, role_id)` - 复合主键

**索引：**
- `idx_user_role_user_id` - 用户ID索引
- `idx_user_role_role_id` - 角色ID索引

**说明：** 表结构与 `user` 和 `role` 表逻辑关联，但不使用数据库外键约束。数据完整性需要在应用层保证。

### 4. role_permission（角色权限关联表）

| 字段 | 类型 | 说明 |
|------|------|------|
| role_id | UUID | 角色ID（外键 -> role.id） |
| permission_id | UUID | 权限ID（外键 -> permission.id） |
| created_at | TIMESTAMP | 关联创建时间 |

**主键：** `(role_id, permission_id)` - 复合主键

**索引：**
- `idx_role_permission_role_id` - 角色ID索引
- `idx_role_permission_permission_id` - 权限ID索引

**说明：** 表结构与 `role` 和 `permission` 表逻辑关联，但不使用数据库外键约束。数据完整性需要在应用层保证。

## 使用方式

### 1. 创建表结构

执行 SQL 脚本创建表结构：

```bash
psql -U postgres -d app -f role_permission.sql
```

或者在 psql 中直接执行：

```sql
\i role_permission.sql
```

### 2. 初始化数据

#### 2.1 创建默认角色

```sql
-- 插入默认角色
INSERT INTO public.role (name, code, description, sort_order) VALUES
('超级管理员', 'super_admin', '系统超级管理员，拥有所有权限', 0),
('管理员', 'admin', '系统管理员，拥有大部分管理权限', 1),
('普通用户', 'user', '普通用户，拥有基本权限', 2);
```

#### 2.2 创建默认权限

```sql
-- 用户管理权限
INSERT INTO public.permission (name, code, resource, action, description) VALUES
('创建用户', 'user:create', 'user', 'create', '创建新用户的权限'),
('查看用户', 'user:read', 'user', 'read', '查看用户信息的权限'),
('更新用户', 'user:update', 'user', 'update', '更新用户信息的权限'),
('删除用户', 'user:delete', 'user', 'delete', '删除用户的权限');

-- 角色管理权限
INSERT INTO public.permission (name, code, resource, action, description) VALUES
('创建角色', 'role:create', 'role', 'create', '创建新角色的权限'),
('查看角色', 'role:read', 'role', 'read', '查看角色信息的权限'),
('更新角色', 'role:update', 'role', 'update', '更新角色信息的权限'),
('删除角色', 'role:delete', 'role', 'delete', '删除角色的权限');

-- 权限管理权限
INSERT INTO public.permission (name, code, resource, action, description) VALUES
('查看权限', 'permission:read', 'permission', 'read', '查看权限信息的权限'),
('管理权限', 'permission:manage', 'permission', 'manage', '管理权限的权限');

-- 菜单管理权限
INSERT INTO public.permission (name, code, resource, action, description) VALUES
('查看菜单', 'menu:read', 'menu', 'read', '查看菜单的权限'),
('管理菜单', 'menu:manage', 'menu', 'manage', '管理菜单的权限');
```

#### 2.3 分配角色权限

```sql
-- 为超级管理员角色分配所有权限
INSERT INTO public.role_permission (role_id, permission_id)
SELECT 
    (SELECT id FROM public.role WHERE code = 'super_admin'),
    id
FROM public.permission;

-- 为管理员角色分配用户和菜单管理权限
INSERT INTO public.role_permission (role_id, permission_id)
SELECT 
    (SELECT id FROM public.role WHERE code = 'admin'),
    id
FROM public.permission
WHERE resource IN ('user', 'menu');

-- 为普通用户角色分配基本查看权限
INSERT INTO public.role_permission (role_id, permission_id)
SELECT 
    (SELECT id FROM public.role WHERE code = 'user'),
    id
FROM public.permission
WHERE action = 'read';
```

#### 2.4 为用户分配角色

```sql
-- 为超级用户分配超级管理员角色
INSERT INTO public.user_role (user_id, role_id)
SELECT 
    u.id,
    (SELECT id FROM public.role WHERE code = 'super_admin')
FROM public."user" u
WHERE u.is_superuser = TRUE;
```

### 3. 常用查询示例

#### 3.1 查询用户的所有角色

```sql
SELECT r.*
FROM public.role r
INNER JOIN public.user_role ur ON r.id = ur.role_id
WHERE ur.user_id = '用户UUID' AND r.is_active = TRUE
ORDER BY r.sort_order, r.name;
```

#### 3.2 查询角色的所有权限

```sql
SELECT p.*
FROM public.permission p
INNER JOIN public.role_permission rp ON p.id = rp.permission_id
WHERE rp.role_id = '角色UUID' AND p.is_active = TRUE
ORDER BY p.resource, p.action;
```

#### 3.3 查询用户的所有权限（通过角色）

```sql
SELECT DISTINCT p.*
FROM public.permission p
INNER JOIN public.role_permission rp ON p.id = rp.permission_id
INNER JOIN public.role r ON rp.role_id = r.id
INNER JOIN public.user_role ur ON r.id = ur.role_id
WHERE ur.user_id = '用户UUID' 
  AND r.is_active = TRUE 
  AND p.is_active = TRUE
ORDER BY p.resource, p.action;
```

#### 3.4 检查用户是否有特定权限

```sql
SELECT EXISTS(
    SELECT 1
    FROM public.permission p
    INNER JOIN public.role_permission rp ON p.id = rp.permission_id
    INNER JOIN public.role r ON rp.role_id = r.id
    INNER JOIN public.user_role ur ON r.id = ur.role_id
    WHERE ur.user_id = '用户UUID'
      AND p.code = 'user:create'
      AND r.is_active = TRUE
      AND p.is_active = TRUE
) AS has_permission;
```

#### 3.5 查询所有角色及其权限数量

```sql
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
```

#### 3.6 查询用户信息及其角色列表

```sql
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
```

## 后端代码示例

### 1. 模型定义（SQLModel）

```python
# models.py
from datetime import datetime
from uuid import UUID
from sqlmodel import Field, Relationship, SQLModel

class RoleBase(SQLModel):
    name: str = Field(unique=True, index=True, max_length=100)
    code: str = Field(unique=True, index=True, max_length=50)
    description: str | None = Field(default=None, max_length=500)
    is_active: bool = Field(default=True)
    sort_order: int = Field(default=0)

class Role(RoleBase, table=True):
    __tablename__ = "role"
    id: UUID = Field(default_factory=uuid.uuid4, primary_key=True)
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    users: list["User"] = Relationship(back_populates="roles", link_model="UserRole")
    permissions: list["Permission"] = Relationship(back_populates="roles", link_model="RolePermission")

class PermissionBase(SQLModel):
    name: str = Field(max_length=100)
    code: str = Field(unique=True, index=True, max_length=100)
    resource: str = Field(max_length=100)
    action: str = Field(max_length=50)
    description: str | None = Field(default=None, max_length=500)
    is_active: bool = Field(default=True)

class Permission(PermissionBase, table=True):
    __tablename__ = "permission"
    id: UUID = Field(default_factory=uuid.uuid4, primary_key=True)
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    roles: list["Role"] = Relationship(back_populates="permissions", link_model="RolePermission")

class UserRole(SQLModel, table=True):
    __tablename__ = "user_role"
    user_id: UUID = Field(foreign_key="user.id", primary_key=True, ondelete="CASCADE")
    role_id: UUID = Field(foreign_key="role.id", primary_key=True, ondelete="CASCADE")
    created_at: datetime = Field(default_factory=datetime.utcnow)

class RolePermission(SQLModel, table=True):
    __tablename__ = "role_permission"
    role_id: UUID = Field(foreign_key="role.id", primary_key=True, ondelete="CASCADE")
    permission_id: UUID = Field(foreign_key="permission.id", primary_key=True, ondelete="CASCADE")
    created_at: datetime = Field(default_factory=datetime.utcnow)

# 更新 User 模型
class User(UserBase, table=True):
    # ... 现有字段 ...
    roles: list["Role"] = Relationship(back_populates="users", link_model="UserRole")
```

### 2. 权限检查工具函数

```python
# core/permissions.py
from sqlmodel import Session, select
from app.models import User, Permission

def has_permission(session: Session, user: User, permission_code: str) -> bool:
    """检查用户是否有指定权限"""
    # 如果是超级管理员，直接返回 True
    if user.is_superuser:
        return True
    
    # 查询用户的所有权限
    statement = select(Permission).join(RolePermission).join(Role).join(UserRole).where(
        UserRole.user_id == user.id,
        Permission.code == permission_code,
        Permission.is_active == True,
        Role.is_active == True
    )
    permission = session.exec(statement).first()
    return permission is not None

def get_user_permissions(session: Session, user: User) -> list[Permission]:
    """获取用户的所有权限"""
    if user.is_superuser:
        # 超级管理员返回所有权限
        statement = select(Permission).where(Permission.is_active == True)
        return list(session.exec(statement).all())
    
    statement = select(Permission).distinct().join(RolePermission).join(Role).join(UserRole).where(
        UserRole.user_id == user.id,
        Permission.is_active == True,
        Role.is_active == True
    )
    return list(session.exec(statement).all())
```

### 3. 权限装饰器

```python
# api/deps.py
from fastapi import HTTPException, status
from functools import wraps

def require_permission(permission_code: str):
    """权限检查装饰器"""
    def decorator(func):
        @wraps(func)
        async def wrapper(*args, **kwargs):
            # 从依赖注入中获取当前用户和数据库会话
            current_user: User = kwargs.get('current_user')
            session: Session = kwargs.get('session')
            
            if not has_permission(session, current_user, permission_code):
                raise HTTPException(
                    status_code=status.HTTP_403_FORBIDDEN,
                    detail=f"Permission denied: {permission_code}"
                )
            return await func(*args, **kwargs)
        return wrapper
    return decorator

# 使用示例
@router.post("/users", dependencies=[Depends(get_current_user)])
@require_permission("user:create")
async def create_user(user_data: UserCreate, session: SessionDep, current_user: CurrentUser):
    # 创建用户的逻辑
    pass
```

## 前端权限控制示例

### 1. 权限检查 Hook

```typescript
// hooks/usePermission.ts
import { useAuth } from './useAuth';

export const usePermission = () => {
  const { user } = useAuth();
  
  const hasPermission = (permissionCode: string): boolean => {
    if (!user) return false;
    if (user.is_superuser) return true;
    return user.permissions?.includes(permissionCode) ?? false;
  };
  
  return { hasPermission };
};
```

### 2. 权限控制组件

```typescript
// components/common/PermissionGuard.tsx
import React from 'react';
import { usePermission } from '@/hooks/usePermission';

interface PermissionGuardProps {
  permission: string;
  children: React.ReactNode;
  fallback?: React.ReactNode;
}

export const PermissionGuard: React.FC<PermissionGuardProps> = ({
  permission,
  children,
  fallback = null,
}) => {
  const { hasPermission } = usePermission();
  
  if (!hasPermission(permission)) {
    return <>{fallback}</>;
  }
  
  return <>{children}</>;
};

// 使用示例
<PermissionGuard permission="user:create">
  <Button type="primary">创建用户</Button>
</PermissionGuard>
```

### 3. 菜单权限过滤

```typescript
// utils/menu.ts
import { SidebarNavigationItem } from '@/types';
import { usePermission } from '@/hooks/usePermission';

export const filterMenuByPermission = (
  menuItems: SidebarNavigationItem[],
  permissions: string[]
): SidebarNavigationItem[] => {
  return menuItems
    .filter((item) => {
      // 如果菜单项有权限要求，检查用户是否有该权限
      if (item.permission) {
        return permissions.includes(item.permission);
      }
      return true;
    })
    .map((item) => {
      if (item.children) {
        return {
          ...item,
          children: filterMenuByPermission(item.children, permissions),
        };
      }
      return item;
    });
};
```

## 使用场景

### 1. 前端菜单权限控制

根据用户权限过滤菜单项，只显示用户有权限访问的菜单。

### 2. API 接口权限控制

在 API 路由中使用权限检查，限制用户只能访问有权限的接口。

### 3. 按钮权限控制

根据用户权限显示/隐藏操作按钮，如"创建"、"删除"等按钮。

### 4. 数据权限控制

根据用户角色过滤数据范围，如普通用户只能查看自己的数据。

## 特性

1. **灵活的权限管理**：通过角色分配权限，便于管理
2. **多角色支持**：一个用户可以有多个角色
3. **权限继承**：用户通过角色间接拥有权限
4. **启用/禁用控制**：支持角色和权限的启用/禁用
5. **级联删除**：删除角色或权限时自动清理关联关系
6. **自动时间戳**：自动维护创建和更新时间

## 注意事项

1. **超级管理员**：`user.is_superuser = TRUE` 的用户拥有所有权限，无需通过角色分配
2. **权限代码格式**：建议使用 `resource:action` 格式，便于管理和理解
3. **唯一性约束**：角色代码和权限代码必须唯一
4. **级联删除**：删除角色或权限时会自动删除关联关系，需谨慎操作
5. **性能优化**：查询用户权限时建议使用索引，避免全表扫描

## 扩展建议

1. **菜单权限关联**：创建 `menu_permission` 表，实现菜单级别的权限控制
2. **数据权限**：添加数据权限概念，实现行级数据权限控制（如用户只能查看自己的数据）
3. **权限继承**：实现角色层级关系，子角色继承父角色的权限
4. **权限分组**：添加权限分组功能，便于权限管理
5. **操作日志**：记录权限相关的操作日志，便于审计

## 相关文档

- [菜单表设计](../2-菜单/README.md)
- [用户表设计](../用户/README.md)

