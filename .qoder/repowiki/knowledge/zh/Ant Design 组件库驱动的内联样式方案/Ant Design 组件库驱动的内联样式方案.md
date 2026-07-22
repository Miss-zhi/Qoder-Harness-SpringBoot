---
kind: frontend_style
name: Ant Design 组件库驱动的内联样式方案
category: frontend_style
scope:
    - '**'
source_files:
    - web/src/app/main.tsx
    - web/src/app/App.tsx
    - web/src/ui/pages/DashboardPage.tsx
    - web/package.json
---

## 1. 核心系统与工具
- **UI 框架**: React 18 + TypeScript。
- **组件库**: Ant Design (v5) 作为唯一的 UI 视觉与交互基础，提供了 `Layout`, `Table`, `Form`, `Modal` 等核心业务组件。
- **图标系统**: 使用 `@ant-design/icons` 提供统一的矢量图标支持。
- **构建工具**: Vite 5，配合 `@vitejs/plugin-react` 进行快速开发编译。

## 2. 关键文件与配置
- **入口配置 (`web/src/app/main.tsx`)**: 通过 `ConfigProvider` 全局注入 Ant Design 配置，并设置 `locale={zhCN}` 实现中文本地化。
- **布局定义 (`web/src/app/App.tsx`)**: 定义了基于 `antd.Layout` 的全局骨架，包含左侧边栏（Sider）、顶部标题栏（Header）和内容区域（Content）。
- **页面实现 (`web/src/ui/pages/*.tsx`)**: 采用“页面即组件”的模式，直接在页面文件中组合 Ant Design 组件实现 CRUD 逻辑（当前内置 `DashboardPage` 示例页）。

## 3. 架构与设计约定
- **零 CSS 文件策略**: 项目中不存在 `.css`, `.scss` 或 `.less` 文件。所有视觉表现均通过以下方式实现：
  - **组件属性**: 利用 Ant Design 组件自带的 `theme`, `size`, `type` 等 props。
  - **内联样式 (Inline Styles)**: 在 JSX 中直接使用 `style={{ ... }}` 对象处理简单的间距、颜色或布局微调（如 `marginBottom: 16`）。
- **响应式策略**: 依赖 Ant Design 栅格系统（虽当前页面未显式使用复杂栅格）及组件内部的自适应能力。
- **状态与反馈**: 统一使用 `antd.message` 进行轻量级用户反馈，使用 `antd.Modal` 处理表单交互。

## 4. 开发者规范
- **禁止引入额外样式预处理器**: 除非有极强的定制化需求，否则不应引入 Sass/Less 或 CSS Modules，保持“组件库优先”的原则。
- **样式复用**: 若出现重复的内联样式逻辑，应提取为自定义 Hooks 或封装为带样式的业务组件，而非创建独立的样式文件。
- **主题定制**: 如需修改全局品牌色或字体，应在 `main.tsx` 的 `ConfigProvider` 中通过 `theme` 属性进行配置，避免在组件内部硬编码颜色值。