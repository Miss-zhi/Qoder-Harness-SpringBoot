---
kind: frontend_style
name: Ant Design 企业级 UI 风格体系
category: frontend_style
scope:
    - '**'
source_files:
    - web/package.json
    - web/src/app/main.tsx
    - web/src/app/App.tsx
    - web/src/ui/pages/DashboardPage.tsx
---

## 1. 核心系统与工具
- **组件库**：采用 `antd` (v5.12+) 作为唯一的 UI 组件库，提供开箱即用的企业级 React 组件。
- **构建工具**：使用 `Vite` + `TypeScript` 进行前端工程化构建。
- **路由管理**：集成 `react-router-dom` (v6) 处理页面导航与布局。
- **国际化**：通过 `ConfigProvider` 全局配置 `zh_CN` 语言包，确保界面文案符合中文语境。

## 2. 关键文件与架构
- **入口配置 (`web/src/app/main.tsx`)**：应用根节点包裹了 `ConfigProvider`，统一注入 Ant Design 的中文本地化配置。
- **主布局 (`web/src/app/App.tsx`)**：定义了全局的 `Layout`（布局）、`Sider`（左侧边栏）、`Header`（头部）和 `Menu`（导航菜单）。采用深色主题 (`theme="dark"`) 的左侧边栏导航（`Sider` + `Menu mode="inline"`），确立了"左侧菜单 + 顶部标题 + 内容区"的经典后台管理布局。
- **业务页面 (`web/src/ui/pages/*.tsx`)**：当前仅内置 `DashboardPage`（仪表盘示例页，含 mock 数据），直接复用 Ant Design 的原子组件（`Table`, `Form`, `Modal`, `Button` 等）。新增业务页面时遵循同样的"页面即组件"模式。
- **零 CSS 文件策略**：项目中不存在 `.css`、`.scss` 或 `.less` 文件。所有视觉表现均通过以下方式实现：
  - **组件属性**：利用 Ant Design 组件自带的 `theme`、`size`、`type` 等 props。
  - **内联样式**：在 JSX 中直接使用 `style={{ ... }}` 对象处理简单的间距、颜色或布局微调（如 `minHeight: '100vh'`、`padding: 24`、`marginBottom: 16`）。

## 3. 设计规范与约定
- **视觉一致性**：严格遵循 Ant Design 的设计规范（间距、色彩、字体、圆角）。开发者不应随意引入自定义 CSS，而应优先使用组件提供的 `style` 属性或 `className`。
- **交互模式**：
  - **列表页**：统一使用 `Table` 组件展示数据，配合 `Space` 组件排列操作按钮。
  - **增删改**：采用 `Modal` + `Form` 的模式进行数据录入，删除操作必须包裹 `Popconfirm` 二次确认。
  - **反馈**：使用 `message` 组件提供轻量级的成功/失败提示。
- **图标系统**：统一使用 `@ant-design/icons` 图标库，保持视觉风格的统一性。
- **响应式策略**：依赖 Ant Design 栅格系统（`Row`、`Col`）处理不同屏幕尺寸的布局需求（`DashboardPage` 已示范用法），同时结合组件内部的自适应能力。

## 4. 开发建议
- **禁止引入额外样式预处理器**：除非有极强的定制化需求，否则不应引入 Sass/Less 或 CSS Modules，保持"组件库优先"的原则。
- **样式复用**：若出现重复的内联样式逻辑，应提取为自定义 Hooks 或封装为带样式的业务组件，而非创建独立的样式文件。目前的 `components` 目录为空，随着业务发展，应将通用的搜索栏、表格操作列等抽取为独立组件，避免页面代码冗余。
- **主题定制**：如需修改全局品牌色、字体或圆角，应在 `main.tsx` 的 `ConfigProvider` 中通过 `theme` 属性（Design Tokens）进行配置，避免在组件内部硬编码颜色值。