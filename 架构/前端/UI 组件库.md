# UI 组件库项目使用笔记

## 概述
- 项目基于 Ant Design，所有 UI 统一通过自定义封装的 `Base*` 组件使用，避免直接操作 AntD 原始组件
- 主题、国际化、布局、表单、表格均有一致的使用规范，保证风格统一与可维护性

## 基础封装组件
- 常用封装：`BaseButton`、`BaseTable`、`BaseForm`、`BaseInput`、`BaseSwitch`、`BaseSelect`、`BaseModal`、`BaseSpace`、`PageTitle`、`IconPicker`
- 引入路径统一使用别名 `@app/...`，例如：`@app/components/common/BaseTable/BaseTable`
- 样式统一使用 `styled-components`，页面内样式对象命名为 `S.*`

## 表格使用规范
- 列类型：`ColumnsType<T>`，示例参考 `e:\finance\web\src\pages\system\MenuManagementPage.tsx:153`
- 列居中：统一使用 `align: 'center'`，示例参考 `e:\finance\web\src\pages\system\MenuManagementPage.tsx:155`
- 标题国际化：接口返回 i18n key 时使用 `render: (text) => t(text)` 转中文，参考 `e:\finance\web\src\pages\system\MenuManagementPage.tsx:164`
- 分页展示：`showTotal: (total) => `共 ${total} 个菜单``，参考 `e:\finance\web\src\pages\system\MenuManagementPage.tsx:227`
- 行主键：统一 `rowKey="id"`

## 表单使用规范
- 表单容器：`BaseForm`，布局推荐 `vertical`
- 字段校验：使用 AntD `rules`，提示文案统一中文（示例：`请输入标题`）
- 数字输入：`InputNumber`，占满宽度 `style={{ width: '100%' }}`，参考 `e:\finance\web\src\pages\system\MenuManagementPage.tsx:273`
- 开关：`BaseSwitch` 配合 `valuePropName="checked"`，参考 `e:\finance\web\src\pages\system\MenuManagementPage.tsx:276`
- 选择：`BaseSelect`，父菜单选择项通过菜单树构造，label 使用 `t(item.title)` 转中文，参考 `e:\finance\web\src\pages\system\MenuManagementPage.tsx:139`

## 模态框使用规范
- 统一使用 `BaseModal` 作为容器，提交按钮触发 `handleSubmit`（先校验再调用创建/更新）
- 标题文案统一中文（示例：`编辑菜单` / `创建菜单`），参考 `e:\finance\web\src\pages\system\MenuManagementPage.tsx:241`

## 通知提示规范
- 成功：`notificationController.success({ message: '菜单创建成功' })`
- 失败：`notificationController.error({ message: getErrorMessage(error, '保存菜单失败') })`
- 文案统一中文，参考创建/更新/删除的通知：`e:\finance\web\src\pages\system\MenuManagementPage.tsx:107,124,127,134`

## 国际化规范
- 使用 `react-i18next` 的 `useTranslation`，通过 `t('common.xxx')` 获取文案
- 当接口返回的是 i18n key（如 `common.etf`），前端显示使用 `t(text)`；若为中文，则直接显示
- 中文翻译文件：`e:\finance\web\src\locales\zh\translation.json`，缺失键需补齐（例如 `data-market`、`etf`、`index-data`、`macro-economomy` 已补充）

## 图标使用规范
- 使用 `@ant-design/icons`；菜单图标选择使用 `IconPicker`，参考 `e:\finance\web\src\pages\system\MenuManagementPage.tsx:260`
- 图标字段为空时显示占位符 `-`

## 布局与导航
- 主布局：`MainLayout` 搭配 `MainSider`、`MainHeader`、`MainContent`，参考 `e:\finance\web\src\components\layouts\main\MainLayout\MainLayout.tsx`
- 页面标题：统一使用 `PageTitle` 渲染，参考 `e:\finance\web\src\pages\system\MenuManagementPage.tsx:214`
- 底部版权与社交链接的 `References` 组件已移除，不再使用

## 主题与样式
- AntD 变量覆盖：`e:\finance\web\src\styles\_override_variables.less`，用于统一主题（如按钮、菜单、表单等）
- 样式常量：`e:\finance\web\src\styles\themes\constants.ts`（字号、断点等）
- 样式建议使用 `styled-components`，通过 `S.*` 引用

## 常见实践示例
- 菜单管理页（系统管理）完整用法示例：
  - 表格列、居中、国际化、分页：`e:\finance\web\src\pages\system\MenuManagementPage.tsx:153`
  - 创建/编辑/删除操作与通知：`e:\finance\web\src\pages\system\MenuManagementPage.tsx:105,118`
  - 父菜单选择项中文化：`e:\finance\web\src\pages\system\MenuManagementPage.tsx:139`

## 约束与建议
- 统一使用封装的 `Base*` 组件，不直接用 AntD 原生组件
- 提示文案与占位符默认中文
- 所有新页面与组件遵循现有命名与结构（`S.*` 样式、`@app` 别名、`t()` 国际化）
