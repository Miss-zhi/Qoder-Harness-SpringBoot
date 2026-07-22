---
kind: frontend_style
name: 前端样式体系：Ant Design + Vite 内联样式管理
category: frontend_style
scope:
    - '**'
source_files:
    - web/package.json
    - web/vite.config.ts
    - web/src/app/App.tsx
    - web/src/ui/pages/DashboardPage.tsx
---

本仓库的前端位于 `web/` 目录，采用 **Vite + React + TypeScript** 构建，UI 层统一基于 **Ant Design 5.x**（含 `@ant-design/icons`）作为组件库与视觉规范来源。当前模板尚未引入独立的 CSS/SCSS/Less 文件、Tailwind 或 styled-components 等外部样式方案，所有视觉表现均通过以下两种方式实现：

1. **Ant Design 主题与布局**：在 `src/app/App.tsx` 中直接使用 `<Layout>`、`<Sider>`、`<Menu>`、`<Header>`、`<Content>` 等 Antd Layout 组件，并通过 `theme="dark"`、`mode="inline"` 等 props 控制侧边栏与菜单的暗色主题与内联模式。
2. **行内 style 对象**：页面级与布局级的颜色、间距、字号等视觉属性以 React 内联 `style={{ ... }}` 形式直接书写（如 `background: '#f5f5f5'`、`borderBottom: '1px solid #f0f0f0'`），未抽象为 CSS 变量或设计 Token。
3. **Antd 组件默认主题**：表格、表单、按钮、Tag、Popconfirm、Card、Row/Col 等全部使用 Antd 5 默认主题，未通过 `ConfigProvider` 注入全局主题覆盖。
4. **无独立样式入口**：`index.html` 仅挂载根节点，`vite.config.ts` 仅配置 React 插件与 `/api` 代理，未发现任何 CSS 导入或样式预处理链。

**架构约定**：
- 组件按功能划分至 `src/ui/pages/`（页面）与 `src/ui/components/`（可复用组件，目前为空骨架）；
- 路由由 `react-router-dom v6` 在 `App.tsx` 中集中声明，新增页面需在 `Routes` 中注册并同步到 `menuItems`；
- 数据交互通过 `axios` 封装于 `src/infra/http.ts`，页面组件内部暂用 mock 数据演示列表增删改查流程。

**开发者应遵循的规则**：
- 优先使用 Antd 组件的内置 props 和主题 API 进行样式定制，避免手写大量内联 style；
- 若需扩展自定义样式，建议引入 SCSS/CSS Modules 并在 `vite.config.ts` 中启用对应插件，同时建立统一的 CSS 变量或 Antd `ConfigProvider` 主题覆盖机制；
- 保持现有 `src/ui/` 目录结构，新页面放入 `pages/`，通用 UI 片段抽离至 `components/`。