# styled-components 模板字符串（简记）

- 反引号内容是“Tagged Template Literal”：`styled(BaseCard)\`css\``。
- `styled(BaseCard)` 作为标签函数接收模板字符串中的 CSS。
- 生成具有唯一类名的组件，并将样式注入到页面 `<style>` 中。
- 样式作用在组件根节点，支持嵌套选择器进行局部覆盖（如 `.ant-card-head-title`）。
- 作用域隔离：避免与其他页面样式冲突。
- 动态样式：可用插值表达式基于 `props` 计算 CSS（可选）。

## 示例
```tsx
import styled from 'styled-components';
import { BaseCard } from '@app/components/common/BaseCard/BaseCard';

export const Card = styled(BaseCard)`
  width: 100%;
  margin-bottom: 2rem;
  .ant-card-head-title {
    font-size: 1rem;
  }
`;
```

